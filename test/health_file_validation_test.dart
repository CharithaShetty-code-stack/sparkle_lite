import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/features/health_records/data/models/health_file.dart';

void main() {
  test('accepts supported PDF and image extensions', () {
    for (final extension in ['pdf', 'jpg', 'jpeg', 'png']) {
      expect(validateHealthFile(extension: extension, size: 1024), isNull);
    }
  });

  test('rejects unsupported extensions', () {
    expect(
      validateHealthFile(extension: 'zip', size: 1024),
      "This file type isn't supported yet. Choose a PDF or image.",
    );
  });

  test('rejects files larger than 10 MB', () {
    expect(
      validateHealthFile(extension: 'pdf', size: maxHealthRecordFileBytes + 1),
      'This file is too large. Choose a file smaller than 10 MB.',
    );
  });
}
