import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';
import '../../domain/notice_filter.dart';
import '../../domain/notice_repository.dart';
import 'providers.dart';

class NoticesState {
  final AsyncValue<List<Notice>> notices;
  final Set<String> expandedNoticeIds;
  final Set<String> pendingActionIds;

  const NoticesState({
    required this.notices,
    this.expandedNoticeIds = const {},
    this.pendingActionIds = const {},
  });

  int get unreadCount {
    return notices.maybeWhen(
      data: (list) => list.where((n) => !n.isRead).length,
      orElse: () => 0,
    );
  }

  NoticesState copyWith({
    AsyncValue<List<Notice>>? notices,
    Set<String>? expandedNoticeIds,
    Set<String>? pendingActionIds,
  }) {
    return NoticesState(
      notices: notices ?? this.notices,
      expandedNoticeIds: expandedNoticeIds ?? this.expandedNoticeIds,
      pendingActionIds: pendingActionIds ?? this.pendingActionIds,
    );
  }
}

class NoticesNotifier extends StateNotifier<NoticesState> {
  final NoticeRepository _repository;

  NoticesNotifier(this._repository) : super(const NoticesState(notices: AsyncValue.loading())) {
    loadNotices();
  }

  Future<void> loadNotices() async {
    state = state.copyWith(notices: const AsyncValue.loading());
    try {
      final list = await _repository.getNotices();
      state = state.copyWith(notices: AsyncValue.data(list));
    } catch (e, st) {
      state = state.copyWith(notices: AsyncValue.error(e, st));
    }
  }

  Future<void> refreshNotices() async {
    try {
      final list = await _repository.getNotices();
      state = state.copyWith(notices: AsyncValue.data(list));
    } catch (e, st) {
      // If error occurs on refresh, update state error
      state = state.copyWith(notices: AsyncValue.error(e, st));
    }
  }

  Future<bool> toggleExpandNotice(String noticeId) async {
    final currentExpanded = Set<String>.from(state.expandedNoticeIds);
    final isExpanding = !currentExpanded.contains(noticeId);

    if (isExpanding) {
      currentExpanded.add(noticeId);
    } else {
      currentExpanded.remove(noticeId);
    }

    state = state.copyWith(expandedNoticeIds: currentExpanded);

    // If expanding an UNREAD notice, mark as read optimistically
    if (isExpanding) {
      final currentList = state.notices.valueOrNull;
      if (currentList != null) {
        final notice = currentList.firstWhere(
          (n) => n.id == noticeId,
          orElse: () => const Notice(
            id: '',
            category: '',
            titleEn: '',
            titleBn: '',
            bodyEn: '',
            bodyBn: '',
            publishedAt: '',
            isRead: true,
          ),
        );

        if (notice.id.isNotEmpty && !notice.isRead) {
          return await markAsRead(noticeId);
        }
      }
    }

    return true;
  }

  Future<bool> markAsRead(String noticeId) async {
    // Prevent double taps
    if (state.pendingActionIds.contains(noticeId)) return true;

    final currentList = state.notices.valueOrNull;
    if (currentList == null) return true;

    final noticeIndex = currentList.indexWhere((n) => n.id == noticeId);
    if (noticeIndex == -1) return true;

    final originalNotice = currentList[noticeIndex];
    if (originalNotice.isRead) return true; // Already read

    // 1. Add to pending actions
    final newPending = Set<String>.from(state.pendingActionIds)..add(noticeId);

    // 2. Optimistic update
    final updatedList = List<Notice>.from(currentList);
    updatedList[noticeIndex] = originalNotice.copyWith(isRead: true);

    state = state.copyWith(
      notices: AsyncValue.data(updatedList),
      pendingActionIds: newPending,
    );

    // 3. Perform network save
    try {
      await _repository.markAsRead(noticeId);
      final finalPending = Set<String>.from(state.pendingActionIds)..remove(noticeId);
      state = state.copyWith(pendingActionIds: finalPending);
      return true;
    } catch (e) {
      // 4. Rollback kindly if save fails
      final rollbackList = List<Notice>.from(state.notices.valueOrNull ?? []);
      final idx = rollbackList.indexWhere((n) => n.id == noticeId);
      if (idx != -1) {
        rollbackList[idx] = originalNotice; // Revert to unread
      }

      final finalPending = Set<String>.from(state.pendingActionIds)..remove(noticeId);
      state = state.copyWith(
        notices: AsyncValue.data(rollbackList),
        pendingActionIds: finalPending,
      );

      return false; // Return false to indicate failure for UI rollback Snackbar
    }
  }

  Future<bool> markAsUnread(String noticeId) async {
    if (state.pendingActionIds.contains(noticeId)) return true;

    final currentList = state.notices.valueOrNull;
    if (currentList == null) return true;

    final noticeIndex = currentList.indexWhere((n) => n.id == noticeId);
    if (noticeIndex == -1) return true;

    final originalNotice = currentList[noticeIndex];
    if (!originalNotice.isRead) return true;

    final newPending = Set<String>.from(state.pendingActionIds)..add(noticeId);

    final updatedList = List<Notice>.from(currentList);
    updatedList[noticeIndex] = originalNotice.copyWith(isRead: false);

    state = state.copyWith(
      notices: AsyncValue.data(updatedList),
      pendingActionIds: newPending,
    );

    try {
      await _repository.markAsUnread(noticeId);
      final finalPending = Set<String>.from(state.pendingActionIds)..remove(noticeId);
      state = state.copyWith(pendingActionIds: finalPending);
      return true;
    } catch (e) {
      final rollbackList = List<Notice>.from(state.notices.valueOrNull ?? []);
      final idx = rollbackList.indexWhere((n) => n.id == noticeId);
      if (idx != -1) {
        rollbackList[idx] = originalNotice;
      }

      final finalPending = Set<String>.from(state.pendingActionIds)..remove(noticeId);
      state = state.copyWith(
        notices: AsyncValue.data(rollbackList),
        pendingActionIds: finalPending,
      );

      return false;
    }
  }

  Future<bool> markAllAsRead() async {
    final currentList = state.notices.valueOrNull;
    if (currentList == null || currentList.every((n) => n.isRead)) return true;

    final originalList = List<Notice>.from(currentList);

    // Optimistic update all unread to read
    final optimisticList = currentList.map((n) => n.copyWith(isRead: true)).toList();
    state = state.copyWith(notices: AsyncValue.data(optimisticList));

    try {
      await _repository.markAllAsRead();
      return true;
    } catch (e) {
      // Rollback kindly
      state = state.copyWith(notices: AsyncValue.data(originalList));
      return false;
    }
  }
}

final noticesNotifierProvider =
    StateNotifierProvider<NoticesNotifier, NoticesState>((ref) {
  final repository = ref.watch(noticeRepositoryProvider);
  return NoticesNotifier(repository);
});

// Computed provider for filtered notice list based on active filters
final filteredNoticesProvider = Provider<AsyncValue<List<Notice>>>((ref) {
  final noticesState = ref.watch(noticesNotifierProvider);
  final filter = ref.watch(selectedFilterProvider);
  final category = ref.watch(selectedCategoryProvider);

  return noticesState.notices.whenData((list) {
    return list.where((notice) {
      final matchesFilter = filter == NoticeFilter.all || (filter == NoticeFilter.unread && !notice.isRead);
      final matchesCategory = category == NoticeCategory.all || notice.category.toLowerCase() == category.key.toLowerCase();
      return matchesFilter && matchesCategory;
    }).toList();
  });
});
