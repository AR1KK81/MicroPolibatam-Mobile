import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';

import 'web_file_picker.dart';

const MethodChannel _nativeFileChannel = MethodChannel('id.ac.polibatam.micro/files');

Future<PickedUploadFile?> pickDocumentFromDevice({
  String accept = '.jpg,.jpeg,.png,.pdf',
}) async {
  final file = await FilePicker.pickFile(
    type: FileType.custom,
    allowedExtensions: const ['jpg', 'jpeg', 'png', 'pdf'],
  );
  if (file == null) {
    return null;
  }

  final bytes = await file.readAsBytes();
  return PickedUploadFile(name: file.name, bytes: bytes);
}

void openUrlInNewTab(String url) {
  unawaited(
    _nativeFileChannel.invokeMethod<bool>('openUrl', {'url': url}).catchError((_) => false),
  );
}

void downloadCsvFile(String fileName, List<List<String>> rows) {
  final buffer = StringBuffer('\uFEFF');
  for (final row in rows) {
    final escaped = row.map((cell) {
      final clean = cell.replaceAll('"', '""');
      return '"$clean"';
    }).join(',');
    buffer.writeln(escaped);
  }
  unawaited(
    _nativeFileChannel
        .invokeMethod<String>('saveFile', {
          'fileName': fileName,
          'content': buffer.toString(),
          'mimeType': 'text/csv',
        })
        .catchError((_) => null),
  );
}

void downloadHtmlDocument(String fileName, String htmlContent) {
  unawaited(
    _nativeFileChannel
        .invokeMethod<String>('saveFile', {
          'fileName': fileName,
          'content': htmlContent,
          'mimeType': 'text/html',
        })
        .catchError((_) => null),
  );
}
