import 'package:flutter/material.dart';

class BudgetItem {
  final String id;
  final String categoryId;
  final int limitAmount;
  final String month; // ví dụ: "11/2026"

  BudgetItem({
    required this.id,
    required this.categoryId,
    required this.limitAmount,
    required this.month,
  });
}

class SavingGoal {
  final String id;
  final String title;
  final int targetAmount;
  int currentAmount;
  final DateTime deadline;
  final IconData icon;
  final Color color;

  SavingGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.currentAmount,
    required this.deadline,
    required this.icon,
    required this.color,
  });

  double get progress => (currentAmount / targetAmount).clamp(0.0, 1.0);
  int get remaining => targetAmount - currentAmount;
}
