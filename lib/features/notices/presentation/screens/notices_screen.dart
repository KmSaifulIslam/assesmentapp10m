import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/notice_filter.dart';
import '../providers/debug_settings_provider.dart';
import '../providers/notices_provider.dart';
import '../providers/providers.dart';
import '../widgets/debug_bottom_sheet.dart';
import '../widgets/filter_bar.dart';
import '../widgets/notice_card.dart';
import '../widgets/notice_empty_view.dart';
import '../widgets/notice_error_view.dart';
import '../widgets/skeleton_notice_list.dart';

class NoticesScreen extends ConsumerWidget {
  const NoticesScreen({super.key});

  void _showDebugSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const DebugBottomSheet(),
    );
  }

  void _showRollbackSnackBar(BuildContext context, WidgetRef ref, String noticeId) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(child: Text('save_failed_rollback'.tr())),
          ],
        ),
        backgroundColor: AppColors.error,
        action: SnackBarAction(
          label: 'retry'.tr(),
          textColor: Colors.white,
          onPressed: () async {
            final success = await ref
                .read(noticesNotifierProvider.notifier)
                .markAsRead(noticeId);
            if (!success && context.mounted) {
              _showRollbackSnackBar(context, ref, noticeId);
            }
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final noticesState = ref.watch(noticesNotifierProvider);
    final filteredNoticesAsync = ref.watch(filteredNoticesProvider);
    final selectedFilter = ref.watch(selectedFilterProvider);
    final isDark = ref.watch(darkModeNotifierProvider);
    final debugSettings = ref.watch(debugSettingsNotifierProvider);

    final langCode = context.locale.languageCode;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Text('app_title'.tr()),
            if (debugSettings.simFetchError || debugSettings.simSaveError) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: AppColors.error,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Text(
                  'DEBUG',
                  style: TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ],
        ),
        actions: [
          // Mark All Read Text Button
          TextButton.icon(
            onPressed: noticesState.unreadCount == 0
                ? null
                : () async {
                    final success = await ref
                        .read(noticesNotifierProvider.notifier)
                        .markAllAsRead();
                    if (!success && context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('save_failed_rollback'.tr()),
                          backgroundColor: AppColors.error,
                          action: SnackBarAction(
                            label: 'retry'.tr(),
                            textColor: Colors.white,
                            onPressed: () => ref
                                .read(noticesNotifierProvider.notifier)
                                .markAllAsRead(),
                          ),
                        ),
                      );
                    }
                  },
            icon: const Icon(Icons.done_all, size: 18),
            label: Text(
              'mark_all_read'.tr(),
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
          ),

          // Language Switcher (EN / BN)
          IconButton(
            icon: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                border: Border.all(
                  color: isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight,
                ),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                langCode == 'en' ? 'BN' : 'EN',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
            ),
            tooltip: 'Switch Language',
            onPressed: () {
              if (langCode == 'en') {
                context.setLocale(const Locale('bn'));
              } else {
                context.setLocale(const Locale('en'));
              }
            },
          ),

          // Dark Mode Toggle
          IconButton(
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Toggle Theme',
            onPressed: () {
              ref.read(darkModeNotifierProvider.notifier).toggle();
            },
          ),

          // Debug Settings Sheet Trigger
          IconButton(
            icon: const Icon(Icons.bug_report_outlined),
            tooltip: 'Debug Settings',
            onPressed: () => _showDebugSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            const FilterBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await ref.read(noticesNotifierProvider.notifier).refreshNotices();
                },
                color: AppColors.primary,
                child: filteredNoticesAsync.when(
                  loading: () => const SkeletonNoticeList(),
                  error: (err, stack) => SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    child: SizedBox(
                      height: MediaQuery.of(context).size.height * 0.65,
                      child: NoticeErrorView(
                        onRetry: () {
                          ref.read(noticesNotifierProvider.notifier).loadNotices();
                        },
                      ),
                    ),
                  ),
                  data: (notices) {
                    if (notices.isEmpty) {
                      return SingleChildScrollView(
                        physics: const AlwaysScrollableScrollPhysics(),
                        child: SizedBox(
                          height: MediaQuery.of(context).size.height * 0.65,
                          child: NoticeEmptyView(
                            isUnreadFilter: selectedFilter == NoticeFilter.unread,
                          ),
                        ),
                      );
                    }

                    return ListView.builder(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 24),
                      itemCount: notices.length,
                      itemBuilder: (context, index) {
                        final notice = notices[index];
                        final isExpanded =
                            noticesState.expandedNoticeIds.contains(notice.id);

                        return Dismissible(
                          key: Key('notice_${notice.id}'),
                          background: Container(
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.only(left: 20),
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: notice.isRead ? AppColors.primary : AppColors.categoryClasses,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  notice.isRead ? Icons.mark_email_unread : Icons.drafts,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  notice.isRead ? 'marked_as_unread'.tr() : 'marked_as_read'.tr(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          secondaryBackground: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                            decoration: BoxDecoration(
                              color: notice.isRead ? AppColors.primary : AppColors.categoryClasses,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                Text(
                                  notice.isRead ? 'marked_as_unread'.tr() : 'marked_as_read'.tr(),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Icon(
                                  notice.isRead ? Icons.mark_email_unread : Icons.drafts,
                                  color: Colors.white,
                                ),
                              ],
                            ),
                          ),
                          confirmDismiss: (direction) async {
                            final wasRead = notice.isRead;
                            final notifier =
                                ref.read(noticesNotifierProvider.notifier);

                            bool success;
                            if (wasRead) {
                              success = await notifier.markAsUnread(notice.id);
                            } else {
                              success = await notifier.markAsRead(notice.id);
                            }

                            if (!success && context.mounted) {
                              _showRollbackSnackBar(context, ref, notice.id);
                              return false;
                            }

                            if (context.mounted) {
                              ScaffoldMessenger.of(context).hideCurrentSnackBar();
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(
                                    wasRead ? 'marked_as_unread'.tr() : 'marked_as_read'.tr(),
                                  ),
                                  action: SnackBarAction(
                                    label: 'undo'.tr(),
                                    textColor: AppColors.primary,
                                    onPressed: () {
                                      if (wasRead) {
                                        notifier.markAsRead(notice.id);
                                      } else {
                                        notifier.markAsUnread(notice.id);
                                      }
                                    },
                                  ),
                                ),
                              );
                            }
                            return false; // Don't remove item from list, just update state
                          },
                          child: NoticeCard(
                            notice: notice,
                            isExpanded: isExpanded,
                            onTap: () async {
                              final success = await ref
                                  .read(noticesNotifierProvider.notifier)
                                  .toggleExpandNotice(notice.id);
                              if (!success && context.mounted) {
                                _showRollbackSnackBar(context, ref, notice.id);
                              }
                            },
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
