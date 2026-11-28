// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hris_app/core/config/enum.dart';
import 'package:flutter_hris_app/core/config/extension.dart';
import 'package:flutter_hris_app/core/config/global.dart';
import 'package:flutter_hris_app/core/shared/app_secure_storage.dart';
import 'auth_repository.dart';
import 'user.dart';
import 'user_model.dart';

class AuthProvider with ChangeNotifier {
  final AuthRepository? _repository;

  AuthProvider({AuthRepository? repository, User? initialUser})
      : _repository = repository,
        _user = initialUser;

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

  Future<User?> login(String email, String password) async {
    try {
      _errorMessage = null;
      _isLoadingLogin = true;
      notifyListeners();

      if (_repository != null) {
        final res = await _repository.loginUser(email, password);
        res.fold(
          (l) => _errorMessage = l.errorMessage,
          (r) => _user = r,
        );
      } else {
        _user = User(
          id: 'user-stub',
          name: email.split('@').first,
          employeeId: 'emp-stub',
          email: email,
          role: email.contains('admin')
              ? Role.admin
              : (email.contains('owner') ? Role.owner : Role.employee),
          isActive: true,
          storeName: 'Sixbox Store',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
      }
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

      if (_repository != null) {
        final res = await _repository.updateStoreSettings(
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
      } else {
        _user = _user!.copyWith(
          storeName: newStoreName,
          isShift: isShift ?? _user!.isShift,
          updatedAt: DateTime.now(),
        );
      }

      final model = UserModel(
        id: _user!.id,
        name: _user!.name,
        employeeId: _user!.employeeId,
        email: _user!.email,
        role: _user!.role,
        isActive: _user!.isActive,
        storeName: _user!.storeName,
        isShift: _user!.isShift,
        createdAt: _user!.createdAt,
        updatedAt: _user!.updatedAt,
        nik: _user!.nik,
        position: _user!.position,
        department: _user!.department,
      );
      try {
        await AppSecureStorage().writeUser(model);
      } catch (_) {}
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

      if (_repository != null) {
        final res = await _repository.changePassword(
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
      }
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      if (!completer.isCompleted) completer.complete();
    }
  }

  Future<void> refreshProfile() async {
    try {
      if (_repository != null) {
        final res = await _repository.getMe();
        res.fold((l) => null, (r) {
          _user = r;
          notifyListeners();
        });
      } else {
        _user = await AppSecureStorage().readUser() ?? _user;
        notifyListeners();
      }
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

