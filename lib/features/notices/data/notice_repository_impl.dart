import '../domain/notice.dart';
import '../domain/notice_repository.dart';
import 'notice_local_data_source.dart';
import 'notice_mock_api_service.dart';

class NoticeRepositoryImpl implements NoticeRepository {
  final NoticeMockApiService _apiService;
  final NoticeLocalDataSource _localDataSource;

  NoticeRepositoryImpl(this._apiService, this._localDataSource);

  @override
  Future<List<Notice>> getNotices({bool unreadOnly = false}) async {
    final rawNotices = await _apiService.fetchNotices();
    final readIds = await _localDataSource.getReadNoticeIds();
    final unreadIds = await _localDataSource.getExplicitUnreadNoticeIds();

    final merged = rawNotices.map((notice) {
      if (readIds.contains(notice.id)) {
        return notice.copyWith(isRead: true);
      } else if (unreadIds.contains(notice.id)) {
        return notice.copyWith(isRead: false);
      }
      return notice;
    }).toList();

    _apiService.updateLocalMemoryState(merged);

    if (unreadOnly) {
      return merged.where((n) => !n.isRead).toList();
    }
    return merged;
  }

  @override
  Future<Notice> markAsRead(String id) async {
    final updated = await _apiService.markAsRead(id);

    final readIds = await _localDataSource.getReadNoticeIds();
    readIds.add(id);
    await _localDataSource.saveReadNoticeIds(readIds);

    final unreadIds = await _localDataSource.getExplicitUnreadNoticeIds();
    unreadIds.remove(id);
    await _localDataSource.saveExplicitUnreadNoticeIds(unreadIds);

    return updated;
  }

  @override
  Future<Notice> markAsUnread(String id) async {
    final updated = await _apiService.markAsUnread(id);

    final readIds = await _localDataSource.getReadNoticeIds();
    readIds.remove(id);
    await _localDataSource.saveReadNoticeIds(readIds);

    final unreadIds = await _localDataSource.getExplicitUnreadNoticeIds();
    unreadIds.add(id);
    await _localDataSource.saveExplicitUnreadNoticeIds(unreadIds);

    return updated;
  }

  @override
  Future<int> markAllAsRead() async {
    final count = await _apiService.markAllAsRead();

    final currentNotices = await _apiService.fetchNotices();
    final allReadIds = currentNotices.map((n) => n.id).toSet();
    await _localDataSource.saveReadNoticeIds(allReadIds);
    await _localDataSource.saveExplicitUnreadNoticeIds({});

    return count;
  }

  @override
  Future<void> persistReadStates(List<Notice> notices) async {
    final readIds = notices.where((n) => n.isRead).map((n) => n.id).toSet();
    final unreadIds = notices.where((n) => !n.isRead).map((n) => n.id).toSet();

    await _localDataSource.saveReadNoticeIds(readIds);
    await _localDataSource.saveExplicitUnreadNoticeIds(unreadIds);
  }
}
