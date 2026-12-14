import 'package:shared_preferences/shared_preferences.dart';

abstract class NoticeLocalDataSource {
  Future<Set<String>> getReadNoticeIds();
  Future<void> saveReadNoticeIds(Set<String> readIds);
  Future<Set<String>> getExplicitUnreadNoticeIds();
  Future<void> saveExplicitUnreadNoticeIds(Set<String> unreadIds);
  Future<void> clearAll();
}

class NoticeLocalDataSourceImpl implements NoticeLocalDataSource {
  static const _keyReadNoticeIds = 'read_notice_ids';
  static const _keyExplicitUnreadNoticeIds = 'explicit_unread_notice_ids';

  final SharedPreferences _prefs;

  NoticeLocalDataSourceImpl(this._prefs);

  @override
  Future<Set<String>> getReadNoticeIds() async {
    final list = _prefs.getStringList(_keyReadNoticeIds) ?? [];
    return list.toSet();
  }

  @override
  Future<void> saveReadNoticeIds(Set<String> readIds) async {
    await _prefs.setStringList(_keyReadNoticeIds, readIds.toList());
  }

  @override
  Future<Set<String>> getExplicitUnreadNoticeIds() async {
    final list = _prefs.getStringList(_keyExplicitUnreadNoticeIds) ?? [];
    return list.toSet();
  }

  @override
  Future<void> saveExplicitUnreadNoticeIds(Set<String> unreadIds) async {
    await _prefs.setStringList(_keyExplicitUnreadNoticeIds, unreadIds.toList());
  }

  @override
  Future<void> clearAll() async {
    await _prefs.remove(_keyReadNoticeIds);
    await _prefs.remove(_keyExplicitUnreadNoticeIds);
  }
}
