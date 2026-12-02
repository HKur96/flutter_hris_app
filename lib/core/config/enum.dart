enum Role {
  owner,
  admin,
  employee;

  static Role fromValue(String value) {
    switch (value.toLowerCase()) {
      case 'owner':
        return owner;
      case 'admin':
        return admin;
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
  presensi,
  borongan,
  approval,
  payroll,
  pengaturan,
}
