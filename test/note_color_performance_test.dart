import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:note/note.dart'; // Sesuaikan dengan nama project Anda

// Versi Optimized: Mengambil 'today' sebagai parameter agar tidak dihitung berulang kali di dalam loop
Color noteColorByDeadlineOptimized(DateTime? deadline, DateTime today) {
  if (deadline == null) return Colors.yellow.shade300; // [cite: 280]

  final dl = DateTime(deadline.year, deadline.month, deadline.day); // [cite: 283]
  final diffDays = dl.difference(today).inDays; // [cite: 285]

  if (diffDays < 0) return Colors.red.shade900; // [cite: 288, 289]
  if (diffDays <= 1) return Colors.red.shade400; // [cite: 291, 292]
  if (diffDays <= 3) return Colors.orange.shade400; // [cite: 294, 295]
  if (diffDays <= 7) return Colors.lightGreen.shade400; // [cite: 297]
  return Colors.green.shade400; // [cite: 299]
}

void main() {
  test('Performance compare: original vs optimized noteColorByDeadline', () {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    // Membuat 200.000 data dummy untuk simulasi beban kerja berat [cite: 312]
    final deadlines = List<DateTime?>.generate(200000, (i) {
      if (i % 10 == 0) return null;
      return today.add(Duration(days: (i % 30) - 10));
    });

    // 1. Menguji Versi Original
    final swOriginal = Stopwatch()..start(); // [cite: 332]
    for (final d in deadlines) {
      noteColorByDeadline(d); // Memanggil fungsi yang saat ini ada di note.dart [cite: 326]
    }
    swOriginal.stop(); // [cite: 330]

    // 2. Menguji Versi Optimized
    final swOptimized = Stopwatch()..start(); // [cite: 339]
    for (final d in deadlines) {
      noteColorByDeadlineOptimized(d, today); // Memasukkan 'today' yang sudah dihitung sekali [cite: 339]
    }
    swOptimized.stop(); // [cite: 339]

    // Output untuk laporan praktikum [cite: 339]
    // ignore: avoid_print
    print('Original ms: ${swOriginal.elapsedMilliseconds}'); // [cite: 42, 43, 44, 45]
    // ignore: avoid_print
    print('Optimized ms: ${swOptimized.elapsedMilliseconds}'); // [cite: 45]

    // Sanity check: Pastikan fungsi masih bekerja dengan benar [cite: 46]
    expect(noteColorByDeadline(null), Colors.yellow.shade300);
  });
}