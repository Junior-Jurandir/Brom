import 'package:content_model/content_model.dart';
import 'package:dnd_rules/src/rule_issue.dart';

/// Checks SRD 5.1 multiclassing prerequisites (both current class(es) and
/// [targetClass], per SRD 5.1 Multiclassing -> Prerequisites).
List<RuleIssue> canMulticlass(
  CharacterDocument doc,
  ClassEntry targetClass,
  ContentIndex content, {
  Map<Ability, int>? finalAbilities,
  bool ignorePrerequisites = false,
}) {
  if (ignorePrerequisites || doc.freeMode) return const [];

  final scores = finalAbilities ?? doc.baseAbilities;
  final existingClassIds = doc.levels.map((l) => l.classRef).toSet();
  final issues = <RuleIssue>[];

  if (!existingClassIds.contains(targetClass.id)) {
    for (final existingId in existingClassIds) {
      final cls = content.classById(existingId);
      if (cls == null) continue;
      if (!_meetsMulticlassReq(scores, cls.multiclass.anyOf)) {
        issues.add(
          RuleIssue(
            code: 'multiclass_prereq_current',
            severity: RuleSeverity.warning,
            messagePtBr:
                'Não atende aos pré-requisitos de multiclasse da classe atual '
                '(${cls.name.resolve().text}): '
                '${_formatAnyOf(cls.multiclass.anyOf)}.',
            stepHint: 'classes',
          ),
        );
      }
    }

    if (!_meetsMulticlassReq(scores, targetClass.multiclass.anyOf)) {
      issues.add(
        RuleIssue(
          code: 'multiclass_prereq_target',
          severity: RuleSeverity.warning,
          messagePtBr:
              'Não atende aos pré-requisitos para multiclasse em '
              '${targetClass.name.resolve().text}: '
              '${_formatAnyOf(targetClass.multiclass.anyOf)}.',
          stepHint: 'classes',
        ),
      );
    }
  }

  return issues;
}

bool _meetsMulticlassReq(
  Map<Ability, int> scores,
  List<Map<Ability, int>> anyOf,
) {
  if (anyOf.isEmpty) return true;
  for (final group in anyOf) {
    final satisfiesGroup = group.entries.every(
      (e) => (scores[e.key] ?? 0) >= e.value,
    );
    if (satisfiesGroup) return true;
  }
  return false;
}

String _formatAnyOf(List<Map<Ability, int>> anyOf) {
  return anyOf
      .map(
        (g) =>
            g.entries.map((e) => '${e.key.shortPtBr} ${e.value}').join(' e '),
      )
      .join(' ou ');
}
