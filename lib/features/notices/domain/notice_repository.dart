import 'notice.dart';

abstract class NoticeRepository {
  Future<List<Notice>> getNotices({bool unreadOnly = false});
  Future<Notice> markAsRead(String id);
  Future<Notice> markAsUnread(String id);
  Future<int> markAllAsRead();
  Future<void> persistReadStates(List<Notice> notices);
}
