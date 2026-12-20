import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../data/models/activity_log_model.dart';
import '../../routes/app_routes.dart';

class AuthController extends GetxController {
  final box = GetStorage();
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  String _hashPassword(String password) {
    return sha256.convert(utf8.encode(password)).toString();
  }

  String _nowTimestamp() {
    final now = DateTime.now();
    final d = now.day.toString().padLeft(2, '0');
    final m = now.month.toString().padLeft(2, '0');
    final h = now.hour.toString().padLeft(2, '0');
    final min = now.minute.toString().padLeft(2, '0');
    final s = now.second.toString().padLeft(2, '0');
    return '$d/$m/${now.year} $h:$min:$s';
  }

  void _addLog(String user, String role, String action, String detail) {
    List logs = box.read('activity_logs') ?? [];
    logs.insert(
      0,
      ActivityLogModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        user: user,
        role: role,
        action: action,
        detail: detail,
        timestamp: _nowTimestamp(),
      ).toJson(),
    );
    box.write('activity_logs', logs);
  }

  void register() {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();
    const String role = 'kasir';

    if (username.isEmpty || password.isEmpty) {
      Get.snackbar('Gagal', 'Username dan Password tidak boleh kosong',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    List users = box.read('users') ?? [];
    if (users.any((u) => u['username'] == username)) {
      Get.snackbar('Gagal', 'Username sudah terdaftar',
          snackPosition: SnackPosition.BOTTOM);
      return;
    }

    users.add({
      'username': username,
      'password': _hashPassword(password),
      'role': role,
    });
    box.write('users', users);
    _addLog(username, role, 'REGISTER', 'Akun kasir baru dibuat');

    usernameController.clear();
    passwordController.clear();

    Get.snackbar('Berhasil', 'Akun kasir berhasil dibuat, silakan Login',
        snackPosition: SnackPosition.BOTTOM);
    Get.offNamed(AppRoutes.LOGIN);
  }

  void login() {
    String username = usernameController.text.trim();
    String password = passwordController.text.trim();
    final hashed = _hashPassword(password);

    List users = box.read('users') ?? [];
    final found = users.firstWhereOrNull(
          (u) =>
      u['username'] == username &&
          (u['password'] == hashed || u['password'] == password),
    );

    if (found != null) {
      final role = (found['role'] ?? 'kasir').toString();
      box.write('isLoggedIn', true);
      box.write('currentUser', username);
      box.write('currentRole', role);

      _addLog(username, role, 'LOGIN', 'Berhasil masuk ke aplikasi');

      usernameController.clear();
      passwordController.clear();
      Get.offAllNamed(AppRoutes.HOME);
    } else {
      Get.snackbar('Gagal', 'Username atau Password salah',
          snackPosition: SnackPosition.BOTTOM);
    }
  }
}