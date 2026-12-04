import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/modules/shift/domain/entity/shift.dart';
import 'package:flutter_hris_app/modules/shift/domain/repository/shift_repository.dart';

class ShiftProvider extends BaseProvider<ShiftRepository> {
  ShiftProvider({required super.repository});

  bool _isLoadingShifts = false;
  bool _isLoadingMoreShifts = false;
  bool _hasLoadedShifts = false;

  int _shiftCurrentPage = 1;
  int _shiftLimit = 10;
  int _shiftsTotal = 0;

  String _shiftKeyword = '';
  String _shiftStatus = '';
  String? _shiftsError;

  List<Shift> _shifts = [];

  // Getter
  bool get isLoadingShifts => _isLoadingShifts;
  bool get isLoadingMoreShifts => _isLoadingMoreShifts;
  bool get hasLoadedShifts => _hasLoadedShifts;
  bool get hasNextPage => _shiftCurrentPage < totalPages;
  bool get hasPreviousPage => _shiftCurrentPage > 1;
  bool get hasMoreShifts =>
      _shifts.length < _shiftsTotal && _shiftCurrentPage < totalPages;

  String get shiftKeyword => _shiftKeyword;
  String get shiftStatus => _shiftStatus;
  String? get shiftsError => _shiftsError;

  int get shiftCurrentPage => _shiftCurrentPage;
  int get shiftLimit => _shiftLimit;
  int get shiftTotal => _shiftsTotal;

  List<Shift> get shifts => _shifts;

  int _calcTotalPages(int total, int limit) =>
      total == 0 ? 1 : ((total - 1) ~/ limit) + 1;

  int get totalPages => _calcTotalPages(_shiftsTotal, _shiftLimit);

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
    final target = page.clamp(1, totalPages);
    return getShifts(page: target, append: false);
  }

  Future<void> nextPage() {
    if (!hasNextPage) return Future.value();
    return goToPage(_shiftCurrentPage + 1);
  }

  Future<void> previousPage() {
    if (!hasPreviousPage) return Future.value();
    return goToPage(_shiftCurrentPage - 1);
  }

  Future<void> loadMoreShifts() {
    if (!hasMoreShifts) return Future.value();
    return getShifts(page: _shiftCurrentPage + 1, append: true);
  }

  Future<bool> addShift(Shift request) async {
    var completer = Completer();
    _shiftsError = null;
    try {
      gNavigatorKey.currentContext!.showLoadingDialog(
        dismissCompleter: completer,
        text: 'Sedang membuat shift...',
      );

      final result = await repository.createShift(request);
      final isSuccess = result.fold<bool>(
        (l) {
          _shiftsError = l.errorMessage;
          debugPrint('ShiftProvider.addShift error: ${l.errorMessage}');
          return false;
        },
        (r) {
          _shifts = [..._shifts, r];
          _shiftsTotal++;
          _hasLoadedShifts = true;
          return true;
        },
      );
      return isSuccess;
    } catch (e) {
      _shiftsError = e.toString();
      debugPrint('ShiftProvider.addShift exception: $e');
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
      notifyListeners();
    }
  }

  Future<bool> editShift(Shift request) async {
    var completer = Completer();
    _shiftsError = null;
    try {
      gNavigatorKey.currentContext!.showLoadingDialog(
        dismissCompleter: completer,
        text: 'Sedang mengubah shift...',
      );

      final result = await repository.updateShiftById(request);
      final isSuccess = result.fold<bool>(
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
          return true;
        },
      );
      return isSuccess;
    } catch (e) {
      _shiftsError = e.toString();
      debugPrint('ShiftProvider.editShift exception: $e');
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
      notifyListeners();
    }
  }
}
