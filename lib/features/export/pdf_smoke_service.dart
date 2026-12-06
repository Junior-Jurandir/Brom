import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

/// Smoke-test PDF generator (M0 spike) using bundled static TTF fonts offline.
class PdfSmokeService {
  const PdfSmokeService._();

  static Future<Uint8List> generateSample({
    required ByteData cinzelBoldBytes,
    required ByteData interRegularBytes,
    required ByteData interBoldBytes,
  }) async {
    final cinzelBold = pw.Font.ttf(cinzelBoldBytes);
    final interRegular = pw.Font.ttf(interRegularBytes);
    final interBold = pw.Font.ttf(interBoldBytes);

    final doc = pw.Document(
      title: 'Brom — Ficha de Personagem',
      author: 'Brom',
    );

    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text(
              'Elara Vento-Prata',
              style: pw.TextStyle(font: cinzelBold, fontSize: 22),
            ),
            pw.SizedBox(height: 6),
            pw.Text(
              'Alta Elfa · Mago 5 · Antecedente: Acólito · Neutro e Bom',
              style: pw.TextStyle(font: interBold, fontSize: 11),
            ),
            pw.Divider(),
            pw.SizedBox(height: 8),
            pw.Text(
              'Salvaguarda · Bônus de Proficiência +3 · 3º Círculo · '
              'Bola de Fogo (Dano Ígneo) · Sintonização · Percepção Passiva 13',
              style: pw.TextStyle(font: interRegular, fontSize: 10.5),
            ),
          ],
        ),
      ),
    );

    return doc.save();
  }
}
