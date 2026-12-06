import 'package:meta/meta.dart';

/// Stable identifier for any content entry in the format `<packId>:<type>:<slug>`.
@immutable
class ContentRef {
  factory ContentRef.parse(String raw) {
    final parts = raw.split(':');
    if (parts.length != 3 ||
        parts[0].isEmpty ||
        parts[1].isEmpty ||
        parts[2].isEmpty) {
      throw FormatException(
        'Invalid ContentRef "$raw". Expected "<packId>:<type>:<slug>".',
      );
    }
    return ContentRef._(packId: parts[0], type: parts[1], slug: parts[2]);
  }

  const ContentRef({
    required this.packId,
    required this.type,
    required this.slug,
  });

  const ContentRef._({
    required this.packId,
    required this.type,
    required this.slug,
  });

  factory ContentRef.fromJson(String json) => ContentRef.parse(json);

  final String packId;
  final String type;
  final String slug;

  String get id => '$packId:$type:$slug';

  String toJson() => id;

  /// Normalizes an English name into a kebab-case slug.
  static String slugify(String input) {
    final lower = input.trim().toLowerCase();
    final replaced = lower.replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    return replaced.replaceAll(RegExp(r'^-+|-+$'), '');
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is ContentRef && other.id == id);

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => id;
}
