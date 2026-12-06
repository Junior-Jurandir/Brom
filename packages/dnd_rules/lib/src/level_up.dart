import 'dart:math';

import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/sheet_calculator.dart';

/// Advances [doc] by 1 level in [classRef], applying subclass, ASI, multiclass
/// skills, subclass always-prepared spells, and HP increase per SRD 5.1.
CharacterDocument applyLevelUp(
  CharacterDocument doc,
  ContentIndex content, {
  required String classRef,
  HpRollMethod hpMethod = HpRollMethod.average,
  int? rolledHp,
  String? chosenSubclassId,
  List<Ability> asiPicks = const [],
  List<Skill> multiclassSkills = const [],
  required DateTime now,
}) {
  if (doc.levels.length >= 20) {
    throw StateError('Maximum character level (20) reached.');
  }

  final beforeSheet = computeSheet(doc, content);
  final prevClassLevel = doc.levels.where((l) => l.classRef == classRef).length;
  final newClassLevel = prevClassLevel + 1;

  final updatedLevels = [
    ...doc.levels,
    ClassLevelEntry(classRef: classRef, hpMethod: hpMethod, rolledHp: rolledHp),
  ];

  final updatedSubclasses = Map<String, String>.from(doc.subclasses);
  if (chosenSubclassId != null && chosenSubclassId.isNotEmpty) {
    updatedSubclasses[classRef] = chosenSubclassId;
  }

  final updatedChoices = List<CharacterChoice>.from(doc.choices);
  if (asiPicks.isNotEmpty) {
    updatedChoices.removeWhere(
      (c) => c.origin == classRef && c.key == 'asi:$newClassLevel',
    );
    updatedChoices.add(
      CharacterChoice(
        origin: classRef,
        key: 'asi:$newClassLevel',
        values: asiPicks.map((a) => a.code).toList(),
      ),
    );
  }

  if (multiclassSkills.isNotEmpty) {
    final existingIdx = updatedChoices.indexWhere(
      (c) => c.origin == classRef && c.key == 'skill',
    );
    final merged = <String>{
      if (existingIdx >= 0) ...updatedChoices[existingIdx].values,
      for (final s in multiclassSkills) s.name,
    }.toList();
    if (existingIdx >= 0) {
      updatedChoices[existingIdx] = updatedChoices[existingIdx].copyWith(
        values: merged,
      );
    } else {
      updatedChoices.add(
        CharacterChoice(origin: classRef, key: 'skill', values: merged),
      );
    }
  }

  // Auto-grant always-prepared subclass spells (e.g. Life Domain, Land, Oath).
  final updatedSpells = List<CharacterSpellEntry>.from(doc.spells);
  final activeSubId = updatedSubclasses[classRef];
  final subclass = content.subclassById(activeSubId);
  if (subclass != null) {
    final upTo = chosenSubclassId != null ? newClassLevel : newClassLevel;
    final fromLvl = chosenSubclassId != null ? 1 : newClassLevel;
    for (var lvl = fromLvl; lvl <= upTo; lvl++) {
      final granted = subclass.alwaysPreparedSpellsByLevel[lvl] ?? const [];
      for (final spellRef in granted) {
        final existingIdx = updatedSpells.indexWhere(
          (s) => s.spellRef == spellRef && s.classRef == classRef,
        );
        if (existingIdx >= 0) {
          updatedSpells[existingIdx] = updatedSpells[existingIdx].copyWith(
            prepared: true,
            alwaysPrepared: true,
          );
        } else {
          updatedSpells.add(
            CharacterSpellEntry(
              spellRef: spellRef,
              classRef: classRef,
              prepared: true,
              alwaysPrepared: true,
            ),
          );
        }
      }
    }
  }

  final interim = doc.copyWith(
    levels: updatedLevels,
    subclasses: updatedSubclasses,
    choices: updatedChoices,
    spells: updatedSpells,
    updatedAt: now,
  );
  final afterSheet = computeSheet(interim, content);
  final hpGain = max(0, afterSheet.hpMax.total - beforeSheet.hpMax.total);
  final nextHp = min(afterSheet.hpMax.total, doc.state.hpCurrent + hpGain);

  return interim.copyWith(state: interim.state.copyWith(hpCurrent: nextHp));
}

/// Removes the most recently added level from [doc] (`RF-PER-024`), reverting
/// that level's ASI, newly unlocked subclass, always-prepared spells, and HP.
/// Returns `null` if the character is already level 1.
CharacterDocument? undoLastLevel(
  CharacterDocument doc,
  ContentIndex content, {
  required DateTime now,
}) {
  if (doc.levels.length <= 1) return null;

  final removed = doc.levels.last;
  final classRef = removed.classRef;
  final oldClassLevel = doc.levels.where((l) => l.classRef == classRef).length;
  final newClassLevel = oldClassLevel - 1;
  final updatedLevels = doc.levels.sublist(0, doc.levels.length - 1);

  final cls = content.classById(classRef);
  final updatedSubclasses = Map<String, String>.from(doc.subclasses);
  final subId = updatedSubclasses[classRef];
  final subclass = content.subclassById(subId);

  final updatedChoices = List<CharacterChoice>.from(doc.choices)
    ..removeWhere((c) => c.origin == classRef && c.key == 'asi:$oldClassLevel');
  if (newClassLevel == 0) {
    updatedChoices.removeWhere((c) => c.origin == classRef);
  }

  final updatedSpells = List<CharacterSpellEntry>.from(doc.spells);
  if (newClassLevel == 0) {
    updatedSpells.removeWhere((s) => s.classRef == classRef);
  } else if (subclass != null) {
    final removedGranted =
        subclass.alwaysPreparedSpellsByLevel[oldClassLevel]?.toSet() ??
        const <String>{};
    if (removedGranted.isNotEmpty) {
      updatedSpells.removeWhere(
        (s) =>
            s.classRef == classRef &&
            s.alwaysPrepared &&
            removedGranted.contains(s.spellRef),
      );
    }
  }

  if (cls != null && newClassLevel < cls.subclassLevel) {
    if (subclass != null) {
      final allSubGranted = subclass.alwaysPreparedSpellsByLevel.values
          .expand((l) => l)
          .toSet();
      updatedSpells.removeWhere(
        (s) =>
            s.classRef == classRef &&
            s.alwaysPrepared &&
            allSubGranted.contains(s.spellRef),
      );
    }
    updatedSubclasses.remove(classRef);
  }

  final interim = doc.copyWith(
    levels: updatedLevels,
    subclasses: updatedSubclasses,
    choices: updatedChoices,
    spells: updatedSpells,
    updatedAt: now,
  );
  final afterSheet = computeSheet(interim, content);
  final clampedHp = min(afterSheet.hpMax.total, interim.state.hpCurrent);

  return interim.copyWith(state: interim.state.copyWith(hpCurrent: clampedHp));
}
