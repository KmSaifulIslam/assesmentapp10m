import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data/notice_local_data_source.dart';
import '../../data/notice_mock_api_service.dart';
import '../../data/notice_repository_impl.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';
import '../../domain/notice_repository.dart';

// Shared Preferences Provider
final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize sharedPreferencesProvider in ProviderScope');
});

// Dio Provider
final dioProvider = Provider<Dio>((ref) {
  return Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 10),
    receiveTimeout: const Duration(seconds: 10),
  ));
});

// Data Source Provider
final noticeLocalDataSourceProvider = Provider<NoticeLocalDataSource>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return NoticeLocalDataSourceImpl(prefs);
});

// Mock API Service Singleton Provider
final noticeMockApiServiceProvider = Provider<NoticeMockApiService>((ref) {
  final dio = ref.watch(dioProvider);
  return NoticeMockApiService(dio);
});

// Repository Provider
final noticeRepositoryProvider = Provider<NoticeRepository>((ref) {
  final apiService = ref.watch(noticeMockApiServiceProvider);
  final localDataSource = ref.watch(noticeLocalDataSourceProvider);
  return NoticeRepositoryImpl(apiService, localDataSource);
});

// Filter & Category Selection State
final selectedFilterProvider = StateProvider<NoticeFilter>((ref) => NoticeFilter.all);
final selectedCategoryProvider = StateProvider<NoticeCategory>((ref) => NoticeCategory.all);

// Dark Mode Toggle Provider
class DarkModeNotifier extends StateNotifier<bool> {
  DarkModeNotifier() : super(false);

  void toggle() => state = !state;
}

final darkModeNotifierProvider = StateNotifierProvider<DarkModeNotifier, bool>((ref) {
  return DarkModeNotifier();
});
