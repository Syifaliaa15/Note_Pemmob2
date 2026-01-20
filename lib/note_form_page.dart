import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'note.dart';
import 'note_db.dart';
import 'firebase/firestore_service.dart';
import 'firebase/notif_service.dart';

class NoteFormPage extends StatefulWidget {
  final Note? note;
  const NoteFormPage({super.key, this.note});

  @override
  State<NoteFormPage> createState() => _NoteFormPageState();
}

class _NoteFormPageState extends State<NoteFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleC = TextEditingController();
  final _contentC = TextEditingController();

  DateTime? _deadline;

  bool get _isEdit => widget.note != null;

  @override
  void initState() {
    super.initState();
    // Jika mode edit, isi form dengan data yang sudah ada
    if (_isEdit) {
      _titleC.text = widget.note!.title;
      _contentC.text = widget.note!.content;
      _deadline = widget.note!.deadline;
    }
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 5),
    );

    if (picked != null) {
      setState(() => _deadline = picked);
    }
  }

  /// Fungsi Utama: Simpan ke 3 Tempat Sekaligus
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final title = _titleC.text.trim();
    final content = _contentC.text.trim();
    final now = DateTime.now();

    // 1. Simpan ke Database Lokal (SQLite)
    final note = Note(
      id: widget.note?.id,
      title: title,
      content: content,
      createdAt: widget.note?.createdAt ?? now,
      deadline: _deadline,
    );

    int localId;
    if (_isEdit) {
      await NoteDb.instance.update(note);
      localId = note.id!;
    } else {
      localId = await NoteDb.instance.create(note);
    }

    // 2. Sinkronisasi ke Firestore (Cloud)
    // Menggunakan ID lokal sebagai ID dokumen Firestore agar sinkron
    final noteIdStr = localId.toString();
    await FirestoreService.instance.upsertDeadline(
      uid: user.uid,
      noteId: noteIdStr,
      title: title,
      deadline: _deadline,
    );

    // 3. Jadwalkan Notifikasi
    if (_deadline != null) {
      await NotifService.instance.scheduleForNote(
        noteId: noteIdStr,
        title: title,
        deadlineDateOnly: _deadline,
      );
    } else {
      // Batalkan jika deadline dihapus
      await NotifService.instance.cancelForNote(noteIdStr);
    }

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deadlineText = _deadline == null
        ? 'Tanpa deadline (Non-priority)'
        : DateFormat('dd MMM yyyy').format(_deadline!);

    final previewColor = noteColorByDeadline(_deadline);

    return Scaffold(
      appBar: AppBar(title: Text(_isEdit ? 'Edit Note' : 'Tambah Note')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // Preview Warna Otomatis
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: previewColor,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Preview warna (berdasarkan deadline)',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _titleC,
                decoration: const InputDecoration(labelText: 'Judul', border: OutlineInputBorder()),
                validator: (v) => (v == null || v.isEmpty) ? 'Judul wajib' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _contentC,
                decoration: const InputDecoration(labelText: 'Isi', border: OutlineInputBorder()),
                minLines: 4,
                maxLines: 8,
              ),
              const SizedBox(height: 16),
              Text('Deadline: $deadlineText'),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(onPressed: _pickDeadline, child: const Text('Pilih Deadline')),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _deadline == null ? null : () => setState(() => _deadline = null),
                      child: const Text('Hapus'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _save,
                style: ElevatedButton.styleFrom(minimumSize: const Size.fromHeight(50)),
                child: const Text('Simpan'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}