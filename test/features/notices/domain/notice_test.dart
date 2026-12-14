import 'package:flutter_test/flutter_test.dart';
import 'package:assesmentapp10m/features/notices/domain/notice.dart';

void main() {
  group('Notice Domain Model Tests', () {
    const testNotice = Notice(
      id: 'n_001',
      category: 'exams',
      titleEn: 'Exam routine published',
      titleBn: 'পরীক্ষার রুটিন প্রকাশিত হয়েছে',
      bodyEn: 'Final exam routine is out.',
      bodyBn: 'চূড়ান্ত পরীক্ষার রুটিন প্রকাশিত হয়েছে।',
      publishedAt: '2 h ago',
      isRead: false,
    );

    test('getTitle returns correct language text', () {
      expect(testNotice.getTitle('en'), equals('Exam routine published'));
      expect(testNotice.getTitle('bn'), equals('পরীক্ষার রুটিন প্রকাশিত হয়েছে'));
    });

    test('getBody returns correct language text', () {
      expect(testNotice.getBody('en'), equals('Final exam routine is out.'));
      expect(testNotice.getBody('bn'), equals('চূড়ান্ত পরীক্ষার রুটিন প্রকাশিত হয়েছে।'));
    });

    test('Notice JSON serialization & deserialization', () {
      final json = testNotice.toJson();
      expect(json['id'], equals('n_001'));
      expect(json['title_en'], equals('Exam routine published'));
      expect(json['is_read'], equals(false));

      final restored = Notice.fromJson(json);
      expect(restored, equals(testNotice));
    });
  });
}
