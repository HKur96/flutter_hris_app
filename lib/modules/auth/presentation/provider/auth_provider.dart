// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter_hris_app/core/config/base_provider.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'package:flutter_hris_app/modules/auth/domain/entity/setup_status.dart';
import 'package:flutter_hris_app/modules/auth/domain/repository/auth_repository.dart';

import '../../domain/entity/user.dart';
import '../../data/model/user_model.dart';

class AuthProvider extends BaseProvider<AuthRepository> {
  AuthProvider({required super.repository});

  bool _isLoadingLogin = false;
  String? _errorMessage;
  User? _user;
  String? _loadingMessage;

  bool get isLoadingLogin => _isLoadingLogin;
  bool get isLoading => _isLoadingLogin;
  String? get errorMessage => _errorMessage;
  User? get user => _user;
  String? get loadingMessage => _loadingMessage;

  void setUser(User? user) {
    _user = user;
    notifyListeners();
  }

  Future<User?> getCurrentUser() async {
    try {
      _user = await AppSecureStorage().currentUser;
      return _user;
    } catch (_) {
      return null;
    } finally {
      notifyListeners();
    }
  }

  Future<SetupStatus?> checkSetupStatus() async {
    try {
      SetupStatus? setupStatus;
      final res = await repository.checkSetupStatus();
      res.fold(
        (l) {
          setupStatus = null;
          throw 'Gagal get setup status';
        },
        (r) {
          setupStatus = r;
        },
      );

      return setupStatus;
    } catch (e) {
      return null;
    }
  }

  Future<User?> setupInitialOwner(String email, String password) async {
    try {
      _isLoadingLogin = true;
      notifyListeners();

      final res = await repository.setupInitialOwner(email, password);

      res.fold((l) {}, (r) {
        _user = r;
      });

      return _user;
    } catch (e) {
      return null;
    } finally {
      _isLoadingLogin = false;
      notifyListeners();
    }
  }

  Future<void> _persistUser(User user) async {
    final model = UserModel(
      id: user.id,
      name: user.name,
      employeeId: user.employeeId,
      email: user.email,
      role: user.role,
      isActive: user.isActive,
      storeName: user.storeName,
      isShift: user.isShift,
      createdAt: user.createdAt,
      updatedAt: user.updatedAt,
      nik: user.nik,
      position: user.position,
      department: user.department,
    );
    try {
      await AppSecureStorage().writeUser(model);
    } catch (_) {}
  }

  Future<bool> initStoreSetup({
    required String storeName,
    required String defaultStartTime,
    required String defaultEndTime,
    required int breakTimeMinutes,
    required bool isShift,
    required String industry,
  }) async {
    try {
      _isLoadingLogin = true;
      _errorMessage = null;
      notifyListeners();

      bool isSuccess = false;

      final res = await repository.initStoreSetup(
        isShift: isShift,
        industry: industry,
        storeName: storeName,
        defaultStartTime: defaultStartTime,
        defaultEndTime: defaultEndTime,
        breakTimeMinutes: breakTimeMinutes,
      );
      res.fold(
        (l) {
          _errorMessage = l.errorMessage;
          isSuccess = false;
        },
        (r) {
          isSuccess = r;
          if (!r) {
            _errorMessage = 'Gagal menyimpan pengaturan toko';
          }
        },
      );

      if (isSuccess && _user != null) {
        _user = _user!.copyWith(
          storeName: storeName,
          isShift: isShift,
          updatedAt: DateTime.now(),
        );
        await _persistUser(_user!);
      }

      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoadingLogin = false;
      notifyListeners();
    }
  }

  Future<User?> login(String email, String password) async {
    try {
      _errorMessage = null;
      _isLoadingLogin = true;
      notifyListeners();

      final res = await repository.loginUser(email, password);
      res.fold((l) => _errorMessage = l.errorMessage, (r) => _user = r);
      return _user;
    } catch (e) {
      _errorMessage = e.toString();
      return null;
    } finally {
      _isLoadingLogin = false;
      notifyListeners();
    }
  }

  Future<bool> updateStoreName(String newStoreName, {bool? isShift}) async {
    if (_user == null) return false;
    var completer = Completer();
    try {
      if (gNavigatorKey.currentContext != null) {
        gNavigatorKey.currentContext!.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Sedang mengubah data Anda...',
        );
      }
      _errorMessage = null;
      notifyListeners();

      final res = await repository.updateStoreSettings(
        newStoreName,
        isShift: isShift,
      );
      bool isSuccess = true;
      String finalName = newStoreName;
      res.fold(
        (l) {
          _errorMessage = l.errorMessage;
          isSuccess = false;
        },
        (r) {
          finalName = r;
          isSuccess = true;
        },
      );
      if (!isSuccess) {
        notifyListeners();
        return false;
      }
      _user = _user!.copyWith(
        storeName: finalName,
        isShift: isShift ?? _user!.isShift,
        updatedAt: DateTime.now(),
      );

      await _persistUser(_user!);
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
    }
  }

  Future<bool> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    var completer = Completer();
    try {
      if (gNavigatorKey.currentContext != null) {
        gNavigatorKey.currentContext!.showLoadingDialog(
          dismissCompleter: completer,
          text: 'Sedang mengubah password Anda',
        );
      }
      _errorMessage = null;
      notifyListeners();

      final res = await repository.changePassword(
        oldPassword: oldPassword,
        newPassword: newPassword,
      );
      final bool isSuccess = res.fold(
        (l) {
          _errorMessage = l.errorMessage;
          notifyListeners();
          return false;
        },
        (r) {
          notifyListeners();
          return r;
        },
      );
      return isSuccess;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
    }
  }

  Future<void> refreshProfile() async {
    try {
      final res = await repository.getMe();
      res.fold((l) => null, (r) {
        _user = r;
        notifyListeners();
      });
    } catch (_) {
      _user = await AppSecureStorage().readUser() ?? _user;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    try {
      await AppSecureStorage().clearAll();
    } catch (_) {}
    _user = null;
    notifyListeners();
  }
}
