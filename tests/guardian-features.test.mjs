import test from "node:test";
import assert from "node:assert/strict";
import { readFile } from "node:fs/promises";

const hub = await readFile(new URL("../lib/guardian_hub.dart", import.meta.url), "utf8");
const rules = await readFile(new URL("../firestore.rules", import.meta.url), "utf8");
const main = await readFile(new URL("../lib/main.dart", import.meta.url), "utf8");
const appText = await readFile(new URL("../lib/app_text.dart", import.meta.url), "utf8");
const worker = await readFile(new URL("../worker.js", import.meta.url), "utf8");

test("Guardian draw odds and species are the agreed set", () => {
  const odds = [...hub.matchAll(/'([^']+)':\s*(\d+)/g)].map((m) => Number(m[2]));
  assert.deepEqual(odds.slice(0, 10), [18,16,15,12,11,10,7,5,4,2]);
  assert.equal(odds.slice(0, 10).reduce((a,b)=>a+b,0), 100);
  assert.match(hub, /const species = \['Dragon', 'Phénix', 'Griffon'\]/);
  assert.match(hub, /_random\.nextInt\(100\) < 5/);
});

test("Founder identity and ordinary draw quotas are enforced by Firestore rules", () => {
  assert.match(rules, /request\.auth\.uid == 'npOeGPmuHXQtQbkJZqcJwWz71y62'/);
  assert.match(rules, /resource\.data\.speciesDraws < 1 \+ resource\.data\.bonusSpeciesDraws/);
  assert.match(rules, /resource\.data\.elementDraws < 3 \+ resource\.data\.bonusElementDraws/);
  assert.match(rules, /resource\.data\.numberOfElementsDraws < 3 \+ resource\.data\.bonusNumberDraws/);
  assert.match(rules, /match \/guardianState\//);
});

test("Special codes are single-use per account and have server-checked limits", () => {
  assert.match(hub, /collection\('codeRedemptions'\)\.doc\(code\)/);
  assert.match(rules, /match \/codeRedemptions\/{codeId}/);
  assert.match(rules, /request\.resource\.data\.totalUses == resource\.data\.totalUses \+ 1/);
  assert.match(rules, /data\.startsAt <= request\.time/);
  assert.match(rules, /data\.expiresAt >= request\.time/);
});

test("Guardian tab and founder command center are wired into the app", () => {
  assert.match(main, /const GuardianHubPage\(\)/);
  assert.match(main, /_uiText\('Gardien'\)/);
  assert.match(hub, /class GuardianCommandCenterPage/);
  assert.match(hub, /class KavelyntNotificationsPage/);
});

test("Founder status is checked against the Cloudflare Worker UID secret", () => {
  assert.match(worker, /env\.STUDYMIND_FOUNDER_UID/);
  assert.match(worker, /user\.localId === founderUid/);
  assert.match(hub, /api\/founder\/status/);
  assert.match(worker, /!isFounder && env\.CHAT_USER_LIMITER/);
});

test("Balanced notification preferences and read receipts are protected", () => {
  assert.match(hub, /frequency': 'balanced'/);
  assert.match(hub, /quietHoursStart/);
  assert.match(hub, /notificationSettings/);
  assert.match(rules, /match \/notificationSettings\//);
  assert.match(rules, /match \/reads\/{readerUid}/);
});

test("Founder announcements can be scheduled as messages or events", () => {
  assert.match(hub, /announcementType/);
  assert.match(hub, /startsAt/);
  assert.match(hub, /expiresAt/);
  // Global announcements are created by the Worker with Firebase Admin SDK; clients cannot create them.
  assert.match(rules, /match \/systemAnnouncements\/{announcementId}/);
  assert.match(rules, /allow create: if false/);
  // The Worker validates announcement type and keeps scheduling dates.
  assert.match(worker, /const announcementType = String\(body\.announcementType \|\| "message"\)/);
  assert.match(worker, /includes\(announcementType\)/);
  assert.match(worker, /const startsAtMs = body\.startsAt/);
  assert.match(worker, /const expiresAtMs = body\.expiresAt/);
});


test("User-scoped Guardian and notification paths are actually nested under users/{userId}", () => {
  const usersStart = rules.indexOf("match /users/{userId}");
  const systemCodesStart = rules.indexOf("match /systemCodes/{codeId}");
  assert.ok(usersStart >= 0 && systemCodesStart > usersStart);
  const userRules = rules.slice(usersStart, systemCodesStart);
  assert.match(userRules, /match \/guardianState\/{stateId}/);
  assert.match(userRules, /match \/notificationSettings\/{settingsId}/);
  assert.match(userRules, /match \/codeRedemptions\/{codeId}/);
  assert.doesNotMatch(rules.slice(systemCodesStart), /match \/guardianState\//);
});

test("Founder gets account-specific unlimited app and Guardian quotas", () => {
  assert.match(main, /bool get _isFounder => FirebaseAuth\.instance\.currentUser\?\.uid == _kavelyntFounderUid/);
  assert.match(main, /if \(!_isFounder && _questGenerationsThisWeek >= 3\)/);
  assert.match(main, /if \(!_isFounder && course\.chapters\.length >= 5\)/);
  assert.match(main, /if \(!_isFounder && chapter\.subPoints\.length >= 7\)/);
  assert.match(hub, /_isFounder = FirebaseAuth\.instance\.currentUser\?\.uid == _founderUid/);
  assert.match(hub, /if \(_isFounder\)[\s\S]*Configuration du Gardien/);
});

test("The selected language translates main screens and Guardian screens through one shared dictionary", () => {
  assert.match(main, /import 'app_text\.dart'/);
  assert.match(main, /setKavelyntUiTranslations\(map\)/);
  assert.match(main, /cacheComplete = _uiTranslationCatalog\.every/);
  assert.match(appText, /ValueListenableBuilder<int>/);
  assert.match(appText, /kavelyntUiTranslationRevision\.value\+\+/);
  assert.match(appText, /class KavelyntText extends StatelessWidget/);
  assert.match(hub, /KavelyntText\('GARDIEN'/);
  assert.doesNotMatch(hub, /\bconst Text\(/);
  assert.match(worker, /strings\.slice\(0, 400\)/);
});


test("Founder course tree exposes add actions without misleading quota counters", () => {
  assert.match(main, /isFounder: _isFounder,[\s\S]{0,80}courses: _courses/);
  assert.match(main, /if \(widget\.isFounder \|\| course\.chapters\.length < 5\)/);
  assert.match(main, /if \(widget\.isFounder \|\| chapter\.subPoints\.length < 7\)/);
  assert.match(main, /widget\.isFounder \? const KText\('Illimité'\)/);
  assert.match(main, /widget\.isFounder\s*\? 'Sous-points/);
});

test("Dynamic interface strings are translated without generic bullet matching taking priority", () => {
  const generic = appText.indexOf("RegExp(r'^(.+) • (.+)$')");
  assert.ok(generic > appText.indexOf("RegExp(r'^QUÊTE SECRÈTE • (.*)$')"));
  assert.match(appText, /ValueListenableBuilder<int>/);
  assert.match(appText, /RegExp\(r'\^Sous-points/);
  assert.match(main, /setKavelyntUiTranslations\(map\)/);
  assert.match(main, /cacheComplete = _uiTranslationCatalog\.every/);
});


test("Only the founder can directly choose a complete Guardian identity without consuming draws", () => {
  assert.match(hub, /Future<void> _chooseGuardian\(\) async/);
  assert.match(hub, /if \(!_isFounder \|\| _busy\) return/);
  assert.match(hub, /'species': selection\['species'\]/);
  assert.match(hub, /'elementCount': selection\['elementCount'\]/);
  assert.match(hub, /'elements': selection\['elements'\]/);
  assert.match(hub, /if \(_isFounder\)[\s\S]*Configuration du Gardien[\s\S]*else \.\.\.\[/);
  assert.match(rules, /isFounder\(\)[\s\S]*affectedKeys\(\)\.hasOnly\(\['species', 'elementCount', 'elements', 'updatedAt'\]\)/);
  assert.match(rules, /request\.resource\.data\.elements\.size\(\) == request\.resource\.data\.elementCount/);
});


test("Login password visibility can be toggled without changing the password value", () => {
  assert.match(main, /bool _showPassword = false/);
  assert.match(main, /obscureText: !_showPassword/);
  assert.match(main, /Icons\.visibility_off : Icons\.visibility/);
  assert.match(main, /_showPassword = !_showPassword/);
});

test("FCM registration is permission-based and scoped to the signed-in user", async () => {
  const push = await readFile(new URL("../lib/push_notifications.dart", import.meta.url), "utf8");
  assert.match(push, /requestPermission/);
  assert.match(push, /collection\('pushTokens'\)/);
  assert.match(push, /sha256\.convert/);
  assert.match(rules, /match \/pushTokens\/{tokenId}/);
  assert.match(rules, /allow create, update: if owns\(userId\)/);
});

test("Only the founder can send global announcements and the founder name is pushed", () => {
  assert.match(worker, /url\.pathname === "\/api\/push\/announcement"/);
  assert.match(worker, /if \(!isFounder\) return respond\(\{ error: "Action réservée au fondateur\."/);
  assert.match(worker, /founderName/);
  assert.match(worker, /fcm\.googleapis\.com\/v1\/projects/);
  assert.match(hub, /api\/push\/announcement/);
  assert.match(hub, /doc\.data\(\)\['founderName'\]/);
  assert.match(rules, /allow create: if false/);
});

test("Scheduled @EVERYONE announcements have a Cloudflare cron delivery handler", () => {
  assert.match(worker, /async scheduled\(controller, env, ctx\)/);
  assert.match(worker, /dispatchScheduledKavelyntAnnouncements/);
});
