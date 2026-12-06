import 'dart:math';

/// Outcome of a d20 roll, preserving individual dice for advantage/disadvantage.
class D20RollResult {
  const D20RollResult({
    required this.chosen,
    required this.rolls,
    this.advantage = false,
    this.disadvantage = false,
  });

  final int chosen;
  final List<int> rolls;
  final bool advantage;
  final bool disadvantage;

  bool get isNatural20 => chosen == 20;
  bool get isNatural1 => chosen == 1;
}

/// Deterministic-capable dice roller with injectable [Random].
class DiceRoller {
  DiceRoller([Random? random]) : _random = random ?? Random();

  final Random _random;

  /// Rolls a single die with [sides] faces (1..[sides]).
  int rollDie(int sides) {
    if (sides < 2) {
      throw ArgumentError.value(sides, 'sides', 'Die must have >= 2 sides.');
    }
    return _random.nextInt(sides) + 1;
  }

  /// Rolls [count] dice of [sides] faces and returns the individual results.
  List<int> roll(int count, int sides) {
    if (count < 1) {
      throw ArgumentError.value(count, 'count', 'Must roll at least 1 die.');
    }
    return List<int>.generate(count, (_) => rollDie(sides), growable: false);
  }

  /// Rolls 4d6 and keeps the highest 3 (SRD 5.1, Using Ability Scores).
  int roll4d6DropLowest() {
    final dice = roll(4, 6).toList()..sort();
    return dice[1] + dice[2] + dice[3];
  }

  /// Rolls a d20 respecting SRD 5.1 advantage/disadvantage cancellation.
  D20RollResult rollD20({bool advantage = false, bool disadvantage = false}) {
    // SRD 5.1, Advantage and Disadvantage: if both apply, they cancel out.
    if (advantage == disadvantage) {
      final first = rollDie(20);
      return D20RollResult(chosen: first, rolls: [first]);
    }
    final first = rollDie(20);
    final second = rollDie(20);
    final chosen = advantage ? max(first, second) : min(first, second);
    return D20RollResult(
      chosen: chosen,
      rolls: [first, second],
      advantage: advantage,
      disadvantage: disadvantage,
    );
  }
}
