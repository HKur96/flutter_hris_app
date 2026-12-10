import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/utils/indonesia_time_helper.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/user.dart';
import 'package:flutter_hris_app/modules/presence/domain/entity/presence_history.dart';
import 'package:flutter_hris_app/modules/presence/domain/repository/presence_repository.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_enums.dart';

class PresenceProvider extends BaseProvider<PresenceRepository> {
  PresenceProvider({required super.repository});

  bool _isLoadingTodayAttendance = false;
  bool _isLoadingTodayShiftAssignment = false;
  bool _isLoadingShiftAssignment = false;
  bool _isLoadingPresHistory = false;

  bool _isLoadingMoreShiftAssignment = false;
  bool _isLoadingMorePresHistory = false;

  bool _hasLoadedTodayAttendance = false;
  bool _hasLoadedTodayShiftAssignment = false;
  bool _hasLoadedShiftAssignment = false;
  bool _hasLoadedPresHistory = false;

  int _shiftAssignmentCurrentPage = 1;
  int _presHistoryCurrentPage = 1;

  int _shiftAssignmentTotalPage = 1;
  int _presHistoryTotalPage = 1;

  int _shiftAssignmentLimit = 10;
  int _presHistoryLimit = 10;

  int _shiftAssignmentTotal = 0;
  int _presHistoryTotal = 0;

  DateTime? _shiftAssignmentStartDate;
  DateTime? _shiftAssignmentEndDate;
  PresenceHistoryStatus? _presHistoryStatusFilter;
  DateTime? _presHistoryStartDate;
  DateTime? _presHistoryEndDate;

  String? _todayAttendanceError;
  String? _todayShiftAssignmentError;
  String? _shiftAssignmentError;
  String? _presHistoryError;
  String? _actionError;

  PresenceHistory? _todayAttendance;
  ShiftAssignment? _todayShiftAssignment;

  List<ShiftAssignment> _shiftAssignments = [];
  List<PresenceHistory> _presHistories = [];

  // GETTER
  bool get isLoadingTodayAttendance => _isLoadingTodayAttendance;
  bool get isLoadingTodayShiftAssignment => _isLoadingTodayShiftAssignment;
  bool get isLoadingShiftAssignment => _isLoadingShiftAssignment;
  bool get isLoadingPresHistory => _isLoadingPresHistory;

  bool get isLoadingMoreShiftAssignment => _isLoadingMoreShiftAssignment;
  bool get isLoadingMorePresHistory => _isLoadingMorePresHistory;

  bool get hasLoadedTodayAttendance => _hasLoadedTodayAttendance;
  bool get hasLoadedTodayShiftAssignment => _hasLoadedTodayShiftAssignment;
  bool get hasLoadedShiftAssignment => _hasLoadedShiftAssignment;
  bool get hasLoadedPresHistory => _hasLoadedPresHistory;

  bool get hasShiftAssignmentNextPage =>
      _shiftAssignmentCurrentPage < totalShiftAssignmentPage;
  bool get hasPresHistoryNextPage =>
      _presHistoryCurrentPage < totalPresHistoryPage;

  bool get hasShiftAssignmentPreviousPage => _shiftAssignmentCurrentPage > 1;
  bool get hasPresHistoryPreviousPage => _presHistoryCurrentPage > 1;

  bool get hasMoreShiftAssignments =>
      _shiftAssignments.length < _shiftAssignmentTotal &&
      _shiftAssignmentCurrentPage < totalShiftAssignmentPage;
  bool get hasMorePresHistories =>
      _presHistories.length < _presHistoryTotal &&
      _presHistoryCurrentPage < totalPresHistoryPage;

  int get totalShiftAssignmentPage => _shiftAssignmentTotalPage;
  int get totalPresHistoryPage => _presHistoryTotalPage;

  int get shiftAssignmentCurrentPage => _shiftAssignmentCurrentPage;
  int get presHistoryCurrentPage => _presHistoryCurrentPage;

  int get shiftAssignmentLimit => _shiftAssignmentLimit;
  int get presHistoryLimit => _presHistoryLimit;

  int get shiftAssignmentTotal => _shiftAssignmentTotal;
  int get presHistoryTotal => _presHistoryTotal;

