/// State Hero Card "Presensi Hari Ini" pada halaman presensi karyawan:
/// - [notCheckedIn] (State A): Belum Check-In
/// - [workingPresent] (State B): Sedang Bekerja (tepat waktu / PRESENT)
/// - [workingLate] (State B2): Sedang Bekerja (terlambat / LATE)
/// - [completed] (State C): Presensi Selesai (sudah Check-Out)
/// - [blockedError] (State D): Error / akun belum terhubung ke data karyawan
enum EmployeePresenceHeroState {
  notCheckedIn,
  workingPresent,
  workingLate,
  completed,
  blockedError,
}

/// Sub-tab aktif pada halaman Presensi Karyawan.
enum EmployeePresenceSubTab {
  schedule('Jadwal Shift Saya'),
  history('Riwayat Presensi');

  final String label;
  const EmployeePresenceSubTab(this.label);
}

/// Pilihan filter periode pada Riwayat Presensi Karyawan.
enum PresenceHistoryPeriod {
  thisMonth('Bulan Ini'),
  last7Days('7 Hari'),
  customDate('Pilih Tanggal');

  final String label;
  const PresenceHistoryPeriod(this.label);
}

/// Pilihan filter rentang pada Jadwal Shift Saya.
enum PresenceShiftRange {
  next7Days('7 Hari Ke Depan'),
  thisMonth('Bulan Ini'),
  custom('Rentang Kustom');

  final String label;
  const PresenceShiftRange(this.label);
}
