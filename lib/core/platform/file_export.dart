import 'dart:typed_data';

import 'package:content_model/content_model.dart';

import 'file_export_io.dart'
    if (dart.library.js_interop) 'file_export_web.dart'
    as impl;

/// Function signature for exporting raw file bytes on the active platform.
typedef FileExporter = Future<void> Function({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  String? subject,
});

/// Exports [bytes] as [filename] using native share on Android/IO or browser download on Web.
Future<void> exportFileBytes({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) {
  return impl.exportFileBytesImpl(
    bytes: bytes,
    filename: filename,
    mimeType: mimeType,
    subject: subject,
  );
}

/// Converts [baseName] into a safe lowercase filename ending with [extension].
String sanitizeExportFilename(String baseName, String extension) {
  final normalized = normalizeForSearch(baseName)
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
  final stem = normalized.isEmpty ? 'brom-export' : normalized;
  final ext = extension.startsWith('.') ? extension : '.$extension';
  return '$stem$ext';
}
