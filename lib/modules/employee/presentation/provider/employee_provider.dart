import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_record.dart';
import 'package:flutter_hris_app/modules/employee/domain/entity/employee_user.dart';
import 'package:flutter_hris_app/modules/employee/domain/repository/employee_repository.dart';

class EmployeeProvider extends BaseProvider<EmployeeRepository> {
  EmployeeProvider({required super.repository});

  bool _isLoadingEmployees = false;
  bool _isLoadingMoreEmployees = false;
  bool _hasLoadedEmployees = false;
  String? _employeesError;
  List<Employee> _employees = [];

  bool _isLoadingEmployeeOptions = false;
  bool _hasLoadedEmployeeOptions = false;
  String? _employeeOptionsError;
  List<Employee> _activeEmployeeOptions = [];

  bool _isLoadingAccounts = false;
  bool _isLoadingMoreAccounts = false;
  bool _hasLoadedAccounts = false;
  String? _accountsError;
  List<EmployeeUser> _accounts = [];

  int _currentPage = 1;
  int _limit = 10;
  int _totalEmployees = 0;

  int _accountsCurrentPage = 1;
  int _accountsLimit = 10;
  int _totalAccounts = 0;

  String _keyword = '';
  String _department = '';
  String _status = '';
  CompensationType? _selectedCompensation;

  String _accountsKeyword = '';
  Role? _accountsRole;
  String? _accountsStatus;

  bool get isLoadingEmployees => _isLoadingEmployees;
  bool get isLoadingMoreEmployees => _isLoadingMoreEmployees;
  bool get hasLoadedEmployees => _hasLoadedEmployees;
  String? get employeesError => _employeesError;
  List<Employee> get employees => _employees;

  bool get isLoadingEmployeeOptions => _isLoadingEmployeeOptions;
  bool get hasLoadedEmployeeOptions => _hasLoadedEmployeeOptions;
  String? get employeeOptionsError => _employeeOptionsError;
  List<Employee> get activeEmployeeOptions =>
      _activeEmployeeOptions.isNotEmpty ? _activeEmployeeOptions : _employees;

  bool get isLoadingAccounts => _isLoadingAccounts;
  bool get isLoadingMoreAccounts => _isLoadingMoreAccounts;
  bool get hasLoadedAccounts => _hasLoadedAccounts;
  String? get accountsError => _accountsError;
  List<EmployeeUser> get accounts => _accounts;

  int _calcTotalPages(int total, int limit) =>
      total == 0 ? 1 : ((total - 1) ~/ limit) + 1;

  int get currentPage => _currentPage;
  int get limit => _limit;
  int get totalEmployees => _totalEmployees;
  int get totalPages => _calcTotalPages(_totalEmployees, _limit);
  bool get hasPreviousPage => _currentPage > 1;
  bool get hasNextPage => _currentPage < totalPages;
  bool get hasMoreEmployees =>
      _employees.length < _totalEmployees && _currentPage < totalPages;

  int get accountsCurrentPage => _accountsCurrentPage;
  int get accountsLimit => _accountsLimit;
  int get totalAccounts => _totalAccounts;
  int get totalAccountsPages => _calcTotalPages(_totalAccounts, _accountsLimit);
  bool get hasPreviousAccountsPage => _accountsCurrentPage > 1;
  bool get hasNextAccountsPage => _accountsCurrentPage < totalAccountsPages;
  bool get hasMoreAccounts =>
      _accounts.length < _totalAccounts &&
      _accountsCurrentPage < totalAccountsPages;

  Future<void> getActiveEmployeeOptions({bool forceRefresh = false}) async {
    if (!forceRefresh &&
        (_isLoadingEmployeeOptions || _hasLoadedEmployeeOptions)) {
      return;
    }

    _isLoadingEmployeeOptions = true;
    _employeeOptionsError = null;
    notifyListeners();

    final result = await repository.getEmployees(
      keyword: '',
      department: '',
      status: 'ACTIVE',
      compensationType: null,
      page: 1,
      limit: 100,
      offset: 1,
    );

    result.fold(
      (l) {
        _employeeOptionsError = l.errorMessage;
        debugPrint(
          'EmployeeProvider.getActiveEmployeeOptions error: ${l.errorMessage}',
        );
      },
      (r) {
        _hasLoadedEmployeeOptions = true;
        _activeEmployeeOptions = List<Employee>.from(r.data);
      },
    );

    _isLoadingEmployeeOptions = false;
    notifyListeners();
  }

