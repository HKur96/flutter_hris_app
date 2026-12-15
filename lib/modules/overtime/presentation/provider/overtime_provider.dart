import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/base_pagination.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_enums.dart';
import 'package:flutter_hris_app/modules/overtime/domain/entity/overtime_request.dart';
import 'package:flutter_hris_app/modules/overtime/domain/repository/overtime_repository.dart';

class OvertimeProvider extends BaseProvider<OvertimeRepository> {
  OvertimeProvider(OvertimeRepository repository)
    : super(repository: repository);

  // ============================================================
  // REQUEST LIST STATE
  // ============================================================

  List<OvertimeRequest> _requests = [];

  List<OvertimeRequest> get requests => _requests;

  BasePagination<OvertimeRequest>? _pagination;

  BasePagination<OvertimeRequest>? get pagination => _pagination;

  bool _isLoadingRequests = false;

  bool get isLoadingRequests => _isLoadingRequests;

  bool _isLoadingMore = false;

  bool get isLoadingMore => _isLoadingMore;

  bool _hasLoadedRequests = false;

  bool get hasLoadedRequests => _hasLoadedRequests;

  String? _requestsError;

  String? get requestsError => _requestsError;

  int _currentPage = 1;

  int get currentPage => _currentPage;

  int _limit = 20;

  int get limit => _limit;

  int _total = 0;

  int get total => _total;

  int get pendingCount =>
      _requests.where((r) => r.status == OvertimeStatus.pending).length;

  int get approvedCount =>
      _requests.where((r) => r.status == OvertimeStatus.approved).length;

  double get estimatedTotalPay =>
      _requests.fold<double>(0, (sum, r) => sum + (r.estimatedOvertimePay ?? 0));

  int _totalPages = 0;

  int get totalPages => _totalPages;

  bool get hasNextPage => _currentPage < _totalPages;

  bool get hasPreviousPage => _currentPage > 1;

  // ============================================================
  // FILTER STATE
  // ============================================================

  String _searchQuery = '';

  String get searchQuery => _searchQuery;

  String? _employeeId;

  String? get employeeId => _employeeId;

  OvertimeStatus? _status;

  OvertimeStatus? get status => _status;

  DateTime? _startDate;

  DateTime? get startDate => _startDate;

  DateTime? _endDate;

  DateTime? get endDate => _endDate;

  // ============================================================
  // DETAIL STATE
  // ============================================================

  OvertimeRequest? _selectedRequest;

  OvertimeRequest? get selectedRequest => _selectedRequest;

  bool _isLoadingDetail = false;

  bool get isLoadingDetail => _isLoadingDetail;

  String? _detailError;

  String? get detailError => _detailError;

  // ============================================================
  // MUTATION STATE
  // ============================================================

  bool _isSubmitting = false;

  bool get isSubmitting => _isSubmitting;

  bool _isApproving = false;

  bool get isApproving => _isApproving;

  bool _isRejecting = false;

  bool get isRejecting => _isRejecting;

  bool _isCancelling = false;

  bool get isCancelling => _isCancelling;

  String? _mutationError;

  String? get mutationError => _mutationError;

  void _upsertRequest(OvertimeRequest request) {
    final index = _requests.indexWhere((x) => x.id == request.id);

    if (index == -1) {
      _requests = [request, ..._requests];
    } else {
      final updated = [..._requests];
      updated[index] = request;
      _requests = updated;
    }

    if (_selectedRequest?.id == request.id) {
      _selectedRequest = request;
    }
  }

  // ============================================================
  // GET OVERTIME REQUESTS
  // ============================================================

