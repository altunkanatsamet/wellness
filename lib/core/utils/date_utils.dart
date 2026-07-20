class AppDateUtils {
  AppDateUtils._();

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static bool isSameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  static String dayKey(DateTime d) {
    final dd = dateOnly(d);
    return '${dd.year}-${dd.month.toString().padLeft(2, '0')}-${dd.day.toString().padLeft(2, '0')}';
  }

  static List<DateTime> lastNDays(int n, {DateTime? end}) {
    final last = dateOnly(end ?? DateTime.now());
    return List.generate(n, (i) => last.subtract(Duration(days: n - 1 - i)));
  }

  static DateTime startOfWeek(DateTime d) {
    final date = dateOnly(d);
    return date.subtract(Duration(days: date.weekday - 1));
  }

  static const List<String> weekdaysTr = ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'];
  static const List<String> monthsTr = [
    'Ocak', 'Şubat', 'Mart', 'Nisan', 'Mayıs', 'Haziran',
    'Temmuz', 'Ağustos', 'Eylül', 'Ekim', 'Kasım', 'Aralık'
  ];

  static String formatFullTr(DateTime d) => '${d.day} ${monthsTr[d.month - 1]} ${d.year}';
  static String formatShortTr(DateTime d) => '${d.day} ${monthsTr[d.month - 1]}';
}
