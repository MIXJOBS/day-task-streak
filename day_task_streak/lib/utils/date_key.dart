/// 日付キー（YYYY-MM-DD形式）を扱うユーティリティ
/// 
/// 設計意図:
/// - 日付の「日」部分のみを扱うことでタイムゾーン問題を回避
/// - 文字列比較で日付の前後関係を判定可能
/// - Hiveのキーとして直接使用可能

/// DateTimeから日付キー（YYYY-MM-DD）を生成
String toDateKey(DateTime dateTime) {
  final year = dateTime.year.toString().padLeft(4, '0');
  final month = dateTime.month.toString().padLeft(2, '0');
  final day = dateTime.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// 今日の日付キーを取得
String getTodayKey() {
  return toDateKey(DateTime.now());
}

/// 昨日の日付キーを取得
String getYesterdayKey() {
  final yesterday = DateTime.now().subtract(const Duration(days: 1));
  return toDateKey(yesterday);
}

/// 日付キーからDateTimeに変換（時刻は00:00:00）
DateTime fromDateKey(String dateKey) {
  final parts = dateKey.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// 2つの日付キーが同じ日かどうか
bool isSameDay(String dateKey1, String dateKey2) {
  return dateKey1 == dateKey2;
}

/// dateKey1がdateKey2より前かどうか
bool isBefore(String dateKey1, String dateKey2) {
  return dateKey1.compareTo(dateKey2) < 0;
}

/// dateKey1がdateKey2より後かどうか
bool isAfter(String dateKey1, String dateKey2) {
  return dateKey1.compareTo(dateKey2) > 0;
}

/// 指定日付キーの月の最初の日を取得
String getFirstDayOfMonth(String dateKey) {
  final parts = dateKey.split('-');
  return '${parts[0]}-${parts[1]}-01';
}

/// 指定日付キーの月の最後の日を取得
String getLastDayOfMonth(String dateKey) {
  final dt = fromDateKey(dateKey);
  final lastDay = DateTime(dt.year, dt.month + 1, 0);
  return toDateKey(lastDay);
}
