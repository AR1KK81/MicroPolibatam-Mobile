import 'dart:typed_data';

export 'web_file_picker_stub.dart'
    if (dart.library.html) 'web_file_picker_web.dart';

class PickedUploadFile {
  final String name;
  final Uint8List bytes;

  const PickedUploadFile({required this.name, required this.bytes});

  int get sizeInBytes => bytes.length;
}
