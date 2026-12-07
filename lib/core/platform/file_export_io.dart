import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Native / IO implementation using the OS share sheet without `dart:io`.
Future<void> exportFileBytesImpl({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(bytes, mimeType: mimeType, name: filename)],
      fileNameOverrides: [filename],
      subject: subject,
      downloadFallbackEnabled: true,
    ),
  );
}
