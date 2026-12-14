import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/services.dart' show rootBundle;
import '../domain/notice.dart';

class NoticeMockApiService {
  final Dio _dio;

  // Debug controls
  bool shouldFailFetch = false;
  bool shouldFailSave = false;
  Duration delay = const Duration(milliseconds: 500);

  List<Notice>? _cachedNotices;
  String? _serverTime;

  NoticeMockApiService(this._dio);

  String? get serverTime => _serverTime;
  Dio get dio => _dio;

  Future<void> _initIfNeeded() async {
    if (_cachedNotices == null) {
      final jsonString = await rootBundle.loadString('assets/data/mock_notices.json');
      final map = jsonDecode(jsonString) as Map<String, dynamic>;
      _serverTime = map['server_time'] as String?;
      final list = map['notices'] as List<dynamic>;
      _cachedNotices = list.map((e) => Notice.fromJson(e as Map<String, dynamic>)).toList();
    }
  }

  Future<List<Notice>> fetchNotices({bool unreadOnly = false}) async {
    await Future.delayed(delay);

    if (shouldFailFetch) {
      throw DioException(
        requestOptions: RequestOptions(path: '/notices'),
        error: 'Network connection failed (Simulated Error)',
        type: DioExceptionType.connectionError,
      );
    }

    await _initIfNeeded();

    var notices = _cachedNotices!;
    if (unreadOnly) {
      notices = notices.where((n) => !n.isRead).toList();
    }

    return notices;
  }

  Future<Notice> markAsRead(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (shouldFailSave) {
      throw DioException(
        requestOptions: RequestOptions(path: '/notices/$id/read'),
        error: 'Failed to update notice on server (Simulated Rollback Error)',
        type: DioExceptionType.badResponse,
      );
    }

    await _initIfNeeded();
    final index = _cachedNotices!.indexWhere((n) => n.id == id);
    if (index != -1) {
      final updated = _cachedNotices![index].copyWith(isRead: true);
      _cachedNotices![index] = updated;
      return updated;
    } else {
      throw Exception('Notice not found');
    }
  }

  Future<Notice> markAsUnread(String id) async {
    await Future.delayed(const Duration(milliseconds: 400));

    if (shouldFailSave) {
      throw DioException(
        requestOptions: RequestOptions(path: '/notices/$id/unread'),
        error: 'Failed to update notice on server (Simulated Rollback Error)',
        type: DioExceptionType.badResponse,
      );
    }

    await _initIfNeeded();
    final index = _cachedNotices!.indexWhere((n) => n.id == id);
    if (index != -1) {
      final updated = _cachedNotices![index].copyWith(isRead: false);
      _cachedNotices![index] = updated;
      return updated;
    } else {
      throw Exception('Notice not found');
    }
  }

  Future<int> markAllAsRead() async {
    await Future.delayed(const Duration(milliseconds: 600));

    if (shouldFailSave) {
      throw DioException(
        requestOptions: RequestOptions(path: '/notices/read-all'),
        error: 'Failed to mark all as read on server (Simulated Rollback Error)',
        type: DioExceptionType.badResponse,
      );
    }

    await _initIfNeeded();
    int count = 0;
    _cachedNotices = _cachedNotices!.map((n) {
      if (!n.isRead) {
        count++;
        return n.copyWith(isRead: true);
      }
      return n;
    }).toList();

    return count;
  }

  void updateLocalMemoryState(List<Notice> notices) {
    _cachedNotices = List.from(notices);
  }
}
