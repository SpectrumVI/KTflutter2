import 'package:flutter/material.dart';

class Task {
  final String id;
  String title;
  bool isCompleted;
  final DateTime createdAt;
  int importance; // Важность от 1 до 5

  Task({
    required this.title,
    required this.importance,
    required this.createdAt,
    this.isCompleted = false,
  }) : id = UniqueKey().toString();
}

enum FilterStatus { all, completed, incomplete }

enum SortCriteria { byDate, byImportance, byTitle }