  DateTime? get shiftAssignmentStartDate => _shiftAssignmentStartDate;
  DateTime? get shiftAssignmentEndDate => _shiftAssignmentEndDate;
  DateTime? get presHistoryStartDate => _presHistoryStartDate;
  DateTime? get presHistoryEndDate => _presHistoryEndDate;
  PresenceHistoryStatus? get presHistoryStatusFilter =>
      _presHistoryStatusFilter;

  String? get todayAttendanceError => _todayAttendanceError;
  String? get todayShiftAssignmentError => _todayShiftAssignmentError;
  String? get shiftAssignmentError => _shiftAssignmentError;
  String? get presHistoryError => _presHistoryError;
  String? get actionError => _actionError;

  PresenceHistory? get todayAttendance => _todayAttendance;
  ShiftAssignment? get todayShiftAssignment => _todayShiftAssignment;

  List<ShiftAssignment> get shiftAssignments => _shiftAssignments;
  List<PresenceHistory> get presHistories => _presHistories;

  // /// Catatan presensi untuk hari ini pada [zone] berdasarkan `DateTime.now()`.
  // PresenceHistory? todayPresenceRecord(IndonesiaTimeZone zone) {
  //   final today = IndonesiaTimeZoneHelper.todayInZone(zone);
  //   for (final item in _presHistories) {
  //     if (IndonesiaTimeZoneHelper.dateInZone(item.date, zone) == today) {
  //       return item;
  //     }
  //   }
  //   return null;
  // }

  // /// Jadwal shift hari ini pada [zone] berdasarkan `DateTime.now()`.
  // ShiftAssignment? todayShiftAssignment(IndonesiaTimeZone zone) {
  //   final today = IndonesiaTimeZoneHelper.todayInZone(zone);
  //   for (final item in _shiftAssignments) {
  //     final itemDate = DateTime(item.date.year, item.date.month, item.date.day);
  //     if (itemDate == today) return item;
  //   }
  //   return null;
  // }

  static PresenceHistoryStatus? mapAttendanceStatus(AttendanceStatus? status) {
    if (status == null) return null;
    switch (status) {
      case AttendanceStatus.present:
        return PresenceHistoryStatus.present;
      case AttendanceStatus.late:
        return PresenceHistoryStatus.late;
      case AttendanceStatus.leave:
        return PresenceHistoryStatus.leave;
      case AttendanceStatus.absent:
        return PresenceHistoryStatus.absent;
    }
  }

