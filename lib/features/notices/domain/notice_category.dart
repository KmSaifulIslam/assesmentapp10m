enum NoticeCategory {
  all,
  exams,
  classes,
  general;

  String get key => name;

  static NoticeCategory fromString(String category) {
    switch (category.toLowerCase()) {
      case 'exams':
        return NoticeCategory.exams;
      case 'classes':
        return NoticeCategory.classes;
      case 'general':
        return NoticeCategory.general;
      default:
        return NoticeCategory.all;
    }
  }
}
