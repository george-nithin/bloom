import 'package:flutter_test/flutter_test.dart';
import 'package:bloom/models/lab_report.dart';

void main() {
  group('Stage 2: LabReport storage path resolution & serialization', () {
    test('extractStoragePath handles canonical object path directly', () {
      expect(
        LabReport.extractStoragePath('user-123/1760000000000.pdf'),
        'user-123/1760000000000.pdf',
      );
      expect(
        LabReport.extractStoragePath('/user-123/1760000000000.pdf'),
        'user-123/1760000000000.pdf',
      );
    });

    test('extractStoragePath recovers object path from legacy expiring signed URL', () {
      const legacySignedUrl =
          'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/sign/lab-report-pdf/user-abc/1760000000000.pdf?token=expired_jwt_token';
      expect(
        LabReport.extractStoragePath(legacySignedUrl),
        'user-abc/1760000000000.pdf',
      );
    });

    test('fromJson / toJson round-trips canonical storage_path without retaining expiring URL', () {
      const legacySignedUrl =
          'https://mzlrqjlcoyczztpkqikb.supabase.co/storage/v1/object/sign/lab-report-pdf/user-abc/report%201.pdf?token=expired';
      final report = LabReport.fromJson({
        'id': 'rep-1',
        'file_name': 'report 1.pdf',
        'report_date': '2026-12-08T10:00:00.000Z',
        'title': 'CBC Panel',
        'overall_score': 90,
        'overall_status': 'Optimal',
        'file_url': legacySignedUrl,
        'created_at': '2026-12-08T10:00:00.000Z',
      });

      expect(report.resolvedStoragePath, 'user-abc/report 1.pdf');
      final encoded = report.toJson();
      expect(encoded['storage_path'], 'user-abc/report 1.pdf');
      expect(encoded['file_url'], 'user-abc/report 1.pdf');
    });

    test('extractStoragePath returns null for empty or unrelated URLs', () {
      expect(LabReport.extractStoragePath(null), isNull);
      expect(LabReport.extractStoragePath('   '), isNull);
      expect(
        LabReport.extractStoragePath('https://example.com/other-bucket/a.pdf'),
        isNull,
      );
    });
  });
}
