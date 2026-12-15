
enum OvertimeStatus {
  pending,
  approved,
  rejected,
  cancelled;

  String get value => name.toUpperCase();

  String get label {
    switch (this) {
      case OvertimeStatus.pending:
        return 'Menunggu';
      case OvertimeStatus.approved:
        return 'Disetujui';
      case OvertimeStatus.rejected:
        return 'Ditolak';
      case OvertimeStatus.cancelled:
        return 'Dibatalkan';
    }
  }

  static OvertimeStatus fromValue(String? value) {
    switch (value?.trim().toUpperCase()) {
      case 'APPROVED':
        return OvertimeStatus.approved;
      case 'REJECTED':
        return OvertimeStatus.rejected;
      case 'CANCELLED':
        return OvertimeStatus.cancelled;
      case 'PENDING':
      default:
        return OvertimeStatus.pending;
    }
  }
}