  // FUNCTION
  Future<T> _runWithLoadingDialog<T>(
    String text,
    Future<T> Function() action,
  ) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      BuildContext? navContext;
      try {
        navContext = gNavigatorKey.currentContext;
      } catch (_) {
        navContext = null;
      }
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: text,
        );
      }
      return await action();
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<void> getTodayAttendance(DateTime workDate) async {
    _isLoadingTodayAttendance = true;
    _todayAttendanceError = null;
    notifyListeners();

    final result = await repository.getTodayAttendance(workDate);

    result.fold(
      (l) {
        _todayAttendanceError = l.message;
        debugPrint('PresenceProvider getTodayAttendance error: ${l.message}');
      },
      (r) {
        _todayAttendance = r;
        _isLoadingTodayAttendance = false;
        _hasLoadedTodayAttendance = true;
        notifyListeners();
      },
    );

    _isLoadingTodayAttendance = false;
    notifyListeners();
  }

  Future<void> getTodayShiftAssignment(DateTime workDate) async {
    _isLoadingTodayShiftAssignment = true;
    _todayShiftAssignmentError = null;
    notifyListeners();

    final result = await repository.getTodayShiftAssignment(workDate);

    result.fold(
      (l) {
        _todayShiftAssignmentError = l.message;
        debugPrint('PresenceProvider getTodayShiftAssignment error: ${l.message}');
      },
      (r) {
        _todayShiftAssignment = r;
        _isLoadingTodayShiftAssignment = false;
        _hasLoadedTodayShiftAssignment = true;
        notifyListeners();
      },
    );

    _isLoadingTodayShiftAssignment = false;
    notifyListeners();
  }

  Future<void> getShiftAssignments({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingShiftAssignment ||
          _isLoadingMoreShiftAssignment ||
          !hasMoreShiftAssignments) {
        return;
      }

      _isLoadingMoreShiftAssignment = true;
    } else {
      _shiftAssignmentStartDate = startDate;
      _shiftAssignmentEndDate = endDate;
      if (limit != null && limit > 0) _shiftAssignmentLimit = limit;
      _isLoadingShiftAssignment = true;
    }

    _shiftAssignmentError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;

    final result = await repository.getShiftAssignment(
      employeeId: currentUser?.id ?? '',
      startDate: startDate,
      endDate: endDate,
      limit: _shiftAssignmentLimit,
      offset: targetPage,
    );

    result.fold(
      (l) {
        _shiftAssignmentError = l.message;
        debugPrint('PresenceProvider getShiftAssignments error: ${l.message}');
      },
      (r) {
        _hasLoadedShiftAssignment = true;
        _shiftAssignmentTotal = r.total;
        _shiftAssignmentCurrentPage = r.currentPage;
        _shiftAssignmentTotalPage = r.totalPage < 1 ? 1 : r.totalPage;
        if (append) {
          final existingIds = _shiftAssignments.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _shiftAssignments = [..._shiftAssignments, ...newItems];
        } else {
          _shiftAssignments = List<ShiftAssignment>.from(r.data);
        }
      },
    );

    _isLoadingShiftAssignment = false;
    _isLoadingMoreShiftAssignment = false;
    notifyListeners();
  }

  Future<void> goToPageShiftAssignment({
    required User? user,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
  }) {
    final target = page.clamp(1, totalShiftAssignmentPage);
    return getShiftAssignments(
      currentUser: user,
      startDate: startDate,
      endDate: endDate,
      page: target,
      append: false,
    );
  }

  Future<void> nextShiftAssignmentPage({
    required User? user,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
  }) {
    if (!hasShiftAssignmentNextPage) return Future.value();
    return goToPageShiftAssignment(
      user: user,
      startDate: startDate,
      endDate: endDate,
      page: page + 1,
    );
  }

  Future<void> previousShiftAssignmentPage({
    required User? user,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
  }) {
    if (!hasShiftAssignmentPreviousPage) return Future.value();
    return goToPageShiftAssignment(
      user: user,
      startDate: startDate,
      endDate: endDate,
      page: page - 1,
    );
  }

  Future<void> loadMoreShiftAssignments({
    required User? user,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    if (!hasMoreShiftAssignments) return Future.value();
    return getShiftAssignments(
      currentUser: user,
      startDate: startDate,
      endDate: endDate,
      page: _shiftAssignmentCurrentPage + 1,
      append: true,
    );
  }

  Future<void> getPresenceHistories({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    required String? shiftId,
    PresenceHistoryStatus? status,
    bool updateStatusFilter = false,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingPresHistory ||
          _isLoadingMorePresHistory ||
          !hasMorePresHistories) {
        return;
      }

      _isLoadingMorePresHistory = true;
    } else {
      _presHistoryStartDate = startDate;
      _presHistoryEndDate = endDate;
      if (updateStatusFilter) {
        _presHistoryStatusFilter = status;
      } else if (status != null) {
        _presHistoryStatusFilter = status;
      }
      if (limit != null && limit > 0) _presHistoryLimit = limit;
      _isLoadingPresHistory = true;
    }

    _presHistoryError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;

    final result = await repository.getPresenceHistory(
      employeeId: currentUser?.employeeId.isNotEmpty == true
          ? currentUser!.employeeId
          : (currentUser?.id ?? ''),
      startDate: startDate,
      endDate: endDate,
      limit: _presHistoryLimit,
      offset: targetPage,
      status: _presHistoryStatusFilter,
      shiftId: shiftId,
    );

    result.fold(
      (l) {
        _presHistoryError = l.message;
        debugPrint('PresenceProvider getPresenceHistories error: ${l.message}');
      },
      (r) {
        _hasLoadedPresHistory = true;
        _presHistoryTotal = r.total;
        _presHistoryCurrentPage = r.currentPage;
        _presHistoryTotalPage = r.totalPage < 1 ? 1 : r.totalPage;
        if (append) {
          final existingIds = _presHistories.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _presHistories = [..._presHistories, ...newItems];
        } else {
          _presHistories = List<PresenceHistory>.from(r.data);
        }
      },
    );

    _isLoadingPresHistory = false;
    _isLoadingMorePresHistory = false;
    notifyListeners();
  }

  Future<void> goToPagePresenceHistories({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
    required String? shiftId,
  }) async {
    await getPresenceHistories(
      currentUser: currentUser,
      startDate: startDate,
      endDate: endDate,
      shiftId: shiftId,
      page: page,
      append: false,
    );
  }

  Future<void> nextPresenceHistoriesPage({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
    required String? shiftId,
  }) async {
    if (!hasPresHistoryNextPage) return Future.value();
    await goToPagePresenceHistories(
      currentUser: currentUser,
      startDate: startDate,
      endDate: endDate,
      shiftId: shiftId,
      page: page + 1,
    );
  }

  Future<void> previousPresenceHistoriesPage({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    required int page,
    required String? shiftId,
  }) async {
    if (!hasPresHistoryPreviousPage) return Future.value();
    await goToPagePresenceHistories(
      currentUser: currentUser,
      startDate: startDate,
      endDate: endDate,
      shiftId: shiftId,
      page: page - 1,
    );
  }

  Future<void> loadMorePresenceHistories({
    required User? currentUser,
    required DateTime startDate,
    required DateTime endDate,
    required String? shiftId,
  }) async {
    if (!hasMorePresHistories) return Future.value();
    await getPresenceHistories(
      currentUser: currentUser,
      startDate: startDate,
      endDate: endDate,
      shiftId: shiftId,
      page: _presHistoryCurrentPage + 1,
      append: true,
    );
  }

  void _upsertPresHistory(PresenceHistory record) {
    final idx = _presHistories.indexWhere(
      (e) =>
          (record.id.isNotEmpty && e.id == record.id) ||
          (e.isPendingCheckOut &&
              IndonesiaTimeZoneHelper.dateInZone(
                    e.date,
                    IndonesiaTimeZoneHelper.detectDeviceTimeZone(),
                  ) ==
                  IndonesiaTimeZoneHelper.dateInZone(
                    record.date,
                    IndonesiaTimeZoneHelper.detectDeviceTimeZone(),
                  )),
    );
    if (idx >= 0) {
      final updated = List<PresenceHistory>.from(_presHistories);
      updated[idx] = record;
      _presHistories = updated;
    } else {
      _presHistories = [record, ..._presHistories];
      _presHistoryTotal += 1;
    }
  }

  Future<bool> checkIn({
    required DateTime date,
    required String? notes,
    required bool isMockLocation,
    required double lat,
    required double long,
  }) async {
    _actionError = null;
    try {
      return await _runWithLoadingDialog(
        'Sedang memproses check in Anda...',
        () async {
          final res = await repository.checkIn(
            notes: notes,
            isMockLocation: isMockLocation,
            lat: lat,
            long: long,
          );

          return res.fold<bool>(
            (l) {
              _actionError = l.message;
              debugPrint('PresenceProvider checkIn error: ${l.message}');
              return false;
            },
            (r) {
              debugPrint('PresenceProvider checkIn success: ${r.id}');
              _upsertPresHistory(r);
              return true;
            },
          );
        },
      );
    } catch (e) {
      _actionError = e.toString();
      debugPrint('PresenceProvider checkIn error: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> checkOut({
    required DateTime date,
    required String? notes,
    required bool isMockLocation,
    required double lat,
    required double long,
  }) async {
    _actionError = null;
    try {
      return await _runWithLoadingDialog(
        'Sedang memproses check out Anda...',
        () async {
          final res = await repository.checkout(
            notes: notes,
            isMockLocation: isMockLocation,
            lat: lat,
            long: long,
          );

          return res.fold<bool>(
            (l) {
              _actionError = l.message;
              debugPrint('PresenceProvider checkOut error: ${l.message}');
              return false;
            },
            (r) {
              debugPrint('PresenceProvider checkOut success: ${r.id}');
              _upsertPresHistory(r);
              return true;
            },
          );
        },
      );
    } catch (e) {
      _actionError = e.toString();
      debugPrint('PresenceProvider checkOut error: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }
}
