import 'package:meta/meta.dart';

/// Result of resolving localized content text with fallback awareness.
@immutable
class ResolvedText {
  const ResolvedText({required this.text, required this.isFallback});

  final String text;
  final bool isFallback;
}

/// Multilingual text map keyed by BCP-47 tag (e.g. `pt-BR`, `en`).
@immutable
class LocalizedText {
  const LocalizedText(this.values);

  factory LocalizedText.fromJson(Map<String, dynamic> json) {
    return LocalizedText(
      json.map((key, value) => MapEntry(key, value.toString())),
    );
  }

  final Map<String, String> values;

  String? get ptBr => values['pt-BR'];
  String? get en => values['en'];

  /// Resolves [locale] first, then `en`, then any available entry.
  ResolvedText resolve({String locale = 'pt-BR'}) {
    final preferred = values[locale];
    if (preferred != null && preferred.isNotEmpty) {
      return ResolvedText(text: preferred, isFallback: false);
    }
    final english = values['en'];
    if (english != null && english.isNotEmpty) {
      return ResolvedText(text: english, isFallback: locale != 'en');
    }
    if (values.isNotEmpty) {
      return ResolvedText(text: values.values.first, isFallback: true);
    }
    return const ResolvedText(text: '', isFallback: true);
  }

  Map<String, dynamic> toJson() => Map<String, dynamic>.unmodifiable(values);

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! LocalizedText || other.values.length != values.length) {
      return false;
    }
    for (final entry in values.entries) {
      if (other.values[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hashAllUnordered(
    values.entries.map((e) => Object.hash(e.key, e.value)),
  );
}
