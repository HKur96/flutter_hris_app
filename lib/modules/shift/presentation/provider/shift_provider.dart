import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift_assignment.dart';
import 'package:flutter_hris_app/modules/shift/domain/repository/shift_repository.dart';

class ShiftProvider extends BaseProvider<ShiftRepository> {
  ShiftProvider({required super.repository});

  bool _isLoadingShifts = false;
  bool _isLoadingShiftOptions = false;
  bool _isLoadingShiftAssignments = false;
  bool _isLoadingMoreShifts = false;
  bool _isLoadingMoreShiftAssignments = false;
  bool _hasLoadedShifts = false;
  bool _hasLoadedShiftOptions = false;
  bool _hasLoadedShiftAssignments = false;

  int _shiftCurrentPage = 1;
  int _shiftAssignmentCurrentPage = 1;
  int _shiftLimit = 10;
  int _shiftAssignmentLimit = 10;
  int _shiftsTotal = 0;
  int _shiftAssignmentTotal = 0;

  String _shiftKeyword = '';
  String _shiftStatus = '';
  String _shiftAssignmentEmployeeId = '';
  String _shiftAssignmentShiftId = '';
  DateTime? _shiftAssignmentStartDate;
  DateTime? _shiftAssignmentEndDate;
  String? _shiftsError;
  String? _shiftOptionsError;
  String? _shiftAssignmentError;

  List<Shift> _shifts = [];
  List<Shift> _activeShiftOptions = [];
  List<ShiftAssignment> _shiftAssignment = [];

  // Getter
  bool get isLoadingShifts => _isLoadingShifts;
  bool get isLoadingShiftOptions => _isLoadingShiftOptions;
  bool get isLoadingShiftAssignments => _isLoadingShiftAssignments;
  bool get isLoadingMoreShifts => _isLoadingMoreShifts;
  bool get isLoadingMoreShiftAssignments => _isLoadingMoreShiftAssignments;
  bool get hasLoadedShifts => _hasLoadedShifts;
  bool get hasLoadedShiftOptions => _hasLoadedShiftOptions;
  bool get hasLoadedShiftAssignments => _hasLoadedShiftAssignments;
  bool get hasShiftNextPage => _shiftCurrentPage < totalShiftPages;
  bool get hasShiftAssignmentNextPage =>
      _shiftAssignmentCurrentPage < totalShiftAssignmentPages;
  bool get hasShiftPreviousPage => _shiftCurrentPage > 1;
  bool get hasShiftAssignmentPreviousPage => _shiftAssignmentCurrentPage > 1;
  bool get hasMoreShifts =>
      _shifts.length < _shiftsTotal && _shiftCurrentPage < totalShiftPages;
  bool get hasMoreShiftAssignments =>
      _shiftAssignment.length < _shiftAssignmentTotal &&
      _shiftAssignmentCurrentPage < totalShiftAssignmentPages;

  String get shiftKeyword => _shiftKeyword;
  String get shiftStatus => _shiftStatus;
  String? get shiftsError => _shiftsError;
  String? get shiftOptionsError => _shiftOptionsError;
  String? get shiftAssignmentEmployeeId => _shiftAssignmentEmployeeId;
  String? get shiftAssignmentShiftId => _shiftAssignmentShiftId;
  DateTime? get shiftAssignmentStartDate => _shiftAssignmentStartDate;
  DateTime? get shiftAssignmentEndDate => _shiftAssignmentEndDate;
  String? get shiftAssignmentError => _shiftAssignmentError;

  int get shiftCurrentPage => _shiftCurrentPage;
  int get shiftAssignmentCurrentPage => _shiftAssignmentCurrentPage;
  int get shiftLimit => _shiftLimit;
  int get shiftAssignmentLimit => _shiftAssignmentLimit;
  int get shiftTotal => _shiftsTotal;
  int get shiftAssignmentTotal => _shiftAssignmentTotal;

  List<Shift> get shifts => _shifts;
  List<Shift> get activeShiftOptions => _hasLoadedShiftOptions
      ? _activeShiftOptions
      : _shifts.where((s) => s.isActive).toList();
  List<ShiftAssignment> get shiftAssignments => _shiftAssignment;

  int _calcTotalPages(int total, int limit) =>
      total == 0 ? 1 : ((total - 1) ~/ limit) + 1;

  int get totalShiftPages => _calcTotalPages(_shiftsTotal, _shiftLimit);
  int get totalShiftAssignmentPages =>
      _calcTotalPages(_shiftAssignmentTotal, _shiftAssignmentLimit);

  List<DateTime> get weekDates =>
      List.generate(7, (index) => DateTime(2026, 12, 1 + index));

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

  void _syncActiveShiftOption(Shift shift) {
    if (!_hasLoadedShiftOptions) return;
    final next = _activeShiftOptions.where((s) => s.id != shift.id).toList();
    if (shift.isActive) {
      next.add(shift);
    }
    _activeShiftOptions = next;
  }

