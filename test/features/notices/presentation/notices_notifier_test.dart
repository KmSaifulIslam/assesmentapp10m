import 'package:flutter_test/flutter_test.dart';
import 'package:assesmentapp10m/features/notices/domain/notice.dart';
import 'package:assesmentapp10m/features/notices/domain/notice_repository.dart';
import 'package:assesmentapp10m/features/notices/presentation/providers/notices_provider.dart';

class FakeNoticeRepository implements NoticeRepository {
  List<Notice> mockNotices = [
    const Notice(
      id: 'n_001',
      category: 'exams',
      titleEn: 'Exam Routine',
      titleBn: 'পরীক্ষার রুটিন',
      bodyEn: 'Body EN 1',
      bodyBn: 'Body BN 1',
      publishedAt: '1h ago',
      isRead: false,
    ),
    const Notice(
      id: 'n_002',
      category: 'classes',
      titleEn: 'Live Class',
      titleBn: 'লাইভ ক্লাস',
      bodyEn: 'Body EN 2',
      bodyBn: 'Body BN 2',
      publishedAt: '2h ago',
      isRead: true,
    ),
  ];

  bool shouldFailSave = false;

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    if (unreadOnly) {
      return mockNotices.where((n) => !n.isRead).toList();
    }
    return mockNotices;
  }

  @override
  Future<Notice> markAsRead(String id) async {
    if (shouldFailSave) {
      throw Exception('Simulated Save Failure');
    }
    final idx = mockNotices.indexWhere((n) => n.id == id);
    if (idx != -1) {
      mockNotices[idx] = mockNotices[idx].copyWith(isRead: true);
      return mockNotices[idx];
    }
    throw Exception('Not found');
  }

  @override
  Future<Notice> markAsUnread(String id) async {
    if (shouldFailSave) {
      throw Exception('Simulated Save Failure');
    }
    final idx = mockNotices.indexWhere((n) => n.id == id);
    if (idx != -1) {
      mockNotices[idx] = mockNotices[idx].copyWith(isRead: false);
      return mockNotices[idx];
    }
    throw Exception('Not found');
  }

  @override
  Future<int> markAllAsRead() async {
    if (shouldFailSave) {
      throw Exception('Simulated Save Failure');
    }
    int count = 0;
    mockNotices = mockNotices.map((n) {
      if (!n.isRead) count++;
      return n.copyWith(isRead: true);
    }).toList();
    return count;
  }

  @override
  Future<void> persistReadStates(List<Notice> notices) async {}
}

void main() {
  group('NoticesNotifier Tests', () {
    late FakeNoticeRepository fakeRepo;
    late NoticesNotifier notifier;

    setUp(() {
      fakeRepo = FakeNoticeRepository();
      notifier = NoticesNotifier(fakeRepo);
    });

    test('Initial state loads notices and calculates unread count correctly', () async {
      await Future.delayed(Duration.zero);
      expect(notifier.state.unreadCount, equals(1));
      expect(notifier.state.notices.value!.length, equals(2));
    });

    test('markAsRead updates state optimistically', () async {
      await Future.delayed(Duration.zero);
      final result = await notifier.markAsRead('n_001');

      expect(result, isTrue);
      expect(notifier.state.unreadCount, equals(0));
      expect(notifier.state.notices.value!.firstWhere((n) => n.id == 'n_001').isRead, isTrue);
    });

    test('markAsRead rolls back when save fails', () async {
      await Future.delayed(Duration.zero);
      fakeRepo.shouldFailSave = true;

      final result = await notifier.markAsRead('n_001');

      expect(result, isFalse);
      expect(notifier.state.unreadCount, equals(1));
      expect(notifier.state.notices.value!.firstWhere((n) => n.id == 'n_001').isRead, isFalse);
    });

    test('markAllAsRead updates all notices and rolls back on error', () async {
      await Future.delayed(Duration.zero);
      fakeRepo.shouldFailSave = true;

      final result = await notifier.markAllAsRead();

      expect(result, isFalse);
      expect(notifier.state.unreadCount, equals(1)); // Rolled back
    });
  });
}
