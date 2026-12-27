import 'package:flutter_test/flutter_test.dart';
import 'package:vaultexplorer/data/services/file_operation_service.dart';

// Tests the real FileOperationService.makeUniqueName. These cases used to live in
// test/utils_test.dart and test/file_operation_service_test.dart, which exercised
// private copies of the function instead of the production one.
//
// [existingNames] must already be folded the way [caseSensitive] says: lowercased
// by default, exact when caseSensitive is true.

void main() {
  group('FileOperationService.makeUniqueName', () {
    test('returns the original name when there is no conflict', () {
      expect(FileOperationService.makeUniqueName('report.pdf', {'other.pdf'}), 'report.pdf');
    });

    test('returns the original name for an empty set', () {
      expect(FileOperationService.makeUniqueName('file.txt', {}), 'file.txt');
    });

    test('adds " (1)" before the extension on the first conflict', () {
      expect(
        FileOperationService.makeUniqueName('report.pdf', {'report.pdf'}),
        'report (1).pdf',
      );
    });

    test('increments past existing numbered copies', () {
      expect(
        FileOperationService.makeUniqueName(
            'file.txt', {'file.txt', 'file (1).txt', 'file (2).txt'}),
        'file (3).txt',
      );
    });

    test('appends the suffix when there is no extension', () {
      expect(FileOperationService.makeUniqueName('notes', {'notes'}), 'notes (1)');
    });

    test('only the last dot starts the extension', () {
      expect(
        FileOperationService.makeUniqueName('my.backup.tar', {'my.backup.tar'}),
        'my.backup (1).tar',
      );
    });

    test('detects conflicts case-insensitively by default and keeps the original casing', () {
      expect(
        FileOperationService.makeUniqueName('Report.PDF', {'report.pdf'}),
        'Report (1).PDF',
      );
    });

    test('caseSensitive: a name that differs only by case is not a conflict', () {
      expect(
        FileOperationService.makeUniqueName('Report.pdf', {'report.pdf'}, caseSensitive: true),
        'Report.pdf',
      );
    });

    test('caseSensitive: an exact match still gets a suffix', () {
      expect(
        FileOperationService.makeUniqueName('Report.pdf', {'Report.pdf'}, caseSensitive: true),
        'Report (1).pdf',
      );
    });
  });
}
