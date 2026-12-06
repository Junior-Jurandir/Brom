import 'package:brom/features/export/pdf_smoke_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generates valid pt-BR PDF offline under 3s (RNF-PER-004)', () async {
    final cinzelBold = await rootBundle.load('assets/fonts/Cinzel-Bold.ttf');
    final interRegular = await rootBundle.load(
      'assets/fonts/Inter-Regular.ttf',
    );
    final interBold = await rootBundle.load('assets/fonts/Inter-Bold.ttf');

    final stopwatch = Stopwatch()..start();
    final bytes = await PdfSmokeService.generateSample(
      cinzelBoldBytes: cinzelBold,
      interRegularBytes: interRegular,
      interBoldBytes: interBold,
    );
    stopwatch.stop();

    expect(bytes.length, greaterThan(1000));
    expect(String.fromCharCodes(bytes.take(5)), '%PDF-');
    expect(stopwatch.elapsedMilliseconds, lessThan(3000));
  });
}
