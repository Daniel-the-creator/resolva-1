import 'dart:typed_data';

/// Non-web fallback for file download/share.
Future<String> shareOrDownloadFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
  required String title,
  required String text,
}) async {
  return 'unsupported';
}

Future<bool> downloadFileBytes({
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  return false;
}
