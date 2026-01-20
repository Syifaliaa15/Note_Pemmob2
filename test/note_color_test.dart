import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note/note.dart'; // Sesuaikan dengan nama package Anda

void main() {
  test('noteColorByDeadline returns correct color by deadline range', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Test: Jika deadline sudah lewat (Overdue) harus merah tua [cite: 105]
    final overdue = today.subtract(const Duration(days: 1));
    expect(noteColorByDeadline(overdue), Colors.red.shade900);

    // Test: Jika deadline besok harus merah terang [cite: 106]
    final dueTomorrow = today.add(const Duration(days: 1));
    expect(noteColorByDeadline(dueTomorrow), Colors.red.shade400);

    // Test: Jika deadline kosong harus kuning [cite: 109]
    expect(noteColorByDeadline(null), Colors.yellow.shade300);
  });
}