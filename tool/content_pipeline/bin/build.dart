import 'dart:io';

import 'package:content_pipeline/content_pipeline.dart';
import 'package:path/path.dart' as p;

Future<void> main(List<String> args) async {
  final root = Directory.current.path;
  final srdPdf = File(p.join(root, 'referencias', 'SRD_CC_v5.1.pdf'));
  final babeleDir = Directory(
    p.join(root, 'referencias', 'decito-dnd5e-pt-br', 'compendium'),
  );

  if (!srdPdf.existsSync() || !babeleDir.existsSync()) {
    stderr.writeln(
      'Run this command from the repository root containing referencias/.',
    );
    exitCode = 1;
    return;
  }

  final stats = await SrdBuilder.build(repoRoot: root);
  stdout.writeln(
    'SRD 5.1 build complete: '
    '${stats.spellsTranslated}/${stats.spellsTotal} magias pt-BR, '
    '${stats.itemsTranslated}/${stats.itemsTotal} itens pt-BR '
    '(${stats.untranslatedItems.length} fallback EN).',
  );
}
