import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'note.dart';
import 'note_db.dart';
import 'note_form_page.dart';
import 'firebase/notif_service.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  List<Note> _notes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _refreshNotes(); // Ambil data saat halaman dibuka
  }

  /// Mengambil data terbaru dari SQLite
  Future<void> _refreshNotes() async {
    setState(() => _loading = true);
    final data = await NoteDb.instance.readAllNotes(); // Panggil fungsi Read dari NoteDb
    setState(() {
      _notes = data;
      _loading = false;
    });
  }

  /// Logout dari Firebase Auth
  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut(); // Triggers StreamBuilder di main.dart
  }

  /// Menghapus catatan secara lokal
  Future<void> _deleteNote(Note n) async {
    if (n.id != null) {
      await NoteDb.instance.delete(n.id!); // Hapus dari SQLite
      await NotifService.instance.cancelForNote(n.id.toString()); // Batalkan alarm
      _refreshNotes();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Catatan dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notes'),
        actions: [
          IconButton(
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          // Buka form tambah note
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const NoteFormPage()),
          );
          if (result == true) _refreshNotes(); // Refresh jika ada data baru disimpan
        },
        child: const Icon(Icons.add),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _notes.isEmpty
              ? const Center(child: Text('Belum ada catatan.'))
              : Padding(
                  padding: const EdgeInsets.all(10),
                  child: GridView.builder(
                    itemCount: _notes.length,
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                      childAspectRatio: 0.9,
                    ),
                    itemBuilder: (context, i) {
                      final n = _notes[i];
                      final color = noteColorByDeadline(n.deadline); // Warna berdasarkan sisa hari

                      final deadlineText = n.deadline == null
                          ? 'Non-priority'
                          : DateFormat('dd MMM yyyy').format(n.deadline!);

                      return Dismissible(
                        key: ValueKey(n.id),
                        direction: DismissDirection.up, // Swipe ke atas untuk hapus
                        onDismissed: (_) => _deleteNote(n),
                        child: InkWell(
                          onTap: () async {
                            // Edit catatan yang sudah ada
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => NoteFormPage(note: n),
                              ),
                            );
                            if (result == true) _refreshNotes();
                          },
                          child: Card(
                            color: color,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                            child: Padding(
                              padding: const EdgeInsets.all(14),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(n.title, style: const TextStyle(fontWeight: FontWeight.bold), maxLines: 2),
                                  const SizedBox(height: 8),
                                  Expanded(child: Text(n.content, maxLines: 6)),
                                  const SizedBox(height: 6),
                                  Text(deadlineText, style: const TextStyle(fontSize: 11)),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}