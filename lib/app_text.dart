import 'package:flutter/material.dart';

/// Shared translation dictionary used by every KAVELYNT screen.
Map<String, String> kavelyntUiTranslations = <String, String>{};
final ValueNotifier<int> kavelyntUiTranslationRevision = ValueNotifier<int>(0);

void setKavelyntUiTranslations(Map<String, String> translations) {
  kavelyntUiTranslations = Map<String, String>.from(translations);
  kavelyntUiTranslationRevision.value++;
}

String _replaceTemplate(String source, String template, Map<String, String> values) {
  var translated = kavelyntUiTranslations[template];
  if (translated == null) return source;
  values.forEach((key, value) {
    translated = translated!.replaceAll('{$key}', value);
  });
  return translated!;
}

String translateKavelyntUi(String value) {
  final direct = kavelyntUiTranslations[value];
  if (direct != null) return direct;

  Match? match = RegExp(r'^(\d+) XP$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{points} XP', {'points': match.group(1)!});
  match = RegExp(r'^(\d+) points de réussite$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{points} points de réussite', {'points': match.group(1)!});
  match = RegExp(r'^CHASSEUR DE RANG (.+)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'CHASSEUR DE RANG {rank}', {'rank': match.group(1)!});
  match = RegExp(r'^Rang (.+)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Rang {rank}', {'rank': match.group(1)!});
  match = RegExp(r'^(.+) • (.+)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{assistantName} • {assistantStyle}', {'assistantName': match.group(1)!, 'assistantStyle': match.group(2)!});
  match = RegExp(r'^(\d+) questions$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} questions', {'count': match.group(1)!});
  match = RegExp(r'^Générations cette semaine : (\d+) / 3$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Générations cette semaine : {count} / 3', {'count': match.group(1)!});
  match = RegExp(r'^(.+) : \+(\d+) PR$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{label} : +{points} PR', {'label': translateKavelyntUi(match.group(1)!), 'points': match.group(2)!});
  match = RegExp(r'^Mascotte : (.+)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Mascotte : {mascot}', {'mascot': match.group(1)!});
  match = RegExp(r'^Mascotte modifiée : (.+)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Mascotte modifiée : {mascot}', {'mascot': match.group(1)!});
  match = RegExp(r'^Ton Gardien est le (.+)\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Ton Gardien est le {guardian}.', {'guardian': match.group(1)!});
  match = RegExp(r'^Page (\d+) ajoutée$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Page {count} ajoutée', {'count': match.group(1)!});
  match = RegExp(r'^(.+) : prévu dans une prochaine version\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{feature} : prévu dans une prochaine version.', {'feature': match.group(1)!});
  match = RegExp(r'^Matière « (.+) » créée et enregistrée\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Matière « {name} » créée et enregistrée.', {'name': match.group(1)!});
  match = RegExp(r'^Gardien : (.*)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Chapitres : (\d+)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Chapitres : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Chapitres \((\d+)/5\)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Chapitres ({count}/5)', {'count': match.group(1)!});
  match = RegExp(r'^Sous-points (\d+) • Fiches (\d+) • Exercices (\d+) • PDF (\d+)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Sous-points {points} • Fiches {sheets} • Exercices {exercises} • PDF {pdf}', {'points': match.group(1)!, 'sheets': match.group(2)!, 'exercises': match.group(3)!, 'pdf': match.group(4)!});
  match = RegExp(r'^Sous-points (\d+)/7 • Fiches (\d+)/3 • Exercices (\d+)/3 • PDF (\d+)/3
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Sous-points {points}/7 • Fiches {sheets}/3 • Exercices {exercises}/3 • PDF {pdf}/3', {'points': match.group(1)!, 'sheets': match.group(2)!, 'exercises': match.group(3)!, 'pdf': match.group(4)!});
  match = RegExp(r'^Fiches (\d+) • Photos (\d+)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fiches {sheets} • Photos {photos}', {'sheets': match.group(1)!, 'photos': match.group(2)!});
  match = RegExp(r'^Fiches (\d+)/2 • Photos (\d+)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fiches {sheets}/2 • Photos {photos}', {'sheets': match.group(1)!, 'photos': match.group(2)!});
  match = RegExp(r'^Tirages : (.*)
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Gardien : {guardian}', {'guardian': match.group(1)!});
  match = RegExp(r'^Affinité : (\d+) élément\(s\)
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
).firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Affinité : {count} élément(s)', {'count': match.group(1)!});
  match = RegExp(r'^Tirages : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Tirages : {count}', {'count': match.group(1)!});
  match = RegExp(r'^Code (.+) créé\.$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Code {code} créé.', {'code': match.group(1)!});
  match = RegExp(r'^Début : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Début : {date}', {'date': match.group(1)!});
  match = RegExp(r'^Fin : (.*)$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, 'Fin : {date}', {'date': match.group(1)!});
  match = RegExp(r'^(\d+) compte\(s\) ont ouvert cette annonce$').firstMatch(value);
  if (match != null) return _replaceTemplate(value, '{count} compte(s) ont ouvert cette annonce', {'count': match.group(1)!});
  return value;
}

/// This widget listens to the shared language revision. Already-open pages,
/// nested routes and dialogs update without being destroyed/reopened.
class KavelyntText extends StatelessWidget {
  const KavelyntText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.textDirection,
    this.locale,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textWidthBasis,
    this.textHeightBehavior,
    this.selectionColor,
    this.textScaler,
  });

  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final TextDirection? textDirection;
  final Locale? locale;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextWidthBasis? textWidthBasis;
  final TextHeightBehavior? textHeightBehavior;
  final Color? selectionColor;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
    valueListenable: kavelyntUiTranslationRevision,
    builder: (context, revision, child) => Text(
      translateKavelyntUi(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textDirection: textDirection,
      locale: locale,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel,
      textWidthBasis: textWidthBasis,
      textHeightBehavior: textHeightBehavior,
      selectionColor: selectionColor,
      textScaler: textScaler,
    ),
  );
}