  Future<void> getEmployees({
    String? keyword,
    String? department,
    String? status,
    CompensationType? compensationType,
    bool clearCompensationType = false,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingEmployees || _isLoadingMoreEmployees || !hasMoreEmployees) {
        return;
      }
      _isLoadingMoreEmployees = true;
    } else {
      if (keyword != null) _keyword = keyword;
      if (department != null) _department = department;
      if (status != null) _status = status;
      if (clearCompensationType) {
        _selectedCompensation = null;
      } else if (compensationType != null) {
        _selectedCompensation = compensationType;
      }
      if (limit != null && limit > 0) _limit = limit;
      _isLoadingEmployees = true;
    }
    _employeesError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;

    final result = await repository.getEmployees(
      keyword: _keyword,
      department: _department,
      status: _status,
      compensationType: _selectedCompensation,
      page: targetPage,
      limit: _limit,
      offset: targetPage,
    );

    result.fold(
      (l) {
        _employeesError = l.errorMessage;
        debugPrint('EmployeeProvider.getEmployees error: ${l.errorMessage}');
      },
      (r) {
        _hasLoadedEmployees = true;
        _totalEmployees = r.total;
        _currentPage = targetPage;
        if (append) {
          final existingIds = _employees.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _employees = [..._employees, ...newItems];
        } else {
          _employees = r.data;
        }
      },
    );

