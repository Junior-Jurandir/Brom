import 'package:content_model/content_model.dart';

/// Standard array from SRD 5.1 (Determining Ability Scores).
const List<int> standardArray = [15, 14, 13, 12, 10, 8];

/// Point-buy budget in SRD 5.1 (Variant: Customizing Ability Scores).
const int pointBuyBudget = 27;

/// Cumulative XP required to reach levels 1..20 (SRD 5.1, Character Advancement).
const List<int> xpThresholds = [
  0,
  300,
  900,
  2700,
  6500,
  14000,
  23000,
  34000,
  48000,
  64000,
  85000,
  100000,
  120000,
  140000,
  165000,
  195000,
  225000,
  265000,
  305000,
  355000,
];

/// Returns total XP required for [level] (1..20).
int xpForLevel(int level) {
  final idx = (level - 1).clamp(0, xpThresholds.length - 1);
  return xpThresholds[idx];
}

/// Returns XP threshold for the next level above [currentLevel], or `null` at 20.
int? xpForNextLevel(int currentLevel) {
  if (currentLevel >= 20) return null;
  return xpForLevel(currentLevel + 1);
}

/// Returns the character level (1..20) corresponding to total accumulated [xp].
int levelForXp(int xp) {
  for (var i = xpThresholds.length - 1; i >= 0; i--) {
    if (xp >= xpThresholds[i]) return i + 1;
  }
  return 1;
}

const Map<int, int> _pointBuyCosts = {
  8: 0,
  9: 1,
  10: 2,
  11: 3,
  12: 4,
  13: 5,
  14: 7,
  15: 9,
};

/// Computes ability modifier: floor((score - 10) / 2) (SRD 5.1, Ability Scores).
/// Avoids bitwise `>>` because Dart compiled to JS uses unsigned 32-bit shifts,
/// which turns negative modifiers (score < 10) into `4294967295`.
int abilityModifier(int score) => ((score - 10) / 2).floor();

/// Computes proficiency bonus for total character level 1..20 (SRD 5.1, Step 1).
int proficiencyBonus(int totalLevel) {
  if (totalLevel < 1 || totalLevel > 20) {
    throw RangeError.range(totalLevel, 1, 20, 'totalLevel');
  }
  return 2 + ((totalLevel - 1) ~/ 4);
}

/// Computes the total point-buy cost, or throws [ArgumentError] if any score
/// is outside 8..15 or not all 6 abilities are provided.
int pointBuyCost(Map<Ability, int> baseScores) {
  if (baseScores.length != Ability.values.length) {
    throw ArgumentError('All 6 ability scores must be provided.');
  }
  var total = 0;
  for (final ability in Ability.values) {
    final score = baseScores[ability];
    if (score == null || !_pointBuyCosts.containsKey(score)) {
      throw ArgumentError.value(
        score,
        ability.code,
        'Point-buy scores must be between 8 and 15.',
      );
    }
    total += _pointBuyCosts[score]!;
  }
  return total;
}

/// Returns true when [baseScores] are valid under the 27-point-buy rule.
bool isValidPointBuy(Map<Ability, int> baseScores) {
  try {
    return pointBuyCost(baseScores) <= pointBuyBudget;
  } on ArgumentError {
    return false;
  }
}
