import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';

/// v1.9.0 — pick a DP / room photo from the gallery and return its
/// bytes (works on Android + web; file_picker is already a dependency
/// for the music gallery). Camera capture would need an extra plugin
/// + permissions; gallery pick is the functional path for now.
/// Returns null when the user cancels.
Future<Uint8List?> pickPhotoBytes() async {
  final result = await FilePicker.platform.pickFiles(
    type: FileType.image,
    withData: true,
  );
  if (result == null || result.files.isEmpty) return null;
  return result.files.first.bytes;
}
