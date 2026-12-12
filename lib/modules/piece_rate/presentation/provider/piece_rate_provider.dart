import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_enums.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_entry.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/entity/piece_rate_item.dart';
import 'package:flutter_hris_app/modules/piece_rate/domain/repository/piece_rate_repository.dart';

class PieceRateProvider extends BaseProvider<PieceRateRepository> {
  PieceRateProvider({required super.repository});

  // ============================================================
  // ENTRIES STATE
  // ============================================================

  bool _isLoadingEntries = false;
  bool _isLoadingMoreEntries = false;
  bool _hasLoadedEntries = false;

  int _entryCurrentPage = 1;
  int _entryTotalPages = 0;
  int _entryTotal = 0;
  int _entryLimit = 10;

  String _entrySearch = '';
  String? _entryEmployeeId;
  String? _entryItemId;
  DateTime? _entryStartDate;
  DateTime? _entryEndDate;

  String? _entriesError;

  List<PieceRateEntry> _entries = [];

  double _entriesTotalQuantity = 0;
  double _entriesTotalAmount = 0;

  // ============================================================
  // ITEMS STATE
  // ============================================================

  bool _isLoadingItems = false;
  bool _isLoadingMoreItems = false;
  bool _hasLoadedItems = false;

  int _itemCurrentPage = 1;
  int _itemTotalPages = 0;
  int _itemTotal = 0;
  int _itemLimit = 10;

  String _itemSearch = '';

  PieceRateItemStatusFilter _itemStatusFilter = PieceRateItemStatusFilter.all;

  String? _itemsError;

  List<PieceRateItem> _items = [];

  // ============================================================
  // ITEM OPTIONS & KPI STATE
  // ============================================================

  bool _isLoadingItemOptions = false;
  bool _hasLoadedItemOptions = false;

  List<PieceRateItem> _activeItemOptions = [];

  int _activeItemTotal = 0;

  double _kpiTotalQuantity = 0;
  double _kpiTotalAmount = 0;

  // ============================================================
  // GETTERS: ENTRIES
  // ============================================================

  bool get isLoadingEntries => _isLoadingEntries;
  bool get isLoadingMoreEntries => _isLoadingMoreEntries;
  bool get hasLoadedEntries => _hasLoadedEntries;

  bool get hasEntryNextPage => _entryCurrentPage < _entryTotalPages;

  bool get hasEntryPreviousPage => _entryCurrentPage > 1;

  bool get hasMoreEntries =>
      _entries.length < _entryTotal && _entryCurrentPage < _entryTotalPages;

  int get entryCurrentPage => _entryCurrentPage;
  int get entryTotalPages => _entryTotalPages;
  int get entryTotal => _entryTotal;
  int get entryLimit => _entryLimit;

  String get entrySearch => _entrySearch;

  String? get entryEmployeeId => _entryEmployeeId;
  String? get entryItemId => _entryItemId;

  DateTime? get entryStartDate => _entryStartDate;
  DateTime? get entryEndDate => _entryEndDate;

  String? get entriesError => _entriesError;

  List<PieceRateEntry> get entries => _entries;

  double get entriesTotalQuantity => _entriesTotalQuantity;
  double get entriesTotalAmount => _entriesTotalAmount;

  // ============================================================
  // GETTERS: ITEMS
  // ============================================================

  bool get isLoadingItems => _isLoadingItems;
  bool get isLoadingMoreItems => _isLoadingMoreItems;
  bool get hasLoadedItems => _hasLoadedItems;

  bool get hasItemNextPage => _itemCurrentPage < _itemTotalPages;

  bool get hasItemPreviousPage => _itemCurrentPage > 1;

  bool get hasMoreItems =>
      _items.length < _itemTotal && _itemCurrentPage < _itemTotalPages;

  int get itemCurrentPage => _itemCurrentPage;
  int get itemTotalPages => _itemTotalPages;
  int get itemTotal => _itemTotal;
  int get itemLimit => _itemLimit;

  String get itemSearch => _itemSearch;

  PieceRateItemStatusFilter get itemStatusFilter => _itemStatusFilter;

