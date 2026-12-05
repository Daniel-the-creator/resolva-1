import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('resolvaDownloadBytes')
external JSBoolean _resolvaDownloadBytes(
  JSString base64Data,
  JSString fileName,
  JSString mimeType,
);

@JS('resolvaShareBytes')
external void _resolvaShareBytes(
  JSString base64Data,
  JSString fileName,
  JSString mimeType,
  JSString title,
  JSString text,
  JSFunction onDone,
);

/// Shares a PNG or PDF receipt using the browser's Web Share API if supported,
/// or downloads it directly as a file on desktop browsers.
/// Returns `'shared'`, `'downloaded'`, or `'cancelled'`.
Future<String> shareOrDownloadFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  required String title,
  required String text,
}) {
  final completer = Completer<String>();
  final b64 = base64Encode(bytes);

  void onDone(JSString status) {
    if (!completer.isCompleted) {
      completer.complete(status.toDart);
    }
  }

  try {
    _resolvaShareBytes(
      b64.toJS,
      fileName.toJS,
      mimeType.toJS,
      title.toJS,
      text.toJS,
      onDone.toJS,
    );
  } catch (_) {
    final ok = _resolvaDownloadBytes(b64.toJS, fileName.toJS, mimeType.toJS).toDart;
    if (!completer.isCompleted) {
      completer.complete(ok ? 'downloaded' : 'failed');
    }
  }

  return completer.future.timeout(
    const Duration(seconds: 20),
    onTimeout: () => 'downloaded',
  );
}

/// Downloads bytes directly as a file in the browser.
Future<bool> downloadFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  try {
    final b64 = base64Encode(bytes);
    return _resolvaDownloadBytes(b64.toJS, fileName.toJS, mimeType.toJS).toDart;
  } catch (_) {
    return false;
  }
}
