import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/notice_mock_api_service.dart';
import 'providers.dart';

class DebugSettingsState {
  final bool simFetchError;
  final bool simSaveError;
  final bool isFiveSecDelay;

  const DebugSettingsState({
    this.simFetchError = false,
    this.simSaveError = false,
    this.isFiveSecDelay = true, // Default to 5s delay as specified in prompt for skeleton loading test!
  });

  DebugSettingsState copyWith({
    bool? simFetchError,
    bool? simSaveError,
    bool? isFiveSecDelay,
  }) {
    return DebugSettingsState(
      simFetchError: simFetchError ?? this.simFetchError,
      simSaveError: simSaveError ?? this.simSaveError,
      isFiveSecDelay: isFiveSecDelay ?? this.isFiveSecDelay,
    );
  }
}

class DebugSettingsNotifier extends StateNotifier<DebugSettingsState> {
  final NoticeMockApiService _apiService;

  DebugSettingsNotifier(this._apiService) : super(const DebugSettingsState()) {
    _syncWithApiService();
  }

  void toggleFetchError() {
    state = state.copyWith(simFetchError: !state.simFetchError);
    _syncWithApiService();
  }

  void toggleSaveError() {
    state = state.copyWith(simSaveError: !state.simSaveError);
    _syncWithApiService();
  }

  void toggleDelay() {
    state = state.copyWith(isFiveSecDelay: !state.isFiveSecDelay);
    _syncWithApiService();
  }

  void _syncWithApiService() {
    _apiService.shouldFailFetch = state.simFetchError;
    _apiService.shouldFailSave = state.simSaveError;
    _apiService.delay = state.isFiveSecDelay ? const Duration(seconds: 5) : const Duration(milliseconds: 500);
  }
}

final debugSettingsNotifierProvider =
    StateNotifierProvider<DebugSettingsNotifier, DebugSettingsState>((ref) {
  final apiService = ref.watch(noticeMockApiServiceProvider);
  return DebugSettingsNotifier(apiService);
});
