/// Display unit preference (docs/glossario.md §11, RF-CFG-005).
enum UnitSystem { metric, imperial }

/// Formats a canonical distance in feet into metric (`1,5 m` per `5 ft`) or imperial.
String formatDistanceFt(int feet, UnitSystem system) {
  if (system == UnitSystem.imperial) {
    return '$feet ft';
  }
  final meters = feet * 0.3;
  return '${_formatPtNumber(meters)} m';
}

/// Formats a canonical weight in pounds into metric (`0,5 kg` per `1 lb`) or imperial.
String formatWeightLb(double lb, UnitSystem system) {
  if (system == UnitSystem.imperial) {
    return '${_formatPtNumber(lb)} lb';
  }
  final kg = lb * 0.5;
  return '${_formatPtNumber(kg)} kg';
}

/// Formats a canonical cost in copper pieces (`PC`) into the largest clean unit.
String formatCostCp(int cp) {
  if (cp <= 0) return '—';
  if (cp >= 1000 && cp % 1000 == 0) return '${cp ~/ 1000} PL';
  if (cp >= 100 && cp % 100 == 0) return '${cp ~/ 100} PO';
  if (cp >= 50 && cp % 50 == 0 && cp < 100) return '${cp ~/ 50} PE';
  if (cp >= 10 && cp % 10 == 0) return '${cp ~/ 10} PP';
  return '$cp PC';
}

String _formatPtNumber(double value) {
  final rounded = (value * 100).roundToDouble() / 100;
  if (rounded == rounded.truncateToDouble()) {
    return rounded.toInt().toString();
  }
  var text = rounded.toStringAsFixed(2);
  if (text.endsWith('0')) {
    text = text.substring(0, text.length - 1);
  }
  return text.replaceAll('.', ',');
}
