// ignore_for_file: avoid_web_libraries_in_flutter, deprecated_member_use
import 'dart:async';
import 'dart:html' as html;
import 'dart:typed_data';

import 'web_file_picker.dart';

Future<PickedUploadFile?> pickDocumentFromDevice({
  String accept = '.jpg,.jpeg,.png,.pdf',
}) async {
  final completer = Completer<PickedUploadFile?>();
  final input = html.FileUploadInputElement()
    ..accept = accept
    ..multiple = false;

  input.onChange.listen((_) {
    final files = input.files;
    if (files == null || files.isEmpty) {
      if (!completer.isCompleted) completer.complete(null);
      return;
    }

    final file = files.first;
    final reader = html.FileReader();
    reader.onLoadEnd.listen((_) {
      final result = reader.result;
      Uint8List? bytes;
      if (result is Uint8List) {
        bytes = result;
      } else if (result is ByteBuffer) {
        bytes = result.asUint8List();
      } else if (result is List<int>) {
        bytes = Uint8List.fromList(result);
      }

      if (!completer.isCompleted) {
        completer.complete(
          bytes != null ? PickedUploadFile(name: file.name, bytes: bytes) : null,
        );
      }
    });
    reader.onError.listen((_) {
      if (!completer.isCompleted) completer.complete(null);
    });
    reader.readAsArrayBuffer(file);
  });

  input.click();
  return completer.future;
}

void openUrlInNewTab(String url) {
  html.window.open(url, '_blank');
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
  final blob = html.Blob([buffer.toString()], 'text/csv;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
}

void downloadHtmlDocument(String fileName, String htmlContent) {
  final blob = html.Blob([htmlContent], 'text/html;charset=utf-8');
  final url = html.Url.createObjectUrlFromBlob(blob);
  final anchor = html.AnchorElement(href: url)
    ..setAttribute('download', fileName)
    ..style.display = 'none';
  html.document.body?.append(anchor);
  anchor.click();
  anchor.remove();
  html.Url.revokeObjectUrl(url);
}
