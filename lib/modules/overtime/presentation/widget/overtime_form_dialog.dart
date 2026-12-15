import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/theme/app_theme.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:intl/intl.dart';

/// Dialog untuk membuat pengajuan lembar baru.
/// [isAdmin] true jika form ditampilkan oleh admin (dengan employee selector),
/// false jika oleh karyawan sendiri (tanpa employee selector).
Future<OvertimeRequestDraft?> showOvertimeFormDialog({
  required BuildContext context,
  required bool isAdmin,
  List<Map<String, String>> employees = const [],
  String? initialEmployeeId,
  DateTime? initialDate,
  TimeOfDay? initialStartTime,
  TimeOfDay? initialEndTime,
  String? initialReason,
}) async {
  final dateNotifier = ValueNotifier<DateTime>(initialDate ?? DateTime.now());
  final startTimeNotifier = ValueNotifier<TimeOfDay>(
    initialStartTime ?? const TimeOfDay(hour: 18, minute: 0),
  );
  final endTimeNotifier = ValueNotifier<TimeOfDay>(
    initialEndTime ?? const TimeOfDay(hour: 21, minute: 0),
  );
  final reasonController = TextEditingController(text: initialReason ?? '');
  final employeeNotifier = ValueNotifier<String?>(initialEmployeeId);
  final errorNotifier = ValueNotifier<String?>('');

  return showDialog<OvertimeRequestDraft>(
    context: context,
    barrierDismissible: false,
    builder: (dialogContext) {
      return ValueListenableBuilder<String?>(
        valueListenable: employeeNotifier,
        builder: (context, selectedEmployee, child) {
          return ValueListenableBuilder<DateTime>(
            valueListenable: dateNotifier,
            builder: (context, selectedDate, child) {
              return ValueListenableBuilder<TimeOfDay>(
                valueListenable: startTimeNotifier,
                builder: (context, startTime, child) {
                  return ValueListenableBuilder<TimeOfDay>(
                    valueListenable: endTimeNotifier,
                    builder: (context, endTime, child) {
                      final startDateTime = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        startTime.hour,
                        startTime.minute,
                      );
                      final endDateTime = DateTime(
                        selectedDate.year,
                        selectedDate.month,
                        selectedDate.day,
                        endTime.hour,
                        endTime.minute,
                      );
                      final durationMinutes = endDateTime
                          .difference(startDateTime)
                          .inMinutes;
                      final durationLabel = _formatDuration(durationMinutes);
                      final hasError =
                          durationMinutes < 15 || durationMinutes > 720;

                      return Dialog(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 560,
                            maxHeight: 650,
                          ),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _buildHeader(dialogContext, isAdmin),
                                const SizedBox(height: AppSpacing.gutterMd),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.gutterXl,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      if (isAdmin) ...[
                                        _buildEmployeeSelector(
                                          employees,
                                          selectedEmployee,
                                          employeeNotifier,
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.gutterMd,
                                        ),
                                      ],
                                      _buildDatePicker(
                                        dialogContext,
                                        selectedDate,
                                        dateNotifier,
                                      ),
                                      const SizedBox(
                                        height: AppSpacing.gutterMd,
                                      ),
                                      _buildTimePickers(
                                        dialogContext,
                                        startTime,
                                        endTime,
                                        startTimeNotifier,
                                        endTimeNotifier,
                                      ),
                                      const SizedBox(
                                        height: AppSpacing.gutterMd,
                                      ),
                                      _buildDurationPreview(durationLabel),
                                      const SizedBox(
                                        height: AppSpacing.gutterMd,
                                      ),
                                      _buildReasonField(reasonController),
                                      const SizedBox(
                                        height: AppSpacing.gutterMd,
                                      ),
                                      if (hasError) ...[
                                        _buildErrorAlert(
                                          durationMinutes < 15
                                              ? 'Durasi lembur minimal 15 menit.'
                                              : 'Durasi lembur maksimal 12 jam.',
                                        ),
                                        const SizedBox(
                                          height: AppSpacing.gutterMd,
                                        ),
                                      ],
                                      _buildFooter(
                                        dialogContext,
                                        isAdmin,
                                        selectedEmployee,
                                        startDateTime,
                                        endDateTime,
                                        reasonController.text,
                                        hasError,
                                        errorNotifier,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  );
                },
              );
            },
          );
        },
      );
    },
  );
}

Widget _buildHeader(BuildContext context, bool isAdmin) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterXl),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(bottom: BorderSide(color: AppColors.outlineVariant)),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            IconButton(
              icon: const Icon(
                Icons.close,
                size: 20,
                color: AppColors.onSurfaceVariant,
              ),
              onPressed: () => Navigator.pop(context),
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
            ),
            const Spacer(),
          ],
        ),
        Text('Ajukan Lembur', style: AppTypography.titleMd),
        const SizedBox(height: AppSpacing.gutterXs),
        Text(
          isAdmin
              ? 'Buat pengajuan lembur untuk karyawan aktif.'
              : 'Isi tanggal dan waktu lembur sesuai kebutuhan pekerjaan.',
          style: AppTypography.bodyMd.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
      ],
    ),
  );
}

