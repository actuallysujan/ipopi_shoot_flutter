class AppDateFormatter {
  AppDateFormatter._();

  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];

  static String formatShortDate(DateTime dt) {
    final local = dt.toLocal();
    final day = local.day.toString().padLeft(2, '0');
    final month = _months[local.month - 1];
    return '$day $month ${local.year}';
  }

  static String formatTime(DateTime dt) {
    final local = dt.toLocal();
    final hour24 = local.hour;
    final period = hour24 >= 12 ? 'PM' : 'AM';
    final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
    final min = local.minute.toString().padLeft(2, '0');
    return '${hour12.toString().padLeft(2, '0')}:$min $period';
  }

  static String formatDateTime(DateTime dt, {bool isAllDay = false}) {
    if (isAllDay) {
      return '${formatShortDate(dt)} (All Day)';
    }
    return '${formatShortDate(dt)}, ${formatTime(dt)}';
  }

  static String formatRange(
    DateTime start,
    DateTime end, {
    bool isAllDay = false,
  }) {
    final s = start.toLocal();
    final e = end.toLocal();
    final sameDay = s.year == e.year && s.month == e.month && s.day == e.day;

    if (isAllDay) {
      return sameDay
          ? '${formatShortDate(s)} • All Day'
          : '${formatShortDate(s)} – ${formatShortDate(e)}';
    }

    if (sameDay) {
      return '${formatShortDate(s)} • ${formatTime(s)} – ${formatTime(e)}';
    }
    return '${formatDateTime(s)} – ${formatDateTime(e)}';
  }

  static String formatRelative(DateTime? dt) {
    if (dt == null) return '';
    final diff = DateTime.now().difference(dt.toLocal());
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return formatShortDate(dt);
  }
}