    _isLoadingEmployees = false;
    _isLoadingMoreEmployees = false;
    notifyListeners();
  }

  Future<void> goToPage(int page) {
    final target = page.clamp(1, totalPages);
    return getEmployees(page: target, append: false);
  }

  Future<void> nextPage() {
    if (!hasNextPage) return Future.value();
    return goToPage(_currentPage + 1);
  }

  Future<void> previousPage() {
    if (!hasPreviousPage) return Future.value();
    return goToPage(_currentPage - 1);
  }

  Future<void> loadMoreEmployees() {
    if (!hasMoreEmployees) return Future.value();
    return getEmployees(page: _currentPage + 1, append: true);
  }

  Future<void> getUsers({
    String? keyword,
    Role? role,
    bool clearRole = false,
    String? status,
    bool clearStatus = false,
    int page = 1,
    int? limit,
    bool append = false,
  }) async {
    if (append) {
      if (_isLoadingAccounts || _isLoadingMoreAccounts || !hasMoreAccounts) {
        return;
      }
      _isLoadingMoreAccounts = true;
    } else {
      if (keyword != null) _accountsKeyword = keyword;
      if (clearRole) {
        _accountsRole = null;
      } else if (role != null) {
        _accountsRole = role;
      }
      if (clearStatus) {
        _accountsStatus = null;
      } else if (status != null) {
        _accountsStatus = status;
      }
      if (limit != null && limit > 0) _accountsLimit = limit;
      _isLoadingAccounts = true;
    }
    _accountsError = null;
    notifyListeners();

    final targetPage = page < 1 ? 1 : page;

    final result = await repository.getUsers(
      keyword: _accountsKeyword,
      role: _accountsRole,
      status: _accountsStatus,
      page: targetPage,
      limit: _accountsLimit,
      offset: targetPage,
    );

    result.fold(
      (l) {
        _accountsError = l.errorMessage;
        debugPrint('EmployeeProvider.getUsers error: ${l.errorMessage}');
      },
      (r) {
        _hasLoadedAccounts = true;
        _totalAccounts = r.total;
        _accountsCurrentPage = targetPage;
        if (append) {
          final existingIds = _accounts.map((e) => e.id).toSet();
          final newItems = r.data.where((e) => !existingIds.contains(e.id));
          _accounts = [..._accounts, ...newItems];
        } else {
          _accounts = List<EmployeeUser>.from(r.data);
        }
      },
    );

    _isLoadingAccounts = false;
    _isLoadingMoreAccounts = false;
    notifyListeners();
  }

  Future<void> goToUsersPage(int page) {
    if (page < 1 || page > totalAccountsPages || page == _accountsCurrentPage) {
      return Future.value();
    }
    return getUsers(page: page);
  }

  Future<void> nextUsersPage() {
    if (!hasNextAccountsPage) return Future.value();
    return getUsers(page: _accountsCurrentPage + 1);
  }

  Future<void> previousUsersPage() {
    if (!hasPreviousAccountsPage) return Future.value();
    return getUsers(page: _accountsCurrentPage - 1);
  }

  Future<void> loadMoreUsers() {
    if (!hasMoreAccounts) return Future.value();
    return getUsers(page: _accountsCurrentPage + 1, append: true);
  }

  void toggleAccountStatusLocally(EmployeeUser account) {
    _accounts = _accounts.map((item) {
      if (item.id != account.id) return item;
      return EmployeeUser(
        id: item.id,
        name: item.name,
        employeeId: item.employeeId,
        email: item.email,
        role: item.role,
        isActive: !item.isActive,
        createdAt: item.createdAt,
        updatedAt: DateTime.now(),
        nik: item.nik,
        department: item.department,
        position: item.position,
        compensationType: item.compensationType,
      );
    }).toList();
    notifyListeners();
  }

  Future<String?> createEmployee(EmployeeRecord dto) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Membuat data karyawan...',
        );
      }

      final res = await repository.createEmployee(dto);

      final employeeId = res.fold<String?>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r['data']['id'] as String?;
        },
      );
      return employeeId;
    } catch (e) {
      debugPrint('EmployeeProvider.createEmployee error: $e');
      return null;
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<bool> createUser({
    required String email,
    required String password,
    required Role role,
    required String employeeId,
    bool isExistingEmployee = false,
  }) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Membuat data user...',
        );
      }

      final res = await repository.createUser(
        email: email,
        password: password,
        role: role,
        employeeId: employeeId,
      );

      final created = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r['success'] == true;
        },
      );

      if (isExistingEmployee) {
        final employees = _employees.map((e) {
          if (e.id == employeeId) {
            return e.copyWith(hasUser: true, updatedAt: DateTime.now());
          }
          return e;
        }).toList();
        _employees = employees;
        notifyListeners();
      }
      return created;
    } catch (e) {
      debugPrint('EmployeeProvider.createUser error: $e');
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<bool> updateEmployeeById(EmployeeRecord emp) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Memperbarui data karyawan...',
        );
      }

      final res = await repository.updateEmployeeById(emp);

      final updated = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r;
        },
      );
      return updated;
    } catch (e) {
      debugPrint('EmployeeProvider.updateEmployeeById error: $e');
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<(String?, bool)> deactivateEmployee(Employee emp) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Menonaktifkan data karyawan...',
        );
      }

      final res = await repository.deactivateEmployeeById(emp);

      final deactivated = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r;
        },
      );

      if (deactivated) {
        _employees.removeWhere((x) => x.id == emp.id);
      }
      return (null, deactivated);
    } catch (e) {
      debugPrint('EmployeeProvider.deactivateEmployee error: $e');
      return (e.toString(), false);
    } finally {
      if (!completer.isCompleted) completer.complete();
      notifyListeners();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<(String?, bool)> deactivateUser(String? userId, bool isActive) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Menonaktifkan data user...',
        );
      }

      final res = await repository.deactivateUserById(userId, isActive);

      final deactivated = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r;
        },
      );

      if (deactivated) {
        _accounts = _accounts.map((e) {
          if (e.id == userId) {
            return e.copyWith(isActive: !e.isActive, updatedAt: DateTime.now());
          }
          return e;
        }).toList();
        notifyListeners();
      }
      return (null, deactivated);
    } catch (e) {
      debugPrint('EmployeeProvider.deactivateUser error: $e');
      return (e.toString(), false);
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<(String?, bool)> updateUserRole(String userId, Role role) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Memperbarui data user...',
        );
      }

      final res = await repository.updateUserRoleById(userId, role);

      final updated = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r;
        },
      );

      _accounts = _accounts.map((e) {
        if (e.id == userId) {
          return e.copyWith(role: role, updatedAt: DateTime.now());
        }
        return e;
      }).toList();
      notifyListeners();
      return (null, updated);
    } catch (e) {
      debugPrint('EmployeeProvider.updateUser error: $e');
      return (e.toString(), false);
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }

  Future<(String?, bool)> resetPassword(
    EmployeeUser emp,
    String newPassword,
  ) async {
    final completer = Completer<void>();
    Future<dynamic>? loadingFuture;
    try {
      final navContext = gNavigatorKey.currentContext;
      if (navContext != null && navContext.mounted) {
        loadingFuture = navContext.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Reset password...',
        );
      }

      final res = await repository.resetPasswordById(emp.id, newPassword);

      final updated = res.fold<bool>(
        (l) {
          throw l.errorMessage;
        },
        (r) {
          return r;
        },
      );
      return (null, updated);
    } catch (e) {
      debugPrint('EmployeeProvider.resetPassword error: $e');
      return (e.toString(), false);
    } finally {
      if (!completer.isCompleted) completer.complete();
      await loadingFuture?.catchError((_) => null);
    }
  }
}