  Future<bool> getOvertimeRequests({
    String? employeeId,
    OvertimeStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    String? search,
    int? page,
    int? limit,
    bool append = false,
    bool forceRefresh = false,
  }) async {
    if (_isLoadingRequests || _isLoadingMore) return false;

    if (append && !hasNextPage) return false;

    if (append && !_hasLoadedRequests) return false;

    if (!append && _hasLoadedRequests && !forceRefresh) {
      // Tetap lanjut jika filter atau halaman berubah.
    }

    final requestedPage = append ? _currentPage + 1 : (page ?? 1);

    if (!append) {
      _isLoadingRequests = true;
      _requestsError = null;
    } else {
      _isLoadingMore = true;
    }

    notifyListeners();

    try {
      final result = await repository.getOvertimeRequests(
        employeeId: employeeId ?? _employeeId,
        status: status ?? _status,
        startDate: startDate ?? _startDate,
        endDate: endDate ?? _endDate,
        limit: limit ?? _limit,
        offset: (requestedPage) * (limit ?? _limit),
      );

      final folded = result.fold(
        (error) {
          if (append) {
            _requestsError = error.toString();
          } else {
            _requestsError = error.toString();
            _requests = [];
            _pagination = null;
            _hasLoadedRequests = false;
          }

          return false;
        },
        (response) {
          if (append) {
            final existingIds = _requests.map((x) => x.id).toSet();

            final newItems = response.data
                .where((x) => !existingIds.contains(x.id))
                .toList();

            _requests = [..._requests, ...newItems];
          } else {
            _requests = response.data;
          }

          _pagination = response;
          _currentPage = response.currentPage;
          _limit = response.limit;
          _total = response.total;
          _totalPages = response.totalPage;
          _hasLoadedRequests = true;
          _requestsError = null;

          return true;
        },
      );
      return folded;
    } catch (e) {
      _requestsError = e.toString();
      return false;
    } finally {
      _isLoadingRequests = false;
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // ============================================================
  // REFRESH & PAGINATION
  // ============================================================

  Future<bool> refreshRequests() {
    return getOvertimeRequests(page: 1, forceRefresh: true);
  }

  Future<bool> nextPage() {
    if (!hasNextPage) return Future.value(false);

    return getOvertimeRequests(append: true);
  }

  Future<bool> previousPage() {
    if (!hasPreviousPage) return Future.value(false);

    return getOvertimeRequests(page: _currentPage - 1, forceRefresh: true);
  }

  Future<bool> goToPage(int page) {
    if (page < 1 || page > _totalPages) {
      return Future.value(false);
    }

    return getOvertimeRequests(page: page, forceRefresh: true);
  }

  Future<bool> loadMoreRequests() {
    return nextPage();
  }

  // ============================================================
  // FILTER MANAGEMENT
  // ============================================================

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setEmployeeFilter(String? value) {
    _employeeId = value;
    notifyListeners();
  }

  void setStatusFilter(OvertimeStatus? value) {
    _status = value;
    notifyListeners();
  }

  void setDateFilter({DateTime? startDate, DateTime? endDate}) {
    _startDate = startDate;
    _endDate = endDate;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _employeeId = null;
    _status = null;
    _startDate = null;
    _endDate = null;

    notifyListeners();
  }

  Future<bool> applyFilters({
    String? search,
    String? employeeId,
    OvertimeStatus? status,
    DateTime? startDate,
    DateTime? endDate,
    bool clearEmployee = false,
    bool clearStatus = false,
    bool clearStartDate = false,
    bool clearEndDate = false,
  }) {
    _searchQuery = search ?? _searchQuery;

    if (clearEmployee) {
      _employeeId = null;
    } else if (employeeId != null) {
      _employeeId = employeeId;
    }

    if (clearStatus) {
      _status = null;
    } else if (status != null) {
      _status = status;
    }

    if (clearStartDate) {
      _startDate = null;
    } else if (startDate != null) {
      _startDate = startDate;
    }

    if (clearEndDate) {
      _endDate = null;
    } else if (endDate != null) {
      _endDate = endDate;
    }

    _currentPage = 1;

    return getOvertimeRequests(page: 1, forceRefresh: true);
  }

  // ============================================================
  // GET DETAIL
  // ============================================================

  Future<OvertimeRequest?> getOvertimeDetail(String id) async {
    if (_isLoadingDetail) return null;

    _isLoadingDetail = true;
    _detailError = null;
    notifyListeners();

    try {
      final result = await repository.getOvertimeDetail(id);

      final folded = result.fold(
        (error) {
          _detailError = error.toString();
          return null;
        },
        (request) {
          _selectedRequest = request;
          _upsertRequest(request);
          return request;
        },
      );
      return folded;
    } catch (e) {
      _detailError = e.toString();
      return null;
    } finally {
      _isLoadingDetail = false;
      notifyListeners();
    }
  }

  void clearSelectedRequest() {
    _selectedRequest = null;
    _detailError = null;
    notifyListeners();
  }

  // ============================================================
  // CREATE REQUEST
  // ============================================================

  Future<bool> createOvertimeRequest(OvertimeRequestDraft draft) async {
    if (_isSubmitting) return false;

    _isSubmitting = true;
    _mutationError = null;
    notifyListeners();

    try {
      final result = await repository.createOvertimeRequest(draft);

      return await result.fold(
        (error) async {
          _mutationError = error.toString();
          return false;
        },
        (request) async {
          _upsertRequest(request);

          // Sinkronkan pagination dan filter dari server.
          await refreshRequests();

          return true;
        },
      );
    } catch (e) {
      _mutationError = e.toString();
      return false;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ============================================================
  // APPROVE REQUEST
  // ============================================================

  Future<bool> approveOvertimeRequest(String id) async {
    if (_isApproving) return false;

    _isApproving = true;
    _mutationError = null;
    notifyListeners();

    try {
      final result = await repository.approveOvertimeRequest(id);

      final folded = result.fold(
        (error) {
          _mutationError = error.toString();
          return false;
        },
        (request) {
          _upsertRequest(request);
          notifyListeners();
          return true;
        },
      );
      return folded;
    } catch (e) {
      _mutationError = e.toString();
      return false;
    } finally {
      _isApproving = false;
      notifyListeners();
    }
  }

  // ============================================================
  // REJECT REQUEST
  // ============================================================

  Future<bool> rejectOvertimeRequest({
    required String id,
    required String reason,
  }) async {
    if (_isRejecting) return false;

    if (reason.trim().isEmpty) {
      _mutationError = 'Alasan penolakan wajib diisi.';
      notifyListeners();
      return false;
    }

    _isRejecting = true;
    _mutationError = null;
    notifyListeners();

    try {
      final result = await repository.rejectOvertimeRequest(
        id: id,
        reason: reason,
      );

      final folded = result.fold(
        (error) {
          _mutationError = error.toString();
          return false;
        },
        (request) {
          _upsertRequest(request);
          notifyListeners();
          return true;
        },
      );
      return folded;
    } catch (e) {
      _mutationError = e.toString();
      return false;
    } finally {
      _isRejecting = false;
      notifyListeners();
  }
  }

  // ============================================================
  // CANCEL REQUEST
  // ============================================================

  Future<bool> cancelOvertimeRequest(String id) async {
    if (_isCancelling) return false;

    _isCancelling = true;
    _mutationError = null;
    notifyListeners();

    try {
      final result = await repository.cancelOvertimeRequest(id);

      final folded = result.fold(
        (error) {
          _mutationError = error.toString();
          return false;
        },
        (request) {
          _upsertRequest(request);
          notifyListeners();
          return true;
        },
      );
      return folded;
    } catch (e) {
      _mutationError = e.toString();
      return false;
    } finally {
      _isCancelling = false;
      notifyListeners();
    }
  }

  // ============================================================
  // CLEAR STATE
  // ============================================================

  void clearRequests() {
    _requests = [];
    _pagination = null;

    _currentPage = 1;
    _total = 0;
    _totalPages = 0;

    _hasLoadedRequests = false;
    _requestsError = null;

    notifyListeners();
  }

  void clearMutationError() {
    _mutationError = null;
    notifyListeners();
  }
}
