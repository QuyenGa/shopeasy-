import 'package:flutter/material.dart';

enum WalletType { cash, bank, ewallet, credit }

class WalletItem {
  final String id;
  final String name;
  final WalletType type;
  int balance;
  final IconData icon;
  final Color color;
  final String? accountNumber;

  WalletItem({
    required this.id,
    required this.name,
    required this.type,
    required this.balance,
    required this.icon,
    required this.color,
    this.accountNumber,
  });

  String get typeName {
    switch (type) {
      case WalletType.cash:
        return 'Tiền mặt';
      case WalletType.bank:
        return 'Tài khoản ngân hàng';
      case WalletType.ewallet:
        return 'Ví điện tử';
      case WalletType.credit:
        return 'Thẻ tín dụng';
    }
  }
}
