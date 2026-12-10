import 'package:flutter_hris_app/modules/shift/presentation/widget/shift_shared_widgets.dart';

/// Zona waktu resmi di Indonesia beserta offset UTC masing-masing:
/// - [wib]: Waktu Indonesia Barat (UTC+7)
/// - [wita]: Waktu Indonesia Tengah (UTC+8)
/// - [wit]: Waktu Indonesia Timur (UTC+9)
enum IndonesiaTimeZone {
  wib('WIB', Duration(hours: 7)),
  wita('WITA', Duration(hours: 8)),
  wit('WIT', Duration(hours: 9));

  final String code;
  final Duration offset;

  const IndonesiaTimeZone(this.code, this.offset);
}

/// Utilitas konversi, deteksi, dan pemformatan waktu multi zona waktu (WIB, WITA, WIT).
class IndonesiaTimeZoneHelper {
  IndonesiaTimeZoneHelper._();

  /// Mendeteksi zona waktu Indonesia berdasarkan offset perangkat saat ini.
  /// Jika perangkat berada di luar UTC+7..+9 (mis. emulator/CI UTC), fallback ke [IndonesiaTimeZone.wib].
  static IndonesiaTimeZone detectDeviceTimeZone([DateTime? reference]) {
    final offsetMinutes = (reference ?? DateTime.now()).timeZoneOffset.inMinutes;
    if (offsetMinutes == 9 * 60) return IndonesiaTimeZone.wit;
    if (offsetMinutes == 8 * 60) return IndonesiaTimeZone.wita;
    return IndonesiaTimeZone.wib;
  }

  /// Mendeteksi zona waktu Indonesia (`WIB`, `WITA`, `WIT`) secara otomatis berdasarkan
  /// koordinat GPS lokasi pengguna ([latitude], [longitude]).
  /// Jika koordinat tidak valid `(0, 0)` atau di luar wilayah Indonesia, fallback ke [detectDeviceTimeZone].
  static IndonesiaTimeZone detectTimeZoneFromCoordinates({
    required double latitude,
    required double longitude,
    DateTime? fallbackReference,
  }) {
    final inIndonesia =
        latitude >= -12.0 &&
        latitude <= 7.0 &&
        longitude >= 94.0 &&
        longitude <= 142.0;
    if (!inIndonesia) {
      return detectDeviceTimeZone(fallbackReference);
    }

    // WIT (UTC+9): Maluku, Maluku Utara (>= 127.0° BT pada lintang utara), dan Papua
    if ((latitude <= 0.3 && longitude >= 125.8) ||
        (latitude > 0.3 && longitude >= 127.0)) {
      return IndonesiaTimeZone.wit;
    }

    // WITA (UTC+8): Bali, Nusa Tenggara, Kalimantan Selatan/Timur/Utara, dan Sulawesi
    if ((latitude <= -5.5 && longitude >= 114.43) || longitude >= 114.5) {
      return IndonesiaTimeZone.wita;
    }

    // WIB (UTC+7): Sumatra, Jawa, Madura, Kalimantan Barat, dan Kalimantan Tengah
    return IndonesiaTimeZone.wib;
  }

  /// Mendeteksi [IndonesiaTimeZone] dari offset ISO-8601 (mis. `+07:00`, `+08:00`, `+09:00`).
  static IndonesiaTimeZone? extractTimeZoneFromIso(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    final match = RegExp(r'([+-])(\d{2}):?(\d{2})$').firstMatch(raw.trim());
    if (match == null) return null;
    final sign = match.group(1) == '-' ? -1 : 1;
    final hours = int.tryParse(match.group(2) ?? '') ?? 0;
    final minutes = int.tryParse(match.group(3) ?? '') ?? 0;
    final totalMinutes = sign * (hours * 60 + minutes);
    if (totalMinutes == 7 * 60) return IndonesiaTimeZone.wib;
    if (totalMinutes == 8 * 60) return IndonesiaTimeZone.wita;
    if (totalMinutes == 9 * 60) return IndonesiaTimeZone.wit;
    return null;
  }

  /// Mengonversi [dateTime] ke wall-clock DateTime sesuai [zone] (disimpan sebagai UTC container
  /// agar field `year/month/day/hour/minute/second` merepresentasikan waktu zona tersebut).
  static DateTime toZoneWallClock(DateTime dateTime, IndonesiaTimeZone zone) {
    return dateTime.toUtc().add(zone.offset);
  }

  /// Tanggal hari ini (00:00) pada [zone] berdasarkan `DateTime.now()` aktual.
  static DateTime todayInZone(IndonesiaTimeZone zone, [DateTime? now]) {
    final zoned = toZoneWallClock(now ?? DateTime.now(), zone);
    return DateTime(zoned.year, zoned.month, zoned.day);
  }

  /// Tanggal kalender (tahun/bulan/hari) dari [dateTime] pada [zone].
  static DateTime dateInZone(DateTime dateTime, IndonesiaTimeZone zone) {
    final zoned = toZoneWallClock(dateTime, zone);
    return DateTime(zoned.year, zoned.month, zoned.day);
  }

  /// Format jam `HH:mm` sesuai [zone].
  static String formatClockHm(DateTime dateTime, IndonesiaTimeZone zone) {
    final zoned = toZoneWallClock(dateTime, zone);
    final hh = zoned.hour.toString().padLeft(2, '0');
    final mm = zoned.minute.toString().padLeft(2, '0');
    return '$hh:$mm';
  }

  /// Format jam `HH:mm:ss` sesuai [zone].
  static String formatClockHms(DateTime dateTime, IndonesiaTimeZone zone) {
    final zoned = toZoneWallClock(dateTime, zone);
    final hh = zoned.hour.toString().padLeft(2, '0');
    final mm = zoned.minute.toString().padLeft(2, '0');
    final ss = zoned.second.toString().padLeft(2, '0');
    return '$hh:$mm:$ss';
  }

  /// Format jam `HH:mm ZONA` (contoh: `08:27 WIB`, `09:27 WITA`, `10:27 WIT`).
  static String formatHmWithZone(DateTime dateTime, IndonesiaTimeZone zone) {
    return '${formatClockHm(dateTime, zone)} ${zone.code}';
  }

  /// Format jam `HH:mm:ss ZONA` (contoh: `08:27:05 WIB`).
  static String formatHmsWithZone(DateTime dateTime, IndonesiaTimeZone zone) {
    return '${formatClockHms(dateTime, zone)} ${zone.code}';
  }

  /// Format hari dan tanggal lokal Indonesia sesuai [zone] (contoh: `Rab, 09 Des 2026`).
  static String formatDayDate(DateTime dateTime, IndonesiaTimeZone zone) {
    return ShiftDateHelper.formatDayDate(dateInZone(dateTime, zone));
  }

  /// Format tanggal singkat sesuai [zone] (contoh: `09 Des 2026`).
  static String formatShortDate(DateTime dateTime, IndonesiaTimeZone zone) {
    return ShiftDateHelper.formatShortDate(dateInZone(dateTime, zone));
  }

  /// Format durasi dalam format `Xj Ym` (contoh: `8j 15m`).
  static String formatDuration(Duration duration) {
    if (duration.isNegative) return '0j 0m';
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    return '${hours}j ${minutes}m';
  }

  /// Format total menit dalam format `Xj Ym`.
  static String formatMinutes(int minutes) {
    if (minutes <= 0) return '0j 0m';
    return formatDuration(Duration(minutes: minutes));
  }
}
