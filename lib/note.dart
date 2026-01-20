import 'package:flutter/material.dart';

class Note {
  final int? id;
  final String title;
  final String content;
  final DateTime createdAt;
  final DateTime? deadline;

  Note({
    this.id,
    required this.title,
    required this.content,
    required this.createdAt,
    this.deadline,
  });

  // Konversi ke Map untuk SQLite & Firestore
  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'content': content,
      'createdAt': createdAt.toIso8601String(),
      'deadline': deadline?.toIso8601String(),
    };
  }

  // Konversi dari Map
  factory Note.fromMap(Map<String, dynamic> map, {int? id}) {
    return Note(
      id: id,
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      createdAt: map['createdAt'] != null 
          ? DateTime.parse(map['createdAt']) 
          : DateTime.now(),
      deadline: map['deadline'] != null 
          ? DateTime.parse(map['deadline']) 
          : null,
    );
  }
}

Color noteColorByDeadline(DateTime? deadline) {
  if (deadline == null) return Colors.yellow.shade300;
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final dl = DateTime(deadline.year, deadline.month, deadline.day);
  final diffDays = dl.difference(today).inDays;

  if (diffDays < 0) return Colors.red.shade900;
  if (diffDays <= 1) return Colors.red.shade400;
  if (diffDays <= 3) return Colors.orange.shade400;
  if (diffDays <= 7) return Colors.lightGreen.shade400;
  return Colors.green.shade400;
}