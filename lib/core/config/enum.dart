import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/shared/widget/navigation/sixbox_action_item.dart';

enum DialogType { confirm, alert }

enum Role {
  owner,
  admin,
  manager,
  employee;

  static Role fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'owner':
        return owner;
      case 'admin':
        return admin;
      case 'manager':
        return manager;
      default:
        return employee;
    }
  }

  String get display {
    switch (this) {
      case owner:
        return 'Owner';
      case admin:
        return 'Admin';
      case manager:
        return 'Manager';
      default:
        return 'Karyawan';
    }
  }
}

enum CompensationType {
  fixed(
    'Gaji Pokok Tetap',
    'Dihitung dari gaji bulanan/harian tetap + lembur dan tunjangan. Cocok untuk kasir, admin, staf toko.',
  ),
  performance(
    'Upah Borongan Murni (Hasil Produksi)',
    'Tanpa gaji pokok. Upah dihitung per jumlah barang jadi yang diselesaikan. Cocok untuk penjahit tas, tukang pola.',
  ),
  hybrid(
    'Sistem Hybrid (Gaji Pokok + Upah Borongan)',
    'Menerima gaji pokok dasar ditambah insentif upah per barang jadi yang dihasilkan. Cocok untuk master tailor.',
  );

  final String title;
  final String subtitle;
  const CompensationType(this.title, this.subtitle);

  static CompensationType fromValue(String val) {
    switch (val) {
      case 'fixed':
        return fixed;
      case 'performance':
        return performance;
      default:
        return hybrid;
    }
  }
}

enum IndustryType {
  manufacturing(
    'Custom Manufaktur & Konveksi',
    'Penjahit, tas custom, bordir, kerajinan tangan',
  ),
  retail(
    'Toko Retail & Toko Grosir',
    'Minimarket, toko fashion, optik, apotek',
  ),
  fnb('Cafe, Bakery & F&B', 'Coffee shop, restoran, kedai makanan'),
  lainnya('Lainnya', 'Tuliskan bidang usaha Anda');

  final String title;
  final String subtitle;
  const IndustryType(this.title, this.subtitle);
}

enum MainNav {
  beranda,
  karyawan,
  shiftPresensi,
  borongan,
  approval,
  payroll,
  pengaturan,
  lembur;

  String get display => switch (this) {
    MainNav.beranda => 'Beranda',
    MainNav.karyawan => 'Karyawan',
    MainNav.shiftPresensi => 'Shift & Presensi',
    MainNav.borongan => 'Borongan',
    MainNav.approval => 'Approval',
    MainNav.payroll => 'Payroll',
    MainNav.pengaturan => 'Pengaturan',
    MainNav.lembur => 'Lembur',
  };

  IconData get icon => switch (this) {
    MainNav.beranda => Icons.home_outlined,
    MainNav.karyawan => Icons.group_outlined,
    MainNav.shiftPresensi => Icons.date_range_outlined,
    MainNav.borongan => Icons.inventory_2_outlined,
    MainNav.approval => Icons.task_alt_outlined,
    MainNav.payroll => Icons.payments_outlined,
    MainNav.pengaturan => Icons.settings_outlined,
    MainNav.lembur => Icons.access_time_outlined,
  };
}

enum ApprovalBadgeTone { warning, info, neutral }

/// Tab aktif pada halaman Manajemen Karyawan & Akun.
enum EmployeeAccountTab { employees, users }

// Menu aktif pada halaman Manajemen Karyawan & Akun tampilan mobile.
List<SixboxActionItem> employeesMenu = [
  SixboxActionItem(id: 'employees', label: 'Data Karyawan'),
  SixboxActionItem(id: 'users', label: 'Akses Login'),
];

// Menu aktif pada halaman Manajemen Shift tampilan mobile.
List<SixboxActionItem> shiftsMenu = [
  SixboxActionItem(
    id: 'attendance',
    label: 'Data Presensi',
  ),
  SixboxActionItem(
    id: 'roster',
    label: 'Penugasan Shift',
  ),
  SixboxActionItem(
    id: 'master',
    label: 'Master Shift',
  ),
];

/// Pilihan filter chip cepat pada tampilan mobile Data Karyawan.
enum EmployeeMobileFilter {
  all('Semua'),
  active('ACTIVE'),
  fixed('Tetap'),
  performance('Borongan'),
  hybrid('Hybrid');

  final String label;
  const EmployeeMobileFilter(this.label);
}

enum EmploymentStatus {
  active,
  inactive;

  static EmploymentStatus fromValue(String val) {
    switch (val.toLowerCase()) {
      case 'active':
        return active;
      default:
        return inactive;
    }
  }
}

enum PresenceHistoryStatus {
  present,
  late,
  leave,
  absent;

  static PresenceHistoryStatus fromValue(String val) {
    switch (val.toUpperCase().trim()) {
      case 'PRESENT':
        return present;
      case 'LATE':
        return late;
      case 'LEAVE':
        return leave;
      default:
        return absent;
    }
  }
}
