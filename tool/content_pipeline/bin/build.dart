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
  final cs = stats.characterStats;
  stdout.writeln(
    'SRD 5.1 build complete: '
    '${stats.spellsTranslated}/${stats.spellsTotal} magias, '
    '${stats.itemsTranslated}/${stats.itemsTotal} itens (${stats.untranslatedItems.length} fallback EN), '
    '${cs.racesTranslated}/${cs.racesTotal} raças, '
    '${cs.classesTranslated}/${cs.classesTotal} classes, '
    '${cs.subclassesTranslated}/${cs.subclassesTotal} subclasses, '
    '${cs.backgroundsTranslated}/${cs.backgroundsTotal} antecedentes.',
  );
}