  Future<void> getShiftOptions({bool forceRefresh = false}) async {
    if (!forceRefresh && (_isLoadingShiftOptions || _hasLoadedShiftOptions)) {
      return;
    }

    _isLoadingShiftOptions = true;
    _shiftOptionsError = null;
    notifyListeners();

    final result = await repository.getShifts(
      keyword: '',
      status: 'active',
      limit: 100,
      offset: 0,
    );

    result.fold(
      (l) {
        _shiftOptionsError = l.errorMessage;
        debugPrint('ShiftProvider.getShiftOptions error: ${l.errorMessage}');
      },
      (r) {
        _hasLoadedShiftOptions = true;
        _activeShiftOptions = List<Shift>.from(r.data);
      },
    );

    _isLoadingShiftOptions = false;
    notifyListeners();
  }

  Future<void> getShifts({
    String? keyword,
    String? status,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingShifts || _isLoadingMoreShifts || !hasMoreShifts) {
        return;
      }
      _isLoadingMoreShifts = true;
    } else {
      if (keyword != null) _shiftKeyword = keyword;
      if (status != null) _shiftStatus = status;
      if (limit != null && limit > 0) _shiftLimit = limit;
      _isLoadingShifts = true;
    }

    _shiftsError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;
    final offset = (targetPage - 1) * _shiftLimit;

    final result = await repository.getShifts(
      keyword: _shiftKeyword,
      status: _shiftStatus,
      limit: _shiftLimit,
      offset: offset,
    );

    result.fold(
      (l) {
        _shiftsError = l.errorMessage;
        debugPrint('ShiftProvider.getShifts error: ${l.errorMessage}');
      },
      (r) {
        _hasLoadedShifts = true;
        _shiftsTotal = r.total;
        _shiftCurrentPage = targetPage;
        if (append) {
          final existingIds = _shifts.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _shifts = [..._shifts, ...newItems];
        } else {
          _shifts = List<Shift>.from(r.data);
        }
      },
    );

