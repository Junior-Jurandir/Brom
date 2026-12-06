/// Single component contributing to a computed stat in [StatBreakdown].
class BreakdownPart {
  const BreakdownPart({required this.label, required this.value});

  final String label;
  final int value;

  String formatValue() => value >= 0 ? '+$value' : '$value';
}

/// Transparent breakdown of any derived stat so UI sheets can explain every number.
class StatBreakdown {
  const StatBreakdown({
    required this.total,
    this.parts = const [],
    this.notes = const [],
  });

  final int total;
  final List<BreakdownPart> parts;
  final List<String> notes;

  /// Formats [total] as a signed modifier (`+3`, `-1`, `+0`).
  String formatSigned() => total >= 0 ? '+$total' : '$total';
}
