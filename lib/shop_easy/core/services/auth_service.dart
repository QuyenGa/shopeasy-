import 'package:flutter/material.dart';
import 'api_service.dart';

class UserAccount {
  final String username;
  final String hoTen;
  final String email;
  final String password;
  final String? image;
  final int? age;
  final String? gender;
  final String? phone;
  final String? birthDate;

  const UserAccount({
    required this.username,
    required this.hoTen,
    required this.email,
    this.password = '',
    this.image,
    this.age,
    this.gender,
    this.phone,
    this.birthDate,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    final fullName = '${json['firstName'] ?? ''} ${json['lastName'] ?? ''}'.trim();
    return UserAccount(
      username: json['username'] ?? '',
      hoTen: fullName.isNotEmpty ? fullName : (json['username'] ?? ''),
      email: json['email'] ?? '',
      image: json['image'] as String?,
      age: (json['age'] as num?)?.toInt(),
      gender: json['gender'] as String?,
      phone: json['phone'] as String?,
      birthDate: json['birthDate'] as String?,
    );
  }
}

class AuthService {
  // công tắc sáng tối dùng chung
  static final ValueNotifier<bool> isDarkMode = ValueNotifier<bool>(false);

  static void toggleTheme() {
    isDarkMode.value = !isDarkMode.value;
  }

  // danh sách tài khoản đăng ký tạm
  static final List<UserAccount> _accounts = [];

  // user đang đăng nhập
  static UserAccount? currentUser;

  // đăng ký tài khoản
  static String? register({
    required String hoTen,
    required String email,
    required String password,
  }) {
    final normalizedEmail = email.trim().toLowerCase();
    final exists = _accounts.any((u) => u.email.toLowerCase() == normalizedEmail);
    if (exists) {
      return 'Email này đã được đăng ký. Vui lòng đăng nhập!';
    }
    _accounts.add(
      UserAccount(
        username: normalizedEmail,
        hoTen: hoTen.trim(),
        email: normalizedEmail,
        password: password,
      ),
    );
    return null;
  }

  // đăng nhập
  static Future<String?> login({
    required String username,
    required String password,
  }) async {
    final normalizedInput = username.trim().toLowerCase();
    final idx = _accounts.indexWhere(
      (u) =>
          u.email.toLowerCase() == normalizedInput ||
          u.username.toLowerCase() == normalizedInput,
    );

    if (idx != -1) {
      final account = _accounts[idx];
      if (account.password != password) {
        return 'Tên đăng nhập hoặc mật khẩu không đúng.';
      }
      currentUser = account;
      return null;
    }

    try {
      final user = await ApiService.login(username.trim(), password);
      currentUser = user;
      return null;
    } catch (e) {
      return ApiService.errorMessage(e);
    }
  }

  // đăng xuất
  static void logout() {
    ApiService.logout();
    currentUser = null;
  }
}
