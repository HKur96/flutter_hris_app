class DateRangeHelper {
  // Private constructor agar class ini tidak bisa di-instansiasi (opsional)
  DateRangeHelper._();

  /// Mengembalikan tanggal 3 hari yang lalu (jam dinormalisasi ke 00:00:00)
  static DateTime get startDate {
    final now = DateTime.now();
    final start = now.subtract(const Duration(days: 3));
    return DateTime(start.year, start.month, start.day);
  }

  /// Mengembalikan tanggal 3 hari ke depan (jam diatur ke akhir hari 23:59:59)
  static DateTime get endDate {
    final now = DateTime.now();
    final end = now.add(const Duration(days: 3));
    return DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
  }

  /// Alternatif jika ingin mendapatkannya sekaligus (menggunakan Dart 3 Record)
  static ({DateTime startDate, DateTime endDate}) get range {
    return (startDate: startDate, endDate: endDate);
  }
}