    _isLoadingShifts = false;
    _isLoadingMoreShifts = false;
    notifyListeners();
  }

  Future<void> goToPage(int page) {
    final target = page.clamp(1, totalShiftPages);
    return getShifts(page: target, append: false);
  }

  Future<void> nextPage() {
    if (!hasShiftNextPage) return Future.value();
    return goToPage(_shiftCurrentPage + 1);
  }

  Future<void> previousPage() {
    if (!hasShiftPreviousPage) return Future.value();
    return goToPage(_shiftCurrentPage - 1);
  }

  Future<void> loadMoreShifts() {
    if (!hasMoreShifts) return Future.value();
    return getShifts(page: _shiftCurrentPage + 1, append: true);
  }

  Future<bool> addShift(Shift request) async {
    _shiftsError = null;
    try {
      return await _runWithLoadingDialog('Sedang membuat shift...', () async {
        final result = await repository.createShift(request);
        return result.fold<bool>(
          (l) {
            _shiftsError = l.errorMessage;
            debugPrint('ShiftProvider.addShift error: ${l.errorMessage}');
            return false;
          },
          (r) {
            _shifts = [..._shifts, r];
            _shiftsTotal++;
            _hasLoadedShifts = true;
            _syncActiveShiftOption(r);
            return true;
          },
        );
      });
    } catch (e) {
      _shiftsError = e.toString();
      debugPrint('ShiftProvider.addShift exception: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> editShift(Shift request) async {
    _shiftsError = null;
    try {
      return await _runWithLoadingDialog('Sedang mengubah shift...', () async {
        final result = await repository.updateShiftById(request);
        return result.fold<bool>(
          (l) {
            _shiftsError = l.errorMessage;
            debugPrint('ShiftProvider.editShift error: ${l.errorMessage}');
            return false;
          },
          (r) {
            final index = _shifts.indexWhere(
              (e) => e.id == r.id || e.id == request.id,
            );
            if (index != -1) {
              final updated = List<Shift>.from(_shifts);
              updated[index] = r;
              _shifts = updated;
            }
            _syncActiveShiftOption(r);
            return true;
          },
        );
      });
    } catch (e) {
      _shiftsError = e.toString();
      debugPrint('ShiftProvider.editShift exception: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<void> getShiftAssignments({
    String? employeeId,
    String? shiftId,
    DateTime? startDate,
    DateTime? endDate,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingShiftAssignments ||
          _isLoadingMoreShiftAssignments ||
          !hasMoreShiftAssignments) {
        return;
      }

      _isLoadingMoreShiftAssignments = true;
    } else {
      if (employeeId != null) _shiftAssignmentEmployeeId = employeeId;
      if (shiftId != null) _shiftAssignmentShiftId = shiftId;
      if (startDate != null) _shiftAssignmentStartDate = startDate;
      if (endDate != null) _shiftAssignmentEndDate = endDate;
      if (limit != null && limit > 0) _shiftAssignmentLimit = limit;
      _isLoadingShiftAssignments = true;
    }

    _shiftAssignmentError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;
    final offset = (targetPage - 1) * _shiftAssignmentLimit;

    final result = await repository.getShiftAssignments(
      employeeId: _shiftAssignmentEmployeeId.isEmpty
          ? null
          : _shiftAssignmentEmployeeId,
      shiftId: _shiftAssignmentShiftId.isEmpty ? null : _shiftAssignmentShiftId,
      startDate: _shiftAssignmentStartDate,
      endDate: _shiftAssignmentEndDate,
      limit: _shiftAssignmentLimit,
      offset: offset,
    );

    result.fold(
      (l) {
        _shiftAssignmentError = l.errorMessage;
        debugPrint(
          'ShiftProvider.getShiftAssignments error: ${l.errorMessage}',
        );
      },
      (r) {
        _hasLoadedShiftAssignments = true;
        _shiftAssignmentTotal = r.total;
        _shiftAssignmentCurrentPage = targetPage;
        if (append) {
          final existingIds = _shiftAssignment.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _shiftAssignment = [..._shiftAssignment, ...newItems];
        } else {
          _shiftAssignment = List<ShiftAssignment>.from(r.data);
        }
      },
    );

    _isLoadingShiftAssignments = false;
    _isLoadingMoreShiftAssignments = false;
    notifyListeners();
  }

  ShiftAssignment? findAssignmentForEmployeeOnDate({
    required String employeeId,
    required DateTime date,
  }) {
    for (final item in _shiftAssignment) {
      if (item.employeeId == employeeId &&
          item.date.year == date.year &&
          item.date.month == date.month &&
          item.date.day == date.day) {
        return item;
      }
    }
    return null;
  }

  Future<void> goToPageShiftAssignment(int page) {
    final target = page.clamp(1, totalShiftAssignmentPages);
    return getShiftAssignments(page: target, append: false);
  }

  Future<void> nextShiftAssignmentPage() {
    if (!hasShiftAssignmentNextPage) return Future.value();
    return goToPageShiftAssignment(_shiftAssignmentCurrentPage + 1);
  }

  Future<void> previousShiftAssignmentPage() {
    if (!hasShiftAssignmentPreviousPage) return Future.value();
    return goToPageShiftAssignment(_shiftAssignmentCurrentPage - 1);
  }

  Future<void> loadMoreShiftAssignments() {
    if (!hasMoreShiftAssignments) return Future.value();
    return getShiftAssignments(
      page: _shiftAssignmentCurrentPage + 1,
      append: true,
    );
  }

  Future<bool> bulkShifts(List<ShiftAssignment> dtos) async {
    _shiftAssignmentError = null;
    try {
      return await _runWithLoadingDialog('Sedang menautkan shift...', () async {
        final result = await repository.bulkShiftAssignment(dtos);
        final isSuccess = result.fold<bool>(
          (l) {
            _shiftAssignmentError = l.errorMessage;
            debugPrint('ShiftProvider.bulkShifts error: ${l.errorMessage}');
            return false;
          },
          (r) {
            if (!r) {
              _shiftAssignmentError = 'Gagal menyimpan penugasan shift';
              return false;
            }
            return true;
          },
        );

        if (!isSuccess) return false;

        final refreshed = await repository.getShiftAssignments(
          employeeId: _shiftAssignmentEmployeeId.isEmpty
              ? null
              : _shiftAssignmentEmployeeId,
          shiftId: _shiftAssignmentShiftId.isEmpty
              ? null
              : _shiftAssignmentShiftId,
          startDate: _shiftAssignmentStartDate,
          endDate: _shiftAssignmentEndDate,
          limit: _shiftAssignmentLimit,
          offset: 0,
        );

        refreshed.fold(
          (_) {
            _shiftAssignment = [..._shiftAssignment, ...dtos];
            _shiftAssignmentTotal += dtos.length;
          },
          (pageData) {
            _shiftAssignment = List<ShiftAssignment>.from(pageData.data);
            _shiftAssignmentTotal = pageData.total;
            _shiftAssignmentCurrentPage = 1;
          },
        );
        _hasLoadedShiftAssignments = true;
        return true;
      });
    } catch (e) {
      _shiftAssignmentError = e.toString();
      debugPrint('ShiftProvider.bulkShifts exception: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> deleteShiftById(ShiftAssignment sh) async {
    _shiftAssignmentError = null;
    try {
      return await _runWithLoadingDialog(
        'Sedang menghapus penugasan shift...',
        () async {
          final result = await repository.deleteShiftAssignmentById(sh);
          return result.fold<bool>(
            (l) {
              _shiftAssignmentError = l.errorMessage;
              debugPrint(
                'ShiftProvider.deleteShiftById error: ${l.errorMessage}',
              );
              return false;
            },
            (r) {
              if (!r) {
                _shiftAssignmentError = 'Gagal menghapus penugasan shift';
                return false;
              }
              _shiftAssignment = _shiftAssignment
                  .where((e) => e.id != sh.id)
                  .toList();
              if (_shiftAssignmentTotal > 0) {
                _shiftAssignmentTotal--;
              }
              return true;
            },
          );
        },
      );
    } catch (e) {
      _shiftAssignmentError = e.toString();
      debugPrint('ShiftProvider.deleteShiftById exception: $e');
      return false;
    } finally {
      notifyListeners();
    }
  }
}
