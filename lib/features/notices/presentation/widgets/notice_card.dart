import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/notice.dart';
import '../../domain/notice_category.dart';

class NoticeCard extends StatelessWidget {
  final Notice notice;
  final bool isExpanded;
  final VoidCallback onTap;
  final VoidCallback? onToggleReadState;

  const NoticeCard({
    super.key,
    required this.notice,
    required this.isExpanded,
    required this.onTap,
    this.onToggleReadState,
  });

  Color _getCategoryColor(String category) {
    switch (NoticeCategory.fromString(category)) {
      case NoticeCategory.exams:
        return AppColors.categoryExams;
      case NoticeCategory.classes:
        return AppColors.categoryClasses;
      case NoticeCategory.general:
        return AppColors.categoryGeneral;
      default:
        return AppColors.primary;
    }
  }

  String _getCategoryName(String category, String langCode) {
    switch (NoticeCategory.fromString(category)) {
      case NoticeCategory.exams:
        return 'category_exams'.tr();
      case NoticeCategory.classes:
        return 'category_classes'.tr();
      case NoticeCategory.general:
        return 'category_general'.tr();
      default:
        return category;
    }
  }

  Future<void> _launchUrl(String urlString) async {
    final Uri uri = Uri.parse(urlString);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final langCode = context.locale.languageCode;

    final cardBgColor = notice.isRead
        ? (isDark ? AppColors.darkCardBg.withValues(alpha: 0.5) : Colors.white.withValues(alpha: 0.85))
        : (isDark ? AppColors.darkCardBg : AppColors.lightCardBg);

    final titleStyle = TextStyle(
      fontSize: 16,
      fontWeight: notice.isRead ? FontWeight.w500 : FontWeight.bold,
      color: notice.isRead
          ? (isDark ? AppColors.textSecondaryDark : AppColors.textPrimaryLight.withValues(alpha: 0.8))
          : (isDark ? AppColors.textPrimaryDark : AppColors.textPrimaryLight),
    );

    final categoryColor = _getCategoryColor(notice.category);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: cardBgColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: notice.isRead
              ? Colors.transparent
              : AppColors.primary.withValues(alpha: 0.4),
          width: notice.isRead ? 0 : 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: notice.isRead
                ? Colors.black.withValues(alpha: 0.02)
                : AppColors.primary.withValues(alpha: 0.08),
            blurRadius: notice.isRead ? 4 : 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: categoryColor.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _getCategoryName(notice.category, langCode),
                        style: TextStyle(
                          color: categoryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '• ${notice.publishedAt}',
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      ),
                    ),
                    const Spacer(),
                    if (!notice.isRead)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.unreadBadgeBg,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          'status_new'.tr(),
                          style: const TextStyle(
                            color: AppColors.unreadBadgeText,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),

                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        notice.getTitle(langCode),
                        style: titleStyle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: isDark ? AppColors.textSecondaryDark : AppColors.textSecondaryLight,
                      size: 20,
                    ),
                  ],
                ),

                AnimatedCrossFade(
                  firstChild: const SizedBox.shrink(),
                  secondChild: Padding(
                    padding: const EdgeInsets.only(top: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Divider(height: 16),
                        Text(
                          notice.getBody(langCode),
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: isDark ? AppColors.textPrimaryDark.withValues(alpha: 0.9) : AppColors.textPrimaryLight.withValues(alpha: 0.9),
                          ),
                        ),
                        if (notice.attachmentUrl != null && notice.attachmentUrl!.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: () => _launchUrl(notice.attachmentUrl!),
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(Icons.attach_file, size: 16, color: AppColors.primary),
                                  const SizedBox(width: 4),
                                  Text(
                                    'attachment'.tr(),
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                  duration: const Duration(milliseconds: 250),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
