/// Reusable date formatting used across multiple screens.
class DateFormatter {
  DateFormatter._();

  static const _months = [
    '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// "15/1/2025"
  static String short(DateTime d) => '${d.day}/${d.month}/${d.year}';

  /// "15 Jan 2025, 09:30"
  static String full(DateTime d) {
    return '${d.day} ${_months[d.month]} ${d.year}, '
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}';
  }

  /// "just now", "5m ago", "2h ago", or date
  static String relative(DateTime time) {
    final diff = DateTime.now().difference(time);
    if (diff.inSeconds < 60) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return short(time);
  }
}