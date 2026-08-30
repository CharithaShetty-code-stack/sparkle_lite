import 'dart:typed_data';

const maxHealthRecordFileBytes = 10 * 1024 * 1024;
const supportedHealthRecordExtensions = {'pdf', 'jpg', 'jpeg', 'png', 'heic'};

class SelectedHealthFile {
  const SelectedHealthFile({
    required this.name,
    required this.bytes,
    required this.extension,
    required this.mimeType,
  });

  final String name;
  final Uint8List bytes;
  final String extension;
  final String mimeType;
  int get size => bytes.lengthInBytes;
}

String? validateHealthFile({required String? extension, required int size}) {
  final normalized = extension?.toLowerCase();
  if (normalized == null ||
      !supportedHealthRecordExtensions.contains(normalized)) {
    return "This file type isn't supported yet. Choose a PDF or image.";
  }
  if (size > maxHealthRecordFileBytes) {
    return 'This file is too large. Choose a file smaller than 10 MB.';
  }
  return null;
}

String healthFileMimeType(String extension) =>
    switch (extension.toLowerCase()) {
      'pdf' => 'application/pdf',
      'jpg' || 'jpeg' => 'image/jpeg',
      'png' => 'image/png',
      'heic' => 'image/heic',
      _ => 'application/octet-stream',
    };
