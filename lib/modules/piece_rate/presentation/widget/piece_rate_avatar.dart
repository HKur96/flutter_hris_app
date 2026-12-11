import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/core/utils/currency_formatter.dart';

/// Format nominal ala Stitch dengan spasi setelah `Rp`, misalnya `Rp 42.650.000`.
String formatPieceRateRp(double value) =>
    CurrencyFormatter.format(value).replaceFirst('Rp', 'Rp ');

/// Pill kompensasi karyawan pada konteks borongan (sesuai stitch):
/// hybrid → info "Hybrid", performance → success "Borongan",
/// fixed → neutral "Tetap".
class PieceRateCompensationPill extends StatelessWidget {
  final CompensationType type;

  const PieceRateCompensationPill({super.key, required this.type});

  @override
  Widget build(BuildContext context) {
    final (label, bg, border, fg) = switch (type) {
      CompensationType.hybrid => (
        'Hybrid',
        AppColors.statusInfoBg,
        AppColors.statusInfoBorder,
        AppColors.statusInfo,
      ),
      CompensationType.performance => (
        'Borongan',
        AppColors.statusSuccessBg,
        AppColors.statusSuccessBorder,
        AppColors.statusSuccess,
      ),
      CompensationType.fixed => (
        'Tetap',
        AppColors.surfaceContainerLow,
        AppColors.outlineVariant,
        AppColors.onSurfaceVariant,
      ),
    };
    return _PieceRatePill(label: label, bg: bg, border: border, fg: fg);
  }
}

/// Pill status item katalog: "Aktif" (success) / "Nonaktif" (error).
class PieceRateStatusPill extends StatelessWidget {
  final bool isActive;

  const PieceRateStatusPill({super.key, required this.isActive});

  @override
  Widget build(BuildContext context) {
    return _PieceRatePill(
      label: isActive ? 'Aktif' : 'Nonaktif',
      bg: isActive ? AppColors.statusSuccessBg : AppColors.statusDangerBg,
      border: isActive
          ? AppColors.statusSuccessBorder
          : AppColors.statusDangerBorder,
      fg: isActive ? AppColors.statusSuccess : AppColors.statusDanger,
    );
  }
}

/// Chip kode item mono dengan latar surface-container-low dan border tipis.
class PieceRateCodeChip extends StatelessWidget {
  final String code;
  final bool muted;

  const PieceRateCodeChip({super.key, required this.code, this.muted = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.gutterSm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Text(
        code,
        style: AppTypography.monoSm.copyWith(
          color: muted ? AppColors.onSurfaceVariant : AppColors.onSurface,
        ),
      ),
    );
  }
}

class _PieceRatePill extends StatelessWidget {
  final String label;
  final Color bg;
  final Color border;
  final Color fg;

  const _PieceRatePill({
    required this.label,
    required this.bg,
    required this.border,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppRadius.small),
        border: Border.all(color: border),
      ),
      child: Text(label, style: AppTypography.labelSm.copyWith(color: fg)),
    );
  }
}

/// Avatar inisial karyawan untuk tabel/kartu borongan.
class PieceRateEmployeeAvatar extends StatelessWidget {
  final String name;
  final double size;

  const PieceRateEmployeeAvatar({
    super.key,
    required this.name,
    this.size = 36,
  });

  String get _initials {
    final parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      final word = parts.first;
      return (word.length >= 2 ? word.substring(0, 2) : word).toUpperCase();
    }
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        _initials,
        style: AppTypography.labelSm.copyWith(
          color: AppColors.primary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Thumbnail item produksi: gambar dari API bila ada, fallback ikon.
class PieceRateItemThumb extends StatelessWidget {
  final String? image;
  final double size;

  const PieceRateItemThumb({super.key, this.image, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final url = image?.trim() ?? '';
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      ),
      clipBehavior: Clip.antiAlias,
      child: url.isNotEmpty
          ? Image.network(
              url,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => const Icon(
                Icons.image_outlined,
                size: 18,
                color: AppColors.primary,
              ),
            )
          : const Icon(
              Icons.image_outlined,
              size: 18,
              color: AppColors.primary,
            ),
    );
  }
}