Widget _buildEmployeeSelector(
  List<Map<String, String>> employees,
  String? selectedEmployee,
  ValueNotifier<String?> employeeNotifier,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Karyawan',
        style: AppTypography.labelLg.copyWith(color: AppColors.onSurface),
      ),
      const SizedBox(height: AppSpacing.gutterXs),
      DropdownButtonFormField<String>(
        initialValue: selectedEmployee,
        decoration: InputDecoration(
          hintText: 'Pilih karyawan...',
          hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.onSurface),
          ),
        ),
        items: employees.map((emp) {
          return DropdownMenuItem<String>(
            value: emp['id'],
            child: Text(
              '${emp['name']} — ${emp['nik']}',
              style: AppTypography.bodyMd,
            ),
          );
        }).toList(),
        onChanged: (value) {
          employeeNotifier.value = value;
        },
      ),
    ],
  );
}

Widget _buildDatePicker(
  BuildContext context,
  DateTime selectedDate,
  ValueNotifier<DateTime> dateNotifier,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Tanggal Lembur',
        style: AppTypography.labelLg.copyWith(color: AppColors.onSurface),
      ),
      const SizedBox(height: AppSpacing.gutterXs),
      InkWell(
        onTap: () async {
          final picked = await showDatePicker(
            context: context,
            firstDate: DateTime(2020, 1, 1),
            lastDate: DateTime(2030, 12, 31),
            initialDate: selectedDate,
            locale: const Locale('in', 'ID'),
          );
          if (picked != null) dateNotifier.value = picked;
        },
        borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 12,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            border: Border.all(color: AppColors.outlineVariant),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.calendar_today,
                size: 16,
                color: AppColors.onSurfaceVariant,
              ),
              const SizedBox(width: AppSpacing.gutterSm),
              Expanded(
                child: Text(
                  DateFormat('dd/MM/yyyy').format(selectedDate),
                  style: AppTypography.bodyMd.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ],
  );
}

