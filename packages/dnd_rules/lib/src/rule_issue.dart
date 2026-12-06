/// Severity of a validation or rule warning emitted by the SRD 5.1 rules engine.
enum RuleSeverity { error, warning, info }

/// A rule check finding or pending character-builder choice.
class RuleIssue {
  const RuleIssue({
    required this.code,
    required this.severity,
    required this.messagePtBr,
    this.stepHint,
  });

  final String code;
  final RuleSeverity severity;
  final String messagePtBr;
  final String? stepHint;
}
