import 'package:brom_ai/src/adventure_models.dart';

/// Exports an [AdventureDocument] as a readable pt-BR Markdown chronicle (`RF-EXP-008`).
String exportAdventureToMarkdown(
  AdventureDocument adventure, {
  String? characterName,
}) {
  final buf = StringBuffer()
    ..writeln('# ${adventure.title}')
    ..writeln()
    ..writeln(
      '**Personagem:** ${characterName ?? adventure.characterId} · '
      '**Tom:** ${adventure.sessionZero.tone.ptBr} · '
      '**Duração:** ${adventure.sessionZero.duration.ptBr} · '
      '**Status:** ${adventure.status == AdventureStatus.completed ? 'Concluída' : 'Ativa'}',
    );

  if (adventure.sessionZero.customTheme.trim().isNotEmpty) {
    buf.writeln('**Tema:** ${adventure.sessionZero.customTheme.trim()}');
  }
  if (adventure.blueprint.premise.trim().isNotEmpty) {
    buf
      ..writeln()
      ..writeln('> ${adventure.blueprint.premise.trim()}');
  }
  if (adventure.closingSummary.trim().isNotEmpty) {
    buf
      ..writeln()
      ..writeln('## Resumo da Aventura')
      ..writeln()
      ..writeln(adventure.closingSummary.trim());
  }

  buf
    ..writeln()
    ..writeln('## Crônica da Mesa');

  for (final turn in adventure.turns) {
    buf.writeln();
    final speaker = switch (turn.role) {
      'player' => '**${characterName ?? 'Jogador'}**',
      'brom' => '**Brom**',
      _ => '**Sistema**',
    };
    buf.writeln('### Turno ${turn.index + 1} — $speaker');
    if (turn.content.trim().isNotEmpty) {
      buf
        ..writeln()
        ..writeln(turn.content.trim());
    }
    if (turn.events.isNotEmpty) {
      buf.writeln();
      for (final ev in turn.events) {
        final undoneTag = ev.undone ? ' *(Desfeito)*' : '';
        buf.writeln('- **${ev.title}:** ${ev.detail}$undoneTag');
      }
    }
  }

  buf
    ..writeln()
    ..writeln('---')
    ..writeln('*Exportado pelo Brom · Regras D&D 5e SRD 5.1 (CC-BY-4.0)*');
  return buf.toString();
}
