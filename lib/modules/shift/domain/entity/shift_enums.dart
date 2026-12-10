/// Sub-tab aktif pada modul Shift & Presensi.
enum ShiftSubTab {
  attendance('Data Presensi'),
  roster('Penugasan Shift'),
  master('Master Shift');

  final String label;
  const ShiftSubTab(this.label);
}

/// Status presensi karyawan sesuai desain Stitch.
enum AttendanceStatus {
  present('PRESENT'),
  late('LATE'),
  absent('ABSENT'),
  leave('LEAVE');

  final String label;
  const AttendanceStatus(this.label);

  static AttendanceStatus fromValue(String val) {
    switch (val.toUpperCase()) {
      case 'PRESENT':
        return present;
      case 'LATE':
        return late;
      case 'ABSENT':
        return absent;
      default:
        return leave;
    }
  }

  String get display {
    switch (this) {
      case present:
        return 'Hadir';
      case late:
        return 'Telat';
      case absent:
        return 'Tidak Hadadir';
      case leave:
        return 'Izin';
    }
  }
}

/// Filter status untuk Master Shift.
enum ShiftStatusFilter {
  all('Status: Semua'),
  active('Status: Aktif'),
  inactive('Status: Nonaktif');

  final String label;
  const ShiftStatusFilter(this.label);
}