  String? get itemsError => _itemsError;

  List<PieceRateItem> get items => _items;

  // ============================================================
  // GETTERS: OPTIONS & KPI
  // ============================================================

  bool get isLoadingItemOptions => _isLoadingItemOptions;
  bool get hasLoadedItemOptions => _hasLoadedItemOptions;

  List<PieceRateItem> get activeItemOptions => _hasLoadedItemOptions
      ? _activeItemOptions
      : _items.where((item) => item.isActive).toList();

  int get activeItemTotal => _activeItemTotal;

  double get kpiTotalQuantity => _kpiTotalQuantity;
  double get kpiTotalAmount => _kpiTotalAmount;

  // ============================================================
  // LOADING DIALOG
  // ============================================================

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
      if (!completer.isCompleted) {
        completer.complete();
      }

      await loadingFuture?.catchError((_) => null);
    }
  }

  // ============================================================
  // INTERNAL HELPERS
  // ============================================================

  int _normalizePage(int page) {
    return page < 1 ? 1 : page;
  }

  int _normalizePageTarget(int page, int totalPages) {
    final maxPage = totalPages > 0 ? totalPages : 1;
    return page.clamp(1, maxPage);
  }

  void _syncActiveItemOption(PieceRateItem item, {bool? wasActive}) {
    if (!_hasLoadedItemOptions) return;

    final next = _activeItemOptions.where((e) => e.id != item.id).toList();

    if (item.isActive) {
      next.add(item);
    }

    _activeItemOptions = next;

    if (wasActive == null) return;

    if (wasActive != item.isActive) {
      if (item.isActive) {
        _activeItemTotal++;
      } else {
        _activeItemTotal = (_activeItemTotal - 1).clamp(0, 1 << 30);
      }
    }
  }

  PieceRateItem? _findItemById(String id) {
    for (final item in _items) {
      if (item.id == id) return item;
    }

    return null;
  }

  // ============================================================
  // ENTRIES
  // ============================================================

  Future<void> getEntries({
    String? search,
    String? employeeId,
    String? itemId,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEmployee = false,
    bool clearItem = false,
    bool clearDates = false,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingEntries || _isLoadingMoreEntries || !hasMoreEntries) {
        return;
      }

      _isLoadingMoreEntries = true;
    } else {
      if (search != null) {
        _entrySearch = search;
      }

      if (clearEmployee) {
        _entryEmployeeId = null;
      } else if (employeeId != null) {
        _entryEmployeeId = employeeId;
      }

      if (clearItem) {
        _entryItemId = null;
      } else if (itemId != null) {
        _entryItemId = itemId;
      }

      if (clearDates) {
        _entryStartDate = null;
        _entryEndDate = null;
      } else {
        if (startDate != null) {
          _entryStartDate = startDate;
        }

        if (endDate != null) {
          _entryEndDate = endDate;
        }
      }

      if (limit != null && limit > 0) {
        _entryLimit = limit;
      }

      _isLoadingEntries = true;
    }

    _entriesError = null;
    notifyListeners();

    try {
      final targetPage = _normalizePage(page);

      final result = await repository.getEntries(
        employeeId: _entryEmployeeId,
        itemId: _entryItemId,
        startDate: _entryStartDate,
        endDate: _entryEndDate,
        search: _entrySearch,
        page: targetPage,
        limit: _entryLimit,
      );

      result.fold(
        (l) {
          _entriesError = l.errorMessage;

          debugPrint('PieceRateProvider.getEntries error: ${l.errorMessage}');
        },
        (r) {
          _hasLoadedEntries = true;

          _entryTotal = r.pagination.total;
          _entryCurrentPage = r.pagination.currentPage;
          _entryTotalPages = r.pagination.totalPage;

          _entriesTotalQuantity = r.totalQuantity;
          _entriesTotalAmount = r.totalAmount;

          if (append) {
            final existingIds = _entries.map((e) => e.id).toSet();

            final newItems = r.pagination.data
                .where((e) => !existingIds.contains(e.id))
                .toList();

            _entries = [..._entries, ...newItems];
          } else {
            _entries = List<PieceRateEntry>.from(r.pagination.data);
          }
        },
      );
    } catch (e) {
      _entriesError = e.toString();

      debugPrint('PieceRateProvider.getEntries exception: $e');
    } finally {
      _isLoadingEntries = false;
      _isLoadingMoreEntries = false;
      notifyListeners();
    }
  }

  Future<void> goToEntryPage(int page) {
    final target = _normalizePageTarget(page, _entryTotalPages);

    return getEntries(page: target, append: false);
  }

  Future<void> nextEntryPage(int page) {
    if (!hasEntryNextPage) {
      return Future.value();
    }

    return goToEntryPage(page);
  }

  Future<void> previousEntryPage(int page) {
    if (!hasEntryPreviousPage) {
      return Future.value();
    }

    return goToEntryPage(page);
  }

  Future<void> loadMoreEntries() {
    if (!hasMoreEntries) {
      return Future.value();
    }

    return getEntries(page: _entryCurrentPage + 1, append: true);
  }

  Future<void> refreshEntries() {
    return getEntries(page: _entryCurrentPage, append: false);
  }

  // ============================================================
  // ITEM OPTIONS
  // ============================================================

  Future<void> getItemOptions({bool forceRefresh = false}) async {
    if (!forceRefresh && (_isLoadingItemOptions || _hasLoadedItemOptions)) {
      return;
    }

    _isLoadingItemOptions = true;
    _itemsError = null;
    notifyListeners();

    try {
      final result = await repository.getItems(
        search: '',
        isActive: true,
        page: 1,
        limit: 100,
      );

      result.fold(
        (l) {
          _itemsError = l.errorMessage;

          debugPrint(
            'PieceRateProvider.getItemOptions error: ${l.errorMessage}',
          );
        },
        (r) {
          _hasLoadedItemOptions = true;

          _activeItemOptions = List<PieceRateItem>.from(r.data);

          _activeItemTotal = r.total;
        },
      );
    } catch (e) {
      _itemsError = e.toString();

      debugPrint('PieceRateProvider.getItemOptions exception: $e');
    } finally {
      _isLoadingItemOptions = false;
      notifyListeners();
    }
  }

  // ============================================================
  // ITEMS
  // ============================================================

  Future<void> getItems({
    String? search,
    PieceRateItemStatusFilter? status,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingItems || _isLoadingMoreItems || !hasMoreItems) {
        return;
      }

      _isLoadingMoreItems = true;
    } else {
      if (search != null) {
        _itemSearch = search;
      }

      if (status != null) {
        _itemStatusFilter = status;
      }

      if (limit != null && limit > 0) {
        _itemLimit = limit;
      }

      _isLoadingItems = true;
    }

    _itemsError = null;
    notifyListeners();

    try {
      final targetPage = _normalizePage(page);

      final result = await repository.getItems(
        search: _itemSearch,
        isActive: _itemStatusFilter.isActiveValue,
        page: targetPage,
        limit: _itemLimit,
      );

      result.fold(
        (l) {
          _itemsError = l.errorMessage;

          debugPrint('PieceRateProvider.getItems error: ${l.errorMessage}');
        },
        (r) {
          _hasLoadedItems = true;

          _itemTotal = r.total;
          _itemCurrentPage = r.currentPage;
          _itemTotalPages = r.totalPage;

          if (append) {
            final existingIds = _items.map((e) => e.id).toSet();

            final newItems = r.data
                .where((e) => !existingIds.contains(e.id))
                .toList();

            _items = [..._items, ...newItems];
          } else {
            _items = List<PieceRateItem>.from(r.data);
          }
        },
      );
    } catch (e) {
      _itemsError = e.toString();

      debugPrint('PieceRateProvider.getItems exception: $e');
    } finally {
      _isLoadingItems = false;
      _isLoadingMoreItems = false;
      notifyListeners();
    }
  }

  Future<void> goToItemPage(int page) {
    final target = _normalizePageTarget(page, _itemTotalPages);

    return getItems(page: target, append: false);
  }

  Future<void> nextItemPage(int page) {
    if (!hasItemNextPage) {
      return Future.value();
    }

    return goToItemPage(page);
  }

  Future<void> previousItemPage(int page) {
    if (!hasItemPreviousPage) {
      return Future.value();
    }

    return goToItemPage(page);
  }

  Future<void> loadMoreItems() {
    if (!hasMoreItems) {
      return Future.value();
    }

    return getItems(page: _itemCurrentPage + 1, append: true);
  }

  Future<void> refreshItems() {
    return getItems(page: _itemCurrentPage, append: false);
  }

  // ============================================================
  // KPI
  // ============================================================

  /// KPI bulan berjalan:
  /// total pcs, estimasi upah, dan jumlah item aktif.
  Future<void> refreshKpi() async {
    final now = DateTime.now();

    final monthStart = DateTime(now.year, now.month, 1);

    final monthEnd = DateTime(now.year, now.month + 1, 0);

    try {
      final entriesResult = await repository.getEntries(
        employeeId: null,
        itemId: null,
        startDate: monthStart,
        endDate: monthEnd,
        search: '',
        page: 1,
        limit: 1,
      );

      entriesResult.fold(
        (l) {
          debugPrint(
            'PieceRateProvider.refreshKpi entries error: ${l.errorMessage}',
          );
        },
        (r) {
          _kpiTotalQuantity = r.totalQuantity;
          _kpiTotalAmount = r.totalAmount;
        },
      );

      final itemsResult = await repository.getItems(
        search: '',
        isActive: true,
        page: 1,
        limit: 1,
      );

      itemsResult.fold(
        (l) {
          debugPrint(
            'PieceRateProvider.refreshKpi items error: ${l.errorMessage}',
          );
        },
        (r) {
          _activeItemTotal = r.total;
        },
      );
    } catch (e) {
      debugPrint('PieceRateProvider.refreshKpi exception: $e');
    } finally {
      notifyListeners();
    }
  }

  // ============================================================
  // ITEM MUTATIONS
  // ============================================================

  Future<bool> createItem(PieceRateItem request) async {
    _itemsError = null;

    try {
      return await _runWithLoadingDialog('Sedang membuat item...', () async {
        final result = await repository.createItem(request);

        return result.fold<bool>(
          (l) {
            _itemsError = l.errorMessage;

            debugPrint('PieceRateProvider.createItem error: ${l.errorMessage}');

            return false;
          },
          (r) {
            _items = [r, ..._items];
            _itemTotal++;

            _syncActiveItemOption(r);

            if (!_hasLoadedItemOptions && r.isActive) {
              _activeItemTotal++;
            }

            return true;
          },
        );
      });
    } catch (e) {
      _itemsError = e.toString();

      debugPrint('PieceRateProvider.createItem exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updateItem(PieceRateItem request) async {
    _itemsError = null;

    final previousItem = _findItemById(request.id);

    try {
      return await _runWithLoadingDialog('Sedang mengubah item...', () async {
        final result = await repository.updateItem(request);

        return result.fold<bool>(
          (l) {
            _itemsError = l.errorMessage;

            debugPrint('PieceRateProvider.updateItem error: ${l.errorMessage}');

            return false;
          },
          (r) {
            final index = _items.indexWhere((e) => e.id == r.id);

            if (index >= 0) {
              _items = [..._items]..[index] = r;
            }

            _syncActiveItemOption(r, wasActive: previousItem?.isActive);

            return true;
          },
        );
      });
    } catch (e) {
      _itemsError = e.toString();

      debugPrint('PieceRateProvider.updateItem exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> toggleItemActive(PieceRateItem item) {
    return updateItem(item.copyWith(isActive: !item.isActive));
  }

  Future<bool> deleteItem(String id) async {
    _itemsError = null;

    final previousItem = _findItemById(id);

    try {
      return await _runWithLoadingDialog('Sedang menghapus item...', () async {
        final result = await repository.deleteItem(id);

        return result.fold<bool>(
          (l) {
            _itemsError = l.errorMessage;

            debugPrint('PieceRateProvider.deleteItem error: ${l.errorMessage}');

            return false;
          },
          (r) {
            _items = _items.where((e) => e.id != r).toList();

            _itemTotal = (_itemTotal - 1).clamp(0, 1 << 30);

            if (_hasLoadedItemOptions) {
              final existed = _activeItemOptions.any((e) => e.id == r);

              _activeItemOptions = _activeItemOptions
                  .where((e) => e.id != r)
                  .toList();

              if (existed) {
                _activeItemTotal = (_activeItemTotal - 1).clamp(0, 1 << 30);
              }
            } else if (previousItem?.isActive == true) {
              _activeItemTotal = (_activeItemTotal - 1).clamp(0, 1 << 30);
            }

            return true;
          },
        );
      });
    } catch (e) {
      _itemsError = e.toString();

      debugPrint('PieceRateProvider.deleteItem exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  // ============================================================
  // ENTRY MUTATIONS
  // ============================================================

  Future<bool> createEntry(BulkEntryDraft draft) async {
    _entriesError = null;

    try {
      return await _runWithLoadingDialog(
        'Sedang mencatat hasil kerja...',
        () async {
          final result = await repository.createEntry(draft);

          return result.fold<bool>(
            (l) {
              _entriesError = l.errorMessage;

              debugPrint(
                'PieceRateProvider.createEntry error: ${l.errorMessage}',
              );

              return false;
            },
            (r) {
              _entries = [r, ..._entries];
              _entryTotal++;

              return true;
            },
          );
        },
      );
    } catch (e) {
      _entriesError = e.toString();

      debugPrint('PieceRateProvider.createEntry exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> bulkCreateEntries(List<BulkEntryDraft> drafts) async {
    _entriesError = null;

    try {
      return await _runWithLoadingDialog(
        'Sedang menyimpan ${drafts.length} hasil kerja...',
        () async {
          final result = await repository.bulkCreateEntries(drafts);

          return result.fold<bool>(
            (l) {
              _entriesError = l.errorMessage;

              debugPrint(
                'PieceRateProvider.bulkCreateEntries error: ${l.errorMessage}',
              );

              return false;
            },
            (r) {
              _entryTotal += r;

              return true;
            },
          );
        },
      );
    } catch (e) {
      _entriesError = e.toString();

      debugPrint('PieceRateProvider.bulkCreateEntries exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> updateEntry(String id, BulkEntryDraft draft) async {
    _entriesError = null;

    try {
      return await _runWithLoadingDialog(
        'Sedang mengubah hasil kerja...',
        () async {
          final result = await repository.updateEntry(id, draft);

          return result.fold<bool>(
            (l) {
              _entriesError = l.errorMessage;

              debugPrint(
                'PieceRateProvider.updateEntry error: ${l.errorMessage}',
              );

              return false;
            },
            (r) {
              final index = _entries.indexWhere((e) => e.id == r.id);

              if (index >= 0) {
                _entries = [..._entries]..[index] = r;
              }

              return true;
            },
          );
        },
      );
    } catch (e) {
      _entriesError = e.toString();

      debugPrint('PieceRateProvider.updateEntry exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }

  Future<bool> deleteEntry(String id) async {
    _entriesError = null;

    try {
      return await _runWithLoadingDialog(
        'Sedang menghapus hasil kerja...',
        () async {
          final result = await repository.deleteEntry(id);

          return result.fold<bool>(
            (l) {
              _entriesError = l.errorMessage;

              debugPrint(
                'PieceRateProvider.deleteEntry error: ${l.errorMessage}',
              );

              return false;
            },
            (r) {
              _entries = _entries.where((e) => e.id != r).toList();

              _entryTotal = (_entryTotal - 1).clamp(0, 1 << 30);

              return true;
            },
          );
        },
      );
    } catch (e) {
      _entriesError = e.toString();

      debugPrint('PieceRateProvider.deleteEntry exception: $e');

      return false;
    } finally {
      notifyListeners();
    }
  }
}
