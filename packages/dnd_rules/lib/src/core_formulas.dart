import 'package:content_model/content_model.dart';

/// Standard array from SRD 5.1 (Determining Ability Scores).
const List<int> standardArray = [15, 14, 13, 12, 10, 8];

/// Point-buy budget in SRD 5.1 (Variant: Customizing Ability Scores).
const int pointBuyBudget = 27;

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
int abilityModifier(int score) => (score - 10) >> 1;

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
