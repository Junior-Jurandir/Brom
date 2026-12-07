import 'dart:js_interop';
import 'dart:typed_data';

@JS('Blob')
extension type _JSBlob._(JSObject _) implements JSObject {
  external factory _JSBlob(JSArray<JSAny> parts, _BlobPropertyBag options);
}

@JS()
@anonymous
extension type _BlobPropertyBag._(JSObject _) implements JSObject {
  external factory _BlobPropertyBag({String type});
}

@JS('URL')
extension type _JSUrl._(JSObject _) implements JSObject {
  external static String createObjectURL(_JSBlob blob);
  external static void revokeObjectURL(String url);
}

@JS('document')
external _JSDocument get _document;

extension type _JSDocument._(JSObject _) implements JSObject {
  external _JSAnchorElement createElement(String tagName);
  external _JSBody? get body;
}

extension type _JSBody._(JSObject _) implements JSObject {
  external void appendChild(_JSAnchorElement child);
  external void removeChild(_JSAnchorElement child);
}

extension type _JSAnchorElement._(JSObject _) implements JSObject {
  external set href(String value);
  external set download(String value);
  external _JSStyle get style;
  external void click();
}

extension type _JSStyle._(JSObject _) implements JSObject {
  external set display(String value);
}

/// Browser implementation triggering an immediate Blob download.
Future<void> exportFileBytesImpl({
  required Uint8List bytes,
  required String filename,
  required String mimeType,
  String? subject,
}) async {
  final blob = _JSBlob(
    <JSAny>[bytes.toJS].toJS,
    _BlobPropertyBag(type: mimeType),
  );
  final url = _JSUrl.createObjectURL(blob);
  final anchor = _document.createElement('a')
    ..href = url
    ..download = filename;
  anchor.style.display = 'none';
  final body = _document.body;
  body?.appendChild(anchor);
  anchor.click();
  body?.removeChild(anchor);
  _JSUrl.revokeObjectURL(url);
}