Widget _buildTimePickers(
  BuildContext context,
  TimeOfDay startTime,
  TimeOfDay endTime,
  ValueNotifier<TimeOfDay> startTimeNotifier,
  ValueNotifier<TimeOfDay> endTimeNotifier,
) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waktu Mulai',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                InkWell(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: startTime,
                    );
                    if (picked != null) startTimeNotifier.value = picked;
                  },
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Expanded(
                          child: Text(
                            _formatTimeOfDay(startTime),
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.gutterSm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Waktu Selesai',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
                const SizedBox(height: AppSpacing.gutterXs),
                InkWell(
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: endTime,
                    );
                    if (picked != null) endTimeNotifier.value = picked;
                  },
                  borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.gutterMd,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(
                        AppSpacing.radiusDefault,
                      ),
                      border: Border.all(color: AppColors.outlineVariant),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          size: 16,
                          color: AppColors.onSurfaceVariant,
                        ),
                        const SizedBox(width: AppSpacing.gutterSm),
                        Expanded(
                          child: Text(
                            _formatTimeOfDay(endTime),
                            style: AppTypography.bodyMd.copyWith(
                              color: AppColors.onSurface,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}

Widget _buildDurationPreview(String durationLabel) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterMd),
    decoration: BoxDecoration(
      color: AppColors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.outlineVariant),
    ),
    child: Row(
      children: [
        Text(
          'Estimasi Durasi',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const Spacer(),
        Text(
          durationLabel,
          style: AppTypography.labelLg.copyWith(
            color: AppColors.onSurface,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget _buildReasonField(TextEditingController reasonController) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        'Alasan Lembur',
        style: AppTypography.labelLg.copyWith(color: AppColors.onSurface),
      ),
      const SizedBox(height: AppSpacing.gutterXs),
      TextField(
        controller: reasonController,
        maxLines: 3,
        style: AppTypography.bodyMd.copyWith(color: AppColors.onSurface),
        decoration: InputDecoration(
          hintText:
              'Jelaskan pekerjaan yang perlu diselesaikan di luar jam kerja...',
          hintStyle: AppTypography.bodyMd.copyWith(color: AppColors.textMuted),
          filled: true,
          fillColor: AppColors.surface,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.gutterMd,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.outlineVariant),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
            borderSide: const BorderSide(color: AppColors.onSurface),
          ),
        ),
      ),
    ],
  );
}

Widget _buildErrorAlert(String message) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterMd),
    decoration: BoxDecoration(
      color: AppColors.statusDangerBg,
      borderRadius: BorderRadius.circular(AppSpacing.radiusDefault),
      border: Border.all(color: AppColors.statusDangerBorder),
    ),
    child: Row(
      children: [
        const Icon(Icons.error, size: 18, color: AppColors.statusDanger),
        const SizedBox(width: AppSpacing.gutterSm),
        Expanded(
          child: Text(
            message,
            style: AppTypography.bodyMd.copyWith(color: AppColors.statusDanger),
          ),
        ),
      ],
    ),
  );
}

Widget _buildFooter(
  BuildContext dialogContext,
  bool isAdmin,
  String? selectedEmployee,
  DateTime startDateTime,
  DateTime endDateTime,
  String reason,
  bool hasError,
  ValueNotifier<String?> errorNotifier,
) {
  return Container(
    padding: const EdgeInsets.all(AppSpacing.gutterXl),
    decoration: BoxDecoration(
      color: AppColors.surface,
      border: Border(top: BorderSide(color: AppColors.outlineVariant)),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: AppColors.surface,
                  side: const BorderSide(color: AppColors.outlineVariant),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
                child: Text(
                  'Batal',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onSurface,
                  ),
                ),
              ),
            ),
            const SizedBox(width: AppSpacing.gutterSm),
            Expanded(
              child: FilledButton(
                onPressed: hasError
                    ? null
                    : () {
                        if (isAdmin &&
                            (selectedEmployee == null ||
                                selectedEmployee.isEmpty)) {
                          errorNotifier.value = 'Karyawan wajib dipilih.';
                          return;
                        }
                        if (reason.trim().isEmpty) {
                          errorNotifier.value = 'Alasan lembur wajib diisi.';
                          return;
                        }
                        Navigator.pop(
                          dialogContext,
                          OvertimeRequestDraft(
                            employeeId: selectedEmployee ?? '',
                            overtimeDate: startDateTime,
                            startTime: startDateTime,
                            endTime: endDateTime,
                            reason: reason.trim(),
                          ),
                        );
                      },
                style: FilledButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusDefault,
                    ),
                  ),
                ),
                child: Text(
                  'Kirim Pengajuan',
                  style: AppTypography.labelLg.copyWith(
                    color: AppColors.onPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.gutterSm),
        Text(
          'Pengajuan lembur akan menunggu persetujuan Owner atau Admin.',
          style: AppTypography.labelSm.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    ),
  );
}

String _formatDuration(int minutes) {
  final hours = minutes ~/ 60;
  final mins = minutes % 60;
  if (hours == 0) return '$mins menit';
  if (mins == 0) return '$hours jam';
  return '$hours jam $mins menit';
}

String _formatTimeOfDay(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}
