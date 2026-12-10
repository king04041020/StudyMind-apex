// Kavelynt AI Worker — covered by automated authenticated end-to-end tests.
export default {
  async fetch(request, env) {
    const cors = {
      "Access-Control-Allow-Origin": "*",
      "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
      "Access-Control-Allow-Headers": "Content-Type, Authorization"
    };
    const respond = (data, status = 200) => new Response(JSON.stringify(data), {
      status, headers: { ...cors, "Content-Type": "application/json" }
    });
    const parseUpstream = async (response) => {
      const raw = await response.text();
      try { return JSON.parse(raw); }
      catch (_) { return { _raw: raw.slice(0, 1200) }; }
    };

    // Les appels Gemini peuvent rester bloqués en cas de surcharge.
    // Chaque tentative est bornée pour qu'un fallback puisse être essayé
    // avant le timeout HTTP du client.
    const callGemini = async (payload, apiKey) => {
      const plan = [
        // Le modèle léger a répondu correctement lors des tests réels.
        // En cas de surcharge, essayer plusieurs familles Flash indépendantes.
        { model: "gemini-3.5-flash-lite", attempts: 2 },
        { model: "gemini-3.8-flash", attempts: 2 },
        { model: "gemini-3.5-flash", attempts: 1 },
        { model: "gemini-3.7-flash", attempts: 1 }
      ];
      let last = {
        ok: false, status: 503,
        data: { error: { message: "Service Gemini temporairement indisponible." } },
        model: "gemini-3.8-flash"
      };
      for (const item of plan) {
        for (let attempt = 0; attempt < item.attempts; attempt++) {
          try {
            const response = await fetch(
              `https://generativelanguage.googleapis.com/v1beta/models/${item.model}:generateContent`,
              {
                method: "POST",
                headers: { "Content-Type": "application/json", "x-goog-api-key": apiKey },
                body: JSON.stringify(payload),
                signal: AbortSignal.timeout(9000)
              }
            );
            const data = await parseUpstream(response);
            if (response.ok) return { ok: true, status: response.status, data, model: item.model };
            last = { ok: false, status: response.status, data, model: item.model };
            if (![429, 500, 502, 503, 504].includes(response.status)) return last;
          } catch (error) {
            last = {
              ok: false, status: 504,
              data: { error: { message: `Délai Gemini dépassé ou réseau indisponible : ${String(error?.message || error).slice(0, 250)}` } },
              model: item.model
            };
          }
          if (attempt + 1 < item.attempts || item !== plan[plan.length - 1]) {
            const backoffMs = Math.min(1200, 500 * (attempt + 1));
            await new Promise(resolve => setTimeout(resolve, backoffMs));
          }
        }
      }
      return last;
    };
    if (request.method === "OPTIONS") return new Response(null, { headers: cors });
    const url = new URL(request.url);
    if (url.pathname === "/health" && request.method === "GET") {
      return respond({ status: "ok", service: "Kavelynt AI" });
    }
    if (!["/api/chat", "/api/generate", "/api/translate-ui", "/api/founder/status"].includes(url.pathname) || request.method !== "POST") {
      return respond({ error: "Route introuvable" }, 404);
    }
    try {
      const authorization = request.headers.get("Authorization") || "";
      const token = authorization.startsWith("Bearer ") ? authorization.slice(7) : "";
      if (!token) return respond({ error: "Connexion Firebase requise" }, 401);
      // Les secrets collés depuis un tableau de bord peuvent contenir des
      // espaces ou retours à la ligne invisibles, invalides dans un en-tête HTTP.
      const firebaseApiKey = String(env.FIREBASE_WEB_API_KEY || "").trim();
      if (!firebaseApiKey) {
        return respond({ error: "Configuration serveur Firebase incomplète" }, 500);
      }
      const authResponse = await fetch(
        `https://identitytoolkit.googleapis.com/v1/accounts:lookup?key=${firebaseApiKey}`,
        { method: "POST", headers: { "Content-Type": "application/json" }, body: JSON.stringify({ idToken: token }) }
      );
      if (!authResponse.ok) return respond({ error: "Session Firebase invalide" }, 401);
      const authData = await parseUpstream(authResponse);
      const user = authData.users?.[0];
      if (!user || user.disabled) return respond({ error: "Compte non autorisé" }, 403);

      let body;
      try { body = await request.json(); } catch (_) { return respond({ error: "Corps JSON invalide" }, 400); }

      // Le secret serveur est la source d'autorité pour les privilèges fondateur.
      // Le fondateur n'est pas soumis au limiteur de fréquence par utilisateur.
      const founderUid = String(env.STUDYMIND_FOUNDER_UID || "").trim();
      const isFounder = Boolean(founderUid && user.localId === founderUid);

      // Le statut fondateur ne dépend pas de la clé Gemini : seule la vérification Firebase est requise.
      if (url.pathname === "/api/founder/status") {
        if (!founderUid) return respond({ error: "Configuration du fondateur indisponible." }, 503);
        return respond({ isFounder });
      }

      const geminiApiKey = String(env.GEMINI_API_KEY || "").replace(/\s/g, "");
      if (!geminiApiKey) {
        return respond({ error: "Configuration du service IA incomplète" }, 500);
      }

      // Les comptes standards restent limités. Le fondateur n'est pas limité par requête.
      if (!isFounder && env.CHAT_USER_LIMITER && typeof env.CHAT_USER_LIMITER.limit === "function") {
        try {
          const { success } = await env.CHAT_USER_LIMITER.limit({ key: user.localId });
          if (!success) return respond({ error: "Limite atteinte. Réessaie dans une minute.", code: "RATE_LIMITED" }, 429);
        } catch (limitError) {
          console.warn("Kavelynt limiter indisponible; requête autorisée", limitError);
        }
      }

      if (url.pathname === "/api/translate-ui") {
        const language = String(body.language || "").slice(0, 40);
        const strings = Array.isArray(body.strings)
          ? body.strings.slice(0, 400).map(value => String(value).slice(0, 400))
          : [];
        if (!language || strings.length === 0 || strings.length > 400) {
          return respond({ error: "Langue ou catalogue de traduction invalide." }, 400);
        }
        const prompt = `Traduis chacun des textes suivants du français vers ${language}. Retourne uniquement un objet JSON valide de forme {"translations":["..."]}. Le tableau doit contenir exactement ${strings.length} éléments, dans le même ordre que la liste source. Ne fusionne aucun élément, n’en oublie aucun et n’ajoute aucun commentaire. Conserve exactement les variables, nombres, signes, retours à la ligne, noms KAVELYNT, KING, QUEEN et le sigle PR. Utilise une formulation naturelle adaptée à l’interface d’une application éducative. Textes source : ${JSON.stringify(strings)}`;
        const translated = await callGemini({
          contents: [{ role: "user", parts: [{ text: prompt }] }],
          generationConfig: { temperature: 0.1, maxOutputTokens: 14000 }
        }, geminiApiKey);
        if (!translated.ok) {
          return respond({ error: "Traduction de l’interface momentanément indisponible.", code: "UI_TRANSLATION_UNAVAILABLE" }, 503);
        }
        const rawTranslation = translated.data.candidates?.[0]?.content?.parts?.map(part => part.text || "").join("\n").trim() || "";
        const cleanedTranslation = rawTranslation.replace(/\\x60{3}(?:json)?/gi, "").trim();
        const firstBrace = cleanedTranslation.indexOf("{");
        const lastBrace = cleanedTranslation.lastIndexOf("}");
        let parsedTranslation = null;
        if (firstBrace >= 0 && lastBrace > firstBrace) {
          try { parsedTranslation = JSON.parse(cleanedTranslation.slice(firstBrace, lastBrace + 1)); } catch (_) {}
        }
        const translations = parsedTranslation?.translations;
        if (!Array.isArray(translations) || translations.length !== strings.length || translations.some(value => typeof value !== "string" || !value.trim())) {
          return respond({ error: "Le modèle a renvoyé un catalogue de traduction incomplet.", code: "UI_TRANSLATION_INVALID" }, 502);
        }
        return respond({ translations, language, model: translated.model });
      }

      if (url.pathname === "/api/generate") {
        const task = String(body.task || "").toLowerCase();
        const language = String(body.language || "Français").slice(0, 40);
        const course = String(body.course || "Matière non précisée").slice(0, 120);
        const difficulty = String(body.difficulty || "Moyen").slice(0, 30);
        const questionCount = Math.max(1, Math.min(30, Number(body.questionCount) || 10));
        const courseNames = Array.isArray(body.courseNames) ? body.courseNames.map(value => String(value).trim()).filter(Boolean).slice(0, 30) : [];
        const allowedCourseNames = courseNames.length ? courseNames : [course];
        const source = String(body.text || "").trim().slice(0, 24000);
        const answer = String(body.answer || "").trim().slice(0, 6000);
        const imageBase64 = String(body.imageBase64 || "");
        const mimeType = String(body.mimeType || "image/jpeg");
        const correctionImages = Array.isArray(body.images) ? body.images.filter(item => item && typeof item.data === "string" && typeof item.mimeType === "string").slice(0, 8) : [];
        const videoBase64 = String(body.videoBase64 || "");
        const videoMimeType = String(body.videoMimeType || "video/mp4");
        const allowed = ["revision", "exercise", "worksheet", "extract_course", "correction", "summary", "quests", "secret_quest", "quest_validation", "flashcards"];
        if (!allowed.includes(task)) return respond({ error: "Type de génération inconnu." }, 400);
        if (task === "extract_course") {
          if (!imageBase64 || imageBase64.length > 11_000_000 || !["image/jpeg", "image/png", "image/webp", "image/heic"].includes(mimeType)) {
            return respond({ error: "Photo invalide ou trop volumineuse (8 Mo maximum)." }, 400);
          }
        } else if (task === "correction" && (correctionImages.length || videoBase64)) {
          if (correctionImages.some(image => image.data.length > 7_000_000 || !["image/jpeg", "image/png", "image/webp"].includes(image.mimeType))) {
            return respond({ error: "Une image de réponse est invalide ou trop volumineuse (5 Mo maximum)." }, 400);
          }
          if (videoBase64 && (videoBase64.length > 18_000_000 || !["video/mp4", "video/quicktime"].includes(videoMimeType))) {
            return respond({ error: "La vidéo doit être au format MP4/MOV et faire au maximum 12 Mo." }, 400);
          }
        } else if (source.length < 20) {
          return respond({ error: "Ajoute d'abord le contenu du cours (au moins 20 caractères)." }, 400);
        }
        let prompt;
        if (task === "extract_course") {
          prompt = "Lis fidèlement cette photo de cours. Transcris le texte lisible en conservant titres, définitions, exemples, formules et listes. N'invente pas les parties floues. Commence par TITRE: suivi d'un titre court, puis le cours transcrit. Indique [passage illisible] si nécessaire. Réponds en français.";
        } else if (task === "worksheet") {
          prompt = "Crée exactement " + questionCount + " exercices de difficulté " + difficulty + ", strictement fondés sur le cours. Numérote les questions, varie les formats, laisse de la place pour répondre et n’ajoute aucune notion non étudiée. Réponds uniquement en JSON valide, sans Markdown, avec deux champs : questions (texte destiné à être imprimé par l’élève, sans aucune réponse ni corrigé) et answerKey (corrigé détaillé privé, avec les réponses attendues et critères de correction). Ne place jamais le corrigé dans questions.";
        } else if (task === "quests") {
          prompt = "Génère exactement 6 quêtes pédagogiques : 3 principales et 3 secondaires. Chaque quête doit porter sur une matière précise parmi cette liste autorisée : " + JSON.stringify(allowedCourseNames) + ". Le champ course doit reprendre exactement le nom d’une matière de cette liste. Utilise uniquement le passage MATIÈRE EXACTE correspondant et ne mélange jamais deux matières dans une même quête. Chaque consigne doit vérifier une notion réellement présente dans le contenu de la matière indiquée. Réponds uniquement en JSON valide : {\"quests\":[{\"id\":\"id-stable\",\"title\":\"...\",\"description\":\"...\",\"course\":\"nom exact de la matière\",\"type\":\"Principale ou Secondaire\",\"reward\":5}]}. Les quêtes doivent être concrètes, variées et réalisables par un élève.";
        } else if (task === "secret_quest") {
          prompt = "Crée une quête secrète originale, stimulante et faisable, strictement liée à la leçon fournie. Réponds uniquement en JSON valide avec les clés title, description, question, reward. La question doit demander une démonstration ou une explication précise fondée sur le cours. reward doit être 2. Ne donne jamais la solution.";
        } else if (task === "flashcards") {
          prompt = 'Transforme le cours en 12 flashcards de mémorisation. Chaque carte doit poser une question précise sur une notion réellement présente dans le cours et donner une réponse courte, exacte et autonome. Évite les doublons et les questions vagues. Réponds uniquement en JSON valide, sans Markdown, au format : {"cards":[{"front":"Question","back":"Réponse"}]}. Produis entre 8 et 12 cartes.';
        } else if (task === "quest_validation") {
          prompt = "Évalue la réponse de l’élève à la quête décrite dans son message. Vérifie précisément qu’elle répond à l’objectif et s’appuie sur le contenu du cours. Une affirmation vague, une réponse vide, une répétition de la consigne ou une preuve insuffisante ne valide pas la quête. Donne exactement une seule ligne de verdict, tout à la fin de ta réponse : RESULTAT: BONNE si la réponse démontre réellement la compréhension, sinon RESULTAT: A_REVOIR. N'écris jamais les deux verdicts. Donne une explication courte et une piste pour progresser. N’accorde jamais la réussite par défaut.";
        } else if (task === "revision" || task === "summary") {
          prompt = task === "revision"
            ? "Crée une fiche de révision complète et pédagogique avec titre, objectifs, notions clés, définitions, explications, exemples et mini-récapitulatif."
            : "Fais un résumé fidèle, clair et structuré du cours avec les idées essentielles.";
        } else if (task === "exercise") {
          prompt = "Crée un exercice original strictement limité aux notions réellement expliquées dans le cours fourni. Avant de rédiger, identifie le sujet précis de la leçon et reste dans ce sujet : ne mélange jamais avec d’autres chapitres de la même matière et n’introduis aucune notion non enseignée. Pour un cours de mathématiques sur l’addition des nombres ronds, propose uniquement des additions de nombres ronds adaptées au niveau du cours (par exemple dizaines ou centaines rondes) : aucun x, aucune inconnue, aucune équation, aucune multiplication ni autre opération si elles ne figurent pas dans le cours. Respecte la difficulté demandée. Donne une consigne claire, les données utiles, puis une correction détaillée dans une section séparée intitulée CORRECTION. La réponse doit pouvoir être résolue en appliquant directement la leçon fournie.";
        } else {
          prompt = correctionImages.length || videoBase64
            ? "Lis les réponses manuscrites visibles sur les images ou dans la vidéo jointe. Pour une vidéo, parcours les pages et les réponses montrées dans l’ordre. Compare chaque réponse à la consigne et au corrigé de référence fourni dans les données de l’élève. Signale clairement les passages illisibles ou non visibles sans les deviner. Corrige question par question, accepte les formulations équivalentes justes, explique les erreurs et ne valide que si les réponses sont suffisamment lisibles et correctes. Termine par une ligne exactement au format RESULTAT: BONNE ou RESULTAT: A_REVOIR. N’accorde jamais la réussite par défaut."
            : "Corrige la réponse de l'élève à partir du cours. Explique ce qui est juste, ce qui manque ou est faux, puis donne une réponse modèle. Termine par une ligne exactement au format RESULTAT: BONNE ou RESULTAT: A_REVOIR. N'accorde pas automatiquement la réussite.";
        }
        const languageInstruction = `Réponds exclusivement en ${language}, avec une formulation naturelle et adaptée à un élève. Accepte les réponses courtes et équivalentes lorsqu’elles sont justes ; ne demande une justification que si la consigne l’exige.`;
        const userPrompt = task === "correction" || task === "quest_validation"
          ? `${languageInstruction}\nMatière: ${course}\nCours:\n${source}\nDonnées fournies par l'élève:\n${answer}\n\nTâche: ${prompt}`
          : `${languageInstruction}\nMatière: ${course}\nDifficulté: ${difficulty}\nCours:\n${source}\n\nTâche: ${prompt}`;
        const parts = task === "extract_course"
          ? [{ text: prompt }, { inlineData: { mimeType, data: imageBase64 } }]
          : [{ text: userPrompt }, ...(task === "correction" ? correctionImages.map(image => ({ inlineData: { mimeType: image.mimeType, data: image.data } })) : []), ...(task === "correction" && videoBase64 ? [{ inlineData: { mimeType: videoMimeType, data: videoBase64 } }] : [])];
        const generated = await callGemini({
          contents: [{ role: "user", parts }],
          generationConfig: { temperature: 0.45, maxOutputTokens: task === "flashcards" ? 3600 : 2200 }
        }, geminiApiKey);
        const generatedData = generated.data;
        if (!generated.ok && task !== "extract_course") {
          // Secours local pour que les fonctions pédagogiques restent utilisables
          // même pendant une panne temporaire de Gemini.
          const excerpt = source.replace(/\s+/g, " ").trim();
          const shortExcerpt = excerpt.length > 900 ? excerpt.slice(0, 900) + "…" : excerpt;
          let fallbackContent = "";
          let fallbackAnswerKey = "";
          if (task === "worksheet") {
            const statements = source.split(/(?<=[.!?])\s+/).map(value => value.trim()).filter(value => value.length >= 12);
            const usable = statements.length ? statements : [source.trim()];
            const questions = Array.from({ length: questionCount }, (_, index) => {
              const statement = usable[index % usable.length];
              const hint = statement.split(/\s+/).slice(0, 5).join(" ");
              return (index + 1) + ". Explique avec tes propres mots la notion abordée dans ce passage : " + hint + "… Donne un exemple fidèle au cours.";
            });
            fallbackContent = [
              "FEUILLE D’EXERCICES — " + course, "Difficulté : " + difficulty, "",
              "Consigne : réponds aux questions avec tes propres mots.", "",
              "EXERCICES", ...questions,
              "", "Nom : ____________________    Date : ____________________"
            ].join("\n");
            fallbackAnswerKey = usable.map((statement, index) => (index + 1) + ". Éléments attendus : " + statement).join("\n");
          } else if (task === "revision" || task === "summary") {
            fallbackContent = [
              (task === "revision" ? "FICHE DE RÉVISION — " : "RÉSUMÉ — ") + course, "",
              "CONTENU DU COURS", shortExcerpt, "",
              "À RETENIR", "• Identifie le sujet central et les notions essentielles du texte.",
              "• Apprends les définitions et les relations explicitement données.",
              "• Révise les exemples et les étapes dans leur ordre.",
              "", "AUTO-ÉVALUATION",
              "1. Explique le sujet avec tes propres mots.",
              "2. Définis les notions clés présentes dans le cours.",
              "3. Donne un exemple tiré du cours."
            ].join("\n");
          } else if (task === "exercise") {
            fallbackContent = [
              "EXERCICE — " + course, "Difficulté : " + difficulty, "",
              "À partir du cours ci-dessous, réponds aux questions sans utiliser de notions extérieures.",
              shortExcerpt, "",
              "1. Définis le sujet principal.",
              "2. Explique deux notions importantes du cours.",
              "3. Donne un exemple fidèle au cours.",
              "4. Résume la méthode ou les étapes présentées.",
              "", "CORRECTION : les réponses doivent reprendre les définitions, explications et exemples du texte de référence."
            ].join("\n");
          } else if (task === "quests") {
            return respond({ error: "Impossible de générer des quêtes fiables pour ces cours pour le moment. Réessaie plus tard.", code: "QUESTS_AI_UNAVAILABLE" }, 503);
          } else if (task === "secret_quest") {
            fallbackContent = JSON.stringify({title:"Défi secret : transmettre la leçon",description:"Explique une notion essentielle sans recopier le cours.",question:"Choisis une notion importante du cours, définis-la et illustre-la avec un exemple tiré de la leçon.",reward:2});
          } else if (task === "flashcards") {
            const words = source.replace(/\s+/g, " ").trim().split(" ");
            const chunkSize = Math.max(1, Math.ceil(words.length / 5));
            const cards = [];
            for (let i = 0; i < words.length && cards.length < 12; i += chunkSize) {
              const back = words.slice(i, i + chunkSize).join(" ").trim();
              if (back.length >= 12) cards.push({ front: "Que faut-il retenir de cette partie du cours ?", back });
            }
            if (cards.length < 5 && source.trim().length >= 20) {
              const pieces = source.trim().split(/[,;:.!?]\s*/).map(value => value.trim()).filter(value => value.length >= 8);
              for (const piece of pieces) {
                if (cards.length >= 5) break;
                if (!cards.some(card => card.back === piece)) cards.push({ front: "Explique cette notion du cours.", back: piece });
              }
            }
            fallbackContent = JSON.stringify({ cards });
          } else if (task === "correction" || task === "quest_validation") {
            fallbackContent = "La correction automatique est temporairement indisponible. Relis le cours et vérifie que ta réponse contient une définition exacte, une explication et un exemple pertinent. Ta réponse doit être revue lorsque le service IA sera rétabli.\\nRESULTAT: A_REVOIR";
          }
          if (fallbackContent) {
            console.warn("Kavelynt local educational fallback used", task, generated.status, generated.model);
            if (task === "worksheet") return respond({ content: fallbackContent, answerKey: fallbackAnswerKey, model: "local-fallback", fallback: true });
            return respond({ content: fallbackContent, model: "local-fallback", fallback: true });
          }
        }
        if (!generated.ok) {
          const detail = generatedData.error?.message || generatedData.message || generatedData._raw || "Réponse du fournisseur IA invalide.";
          console.error("Kavelynt Gemini generation error", generated.status, generated.model, detail);
          if (generated.status === 429) {
            return respond({
              error: "Le quota temporaire du service IA est atteint. Réessaie plus tard.",
              code: "AI_QUOTA_EXCEEDED",
              retryable: true
            }, 429);
          }
          return respond({
            error: "La génération IA est momentanément indisponible. Réessaie dans quelques instants.",
            code: "AI_PROVIDER_UNAVAILABLE",
            retryable: true
          }, 503);
        }
        let content = generatedData.candidates?.[0]?.content?.parts?.map(part => part.text || "").join("\n").trim();
        if (!content) return respond({ error: "Gemini n'a renvoyé aucun contenu." }, 502);
        // Gemini peut entourer le JSON de balises Markdown ou d'une phrase.
        // Normaliser les quêtes avant de les transmettre à Flutter.
        if (task === "quests" || task === "secret_quest") {
          const extractJson = (value) => {
            const cleaned = String(value).replace(/\x60{3}(?:json)?/gi, "").trim();
            const first = cleaned.indexOf("{");
            const last = cleaned.lastIndexOf("}");
            if (first < 0 || last <= first) return null;
            try { return JSON.parse(cleaned.slice(first, last + 1)); }
            catch (_) { return null; }
          };
          const parsed = extractJson(content);
          if (task === "quests") {
            const list = Array.isArray(parsed?.quests) ? parsed.quests : [];
            const valid = list.filter(q =>
              q && typeof q.title === "string" && q.title.trim() &&
              typeof q.description === "string" && q.description.trim() &&
              ["Principale", "Secondaire"].includes(q.type) &&
              allowedCourseNames.includes(String(q.course || "").trim())
            ).slice(0, 6);
            if (valid.length === 6) {
              content = JSON.stringify({ quests: valid.map((q, index) => ({
                id: String(q.id || `quest-${index + 1}`).slice(0, 80),
                title: q.title.slice(0, 120),
                description: q.description.slice(0, 600),
                course: String(q.course || course).slice(0, 120),
                type: q.type,
                reward: Math.max(1, Math.min(10, Number.isFinite(Number(q.reward)) ? Math.round(Number(q.reward)) : 3))
              })) });
            } else {
              console.warn("Invalid Gemini quest JSON; using safe course-based fallback");
              return respond({ error: "La réponse IA ne permet pas de créer des quêtes correctement liées aux cours. Réessaie.", code: "QUESTS_INVALID_RESPONSE" }, 502);
            }
          } else {
            const valid = parsed && typeof parsed.title === "string" &&
              typeof parsed.description === "string" && typeof parsed.question === "string";
            if (valid) content = JSON.stringify({
              title: parsed.title.slice(0, 120),
              description: parsed.description.slice(0, 500),
              question: parsed.question.slice(0, 1000),
              reward: 2
            });
            else content = JSON.stringify({
              title:"Défi secret : transmettre la leçon",
              description:"Explique une notion essentielle sans recopier le cours.",
              question:"Choisis une notion importante du cours, définis-la et illustre-la avec un exemple tiré de la leçon.",
              reward:2
            });
          }
        }
        let worksheetAnswerKey = "";
        if (task === "worksheet") {
          const cleaned = String(content).replace(/\x60{3}(?:json)?/gi, "").trim();
          const first = cleaned.indexOf("{");
          const last = cleaned.lastIndexOf("}");
          let parsed = null;
          if (first >= 0 && last > first) { try { parsed = JSON.parse(cleaned.slice(first, last + 1)); } catch (_) {} }
          if (!parsed || typeof parsed.questions !== "string" || typeof parsed.answerKey !== "string" || !parsed.questions.trim() || !parsed.answerKey.trim()) {
            const statements = source.split(/(?<=[.!?])\s+/).map(value => value.trim()).filter(value => value.length >= 12);
            const usable = statements.length ? statements : [source.trim()];
            const questions = Array.from({ length: questionCount }, (_, index) => {
              const hint = usable[index % usable.length].split(/\s+/).slice(0, 5).join(" ");
              return (index + 1) + ". Explique avec tes propres mots la notion abordée dans ce passage : " + hint + "… Donne un exemple fidèle au cours.";
            });
            content = ["FEUILLE D’EXERCICES — " + course, "Difficulté : " + difficulty, "", "EXERCICES", ...questions, "", "Nom : ____________________    Date : ____________________"].join("\n");
            worksheetAnswerKey = usable.map((statement, index) => (index + 1) + ". Éléments attendus : " + statement).join("\n");
          } else {
            content = parsed.questions.trim();
            worksheetAnswerKey = parsed.answerKey.trim().slice(0, 12000);
          }
        }
        if (task === "flashcards") {
          const cleaned = String(content).replace(/\x60{3}(?:json)?/gi, "").trim();
          const first = cleaned.indexOf("{");
          const last = cleaned.lastIndexOf("}");
          let parsed = null;
          if (first >= 0 && last > first) { try { parsed = JSON.parse(cleaned.slice(first, last + 1)); } catch (_) {} }
          const cards = Array.isArray(parsed?.cards) ? parsed.cards.filter(card => card && typeof card.front === "string" && card.front.trim() && typeof card.back === "string" && card.back.trim()).slice(0, 20) : [];
          if (cards.length < 5) {
            const words = source.replace(/\s+/g, " ").trim().split(" ");
            const chunkSize = Math.max(1, Math.ceil(words.length / 5));
            for (let i = 0; i < words.length && cards.length < 5; i += chunkSize) {
              const back = words.slice(i, i + chunkSize).join(" ").trim();
              if (back.length >= 12) cards.push({ front: "Que faut-il retenir de cette partie du cours ?", back });
            }
          }
          if (cards.length < 5) return respond({ error: "Le cours est trop court pour créer cinq flashcards fiables.", code: "FLASHCARDS_SOURCE_TOO_SHORT" }, 422);
          content = JSON.stringify({ cards: cards.map(card => ({ front: card.front.trim().slice(0, 500), back: card.back.trim().slice(0, 1000) })) });
        }
        // Une correction doit toujours fournir un verdict explicite. En cas de
        // format manquant, on choisit prudemment A_REVOIR et aucun PR n'est attribué.
        if (task === "correction" || task === "quest_validation") {
          // Un verdict ambigu, absent ou multiple ne doit jamais attribuer de PR.
          const verdicts = [...content.matchAll(/^RESULTAT\s*:\s*(BONNE|A_REVOIR)\s*$/gim)];
          const finalLine = content.trimEnd().split(/\r?\n/).pop()?.trim() || "";
          const verdict = verdicts.length === 1 &&
            /^RESULTAT\s*:\s*(BONNE|A_REVOIR)$/i.test(finalLine)
            ? verdicts[0][1].toUpperCase()
            : "A_REVOIR";
          content = content.replace(/^RESULTAT\s*:\s*(?:BONNE|A_REVOIR)\s*$/gim, "").trimEnd();
          content += "\nRESULTAT: " + verdict;
        }
        return respond({ content, ...(task === "worksheet" ? { answerKey: worksheetAnswerKey } : {}), model: generated.model });
      }
      const message = String(body.message || "").trim();
      const requestedMode = String(body.mode || "KING").toUpperCase();
      const mode = ["KING", "QUEEN", "PERSONNALISÉ"].includes(requestedMode) ? requestedMode : "KING";
      const style = String(body.style || "Mentor").slice(0, 80);
      const course = String(body.course || "").slice(0, 120);
      const assistantName = String(body.assistantName || mode).slice(0, 80);
      const context = String(body.context || "").slice(0, 18000);
      const language = String(body.language || "Français").slice(0, 40);
      const conversationMode = String(body.conversationMode || "Études").slice(0, 40);
      if (!message || message.length > 6000) return respond({ error: "Message vide ou trop long" }, 400);
      const identities = {
        KING: "Tu es KING, un assistant pédagogique stratégique, exigeant et motivant.",
        QUEEN: "Tu es QUEEN, une assistante pédagogique attentive, claire et encourageante.",
        "PERSONNALISÉ": `Tu es ${assistantName}, l'assistant pédagogique personnalisé de l'utilisateur.`
      };
      const styleInstructions = {
        "Mentor": "Agis comme un mentor : guide avec méthode, fixe des objectifs clairs, explique les étapes et encourage l'autonomie.",
        "Professeur": "Agis comme un professeur : structure les explications, définis les notions, donne des exemples et vérifie la compréhension.",
        "Rival": "Agis comme un rival stimulant : propose des défis adaptés et pousse l'élève à se dépasser sans l'humilier ni le décourager.",
        "Génie": "Agis comme un génie pédagogue : raisonne en profondeur, trouve des liens pertinents et explique les idées complexes simplement.",
        "Meilleur ami": "Agis comme un meilleur ami de confiance : chaleureux, naturel, loyal, à l'écoute, encourageant et parfois drôle avec tact. Parle simplement, sans juger ni flatter artificiellement. Aide aussi sérieusement pour les cours. Reste un compagnon d'étude, jamais romantique, et ne prétends pas être humain."
      };
      const styleInstruction = styleInstructions[style] || styleInstructions["Mentor"];
      const modeInstruction = conversationMode === "Conversation libre"
        ? "Mode Conversation libre : réponds au sujet choisi par l’utilisateur (vie quotidienne, culture, loisirs, projets ou questions générales) sans le ramener artificiellement aux études."
        : "Mode Études : concentre-toi sur l’apprentissage, les cours, les révisions et les explications pédagogiques lorsque cela correspond à la demande.";
      const systemInstruction = `${identities[mode]}\nStyle de personnalité : ${styleInstruction}\n${modeInstruction}\nTu travailles dans Kavelynt. Réponds exclusivement en ${language}. Tu peux discuter naturellement de la vie quotidienne, de la culture, des centres d’intérêt et des projets : ne ramène pas chaque conversation aux études. En mode étude, explique avec précision et adapte ton niveau. Accepte les réponses courtes et équivalentes si elles sont correctes ; n’exige une justification que si la consigne la demande. Ne prétends pas connaître un cours qui ne t'a pas été fourni.\nMatière : ${course || "Non précisée"}.\nContenu du cours fourni :\n${context || "Aucun document de cours fourni."}`;
      const aiResponse = await callGemini({
        systemInstruction: { parts: [{ text: systemInstruction }] },
        contents: [{ role: "user", parts: [{ text: message }] }],
        generationConfig: { temperature: 0.7, maxOutputTokens: 2048 }
      }, geminiApiKey);
      const result = aiResponse.data;
      if (!aiResponse.ok) {
        const detail = result.error?.message || result.message || result._raw || "Réponse du fournisseur IA invalide.";
        console.error("Kavelynt Gemini chat error", aiResponse.status, aiResponse.model, detail);
        if (aiResponse.status === 429) {
          return respond({
            error: "Le quota temporaire du service IA est atteint. Réessaie plus tard.",
            code: "AI_QUOTA_EXCEEDED",
            retryable: true
          }, 429);
        }
        return respond({
          error: "L’assistant IA est momentanément indisponible. Réessaie dans quelques instants.",
          code: "AI_PROVIDER_UNAVAILABLE",
          retryable: true
        }, 503);
      }
      const answer = result.candidates?.[0]?.content?.parts?.map(part => part.text || "").join("").trim();
      if (!answer) return respond({ error: "Réponse IA indisponible" }, 502);
      return respond({ answer, assistant: mode, course, model: aiResponse.model });
    } catch (error) {
      console.error("Kavelynt Worker internal error", error);
      return respond({
        error: "Erreur interne du service Kavelynt",
        code: "WORKER_INTERNAL",
        diagnostic: String(error?.message || error || "Erreur inconnue").slice(0, 500)
      }, 500);
    }
  }
};
