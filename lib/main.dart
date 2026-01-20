import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Import file pendukung dari folder firebase dan root lib
import 'firebase/auth_page.dart';
import 'notes_page.dart';
import 'firebase/notif_service.dart';

void main() async {
  // Memastikan binding framework Flutter sudah siap sebelum memanggil async
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi Firebase menggunakan platform default (sesuai google-services.json)
  await Firebase.initializeApp();

  // Inisialisasi layanan notifikasi lokal
  await NotifService.instance.init();

  // Opsional: Tes notifikasi instan saat aplikasi dijalankan (seperti di rujukan materi)
  await NotifService.instance.showNow(
    title: 'newnotifflutter', 
    body: 'Aplikasi siap digunakan!'
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Notes Hybrid',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.green, // Tema warna hijau sesuai nuansa Matcha
      ),
      // Menggunakan StreamBuilder untuk memantau status login pengguna secara real-time
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snap) {
          // Jika data user tersedia di stream, arahkan ke halaman Notes
          if (snap.hasData) {
            return const NotesPage();
          }
          // Jika data user null, arahkan ke halaman Login/Auth
          return const AuthPage();
        },
      ),
    );
  }
}