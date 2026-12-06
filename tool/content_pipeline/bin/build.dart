import 'dart:io';

import 'package:path/path.dart' as p;

/// M0 scaffold CLI for the SRD 5.1 content pipeline.
/// Full extraction/merge/sanitization is scheduled for Milestone M1.
Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final srdPdf = File(p.join(root, 'referencias', 'SRD_CC_v5.1.pdf'));
  final babeleDir = Directory(
    p.join(root, 'referencias', 'decito-dnd5e-pt-br', 'compendium'),
  );

  stdout.writeln('Brom Content Pipeline (M0 scaffold)');
  stdout.writeln('SRD 5.1 PDF: ${srdPdf.existsSync() ? "OK" : "MISSING"}');
  stdout.writeln(
    'Babele pt-BR dir: ${babeleDir.existsSync() ? "OK" : "MISSING"}',
  );

  if (!srdPdf.existsSync() || !babeleDir.existsSync()) {
    stderr.writeln(
      'Run this command from the repository root containing referencias/.',
    );
    exitCode = 1;
    return;
  }
  stdout.writeln('Ready for M1 implementation.');
}
