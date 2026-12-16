import 'package:flutter/material.dart';

enum CategoryType { expense, income }

class CategoryItem {
  final String id;
  final String name;
  final CategoryType type;
  final IconData icon;
  final Color color;
  final List<String> subCategories;

  CategoryItem({
    required this.id,
    required this.name,
    required this.type,
    required this.icon,
    required this.color,
    this.subCategories = const [],
  });
}
