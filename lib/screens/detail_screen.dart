import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import 'dart:math';

class DetailScreen extends StatefulWidget {
  final Note? note;

  const DetailScreen({super.key, this.note});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  late TextEditingController titleCtrl;
  late TextEditingController contentCtrl;

  @override
  void initState() {
    super.initState();

    titleCtrl =
        TextEditingController(text: widget.note?.title ?? "");
    contentCtrl =
        TextEditingController(text: widget.note?.content ?? "");
  }

  /// =============================
  /// AUTO SAVE (khi back)
  /// =============================
  Future<void> autoSave() async {
    // Không lưu nếu note rỗng
    if (titleCtrl.text.trim().isEmpty &&
        contentCtrl.text.trim().isEmpty) {
      return;
    }

    List<Note> notes = await StorageService.loadNotes();

    Note newNote = Note(
      id: widget.note?.id ??
          Random().nextInt(999999).toString(),
      title: titleCtrl.text,
      content: contentCtrl.text,
      updatedAt: DateTime.now(),
    );

    // nếu là edit thì cập nhật
    notes.removeWhere((n) => n.id == newNote.id);
    notes.add(newNote);

    await StorageService.saveNotes(notes);
  }

  /// =============================
  /// UI
  /// =============================
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        await autoSave(); // ⭐ lưu trước khi thoát
        return true;
      },
      child: Scaffold(
        appBar: AppBar(title:const Text("Ghi chú")),
        body: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              /// TITLE
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  hintText: "Tiêu đề",
                  border: InputBorder.none,
                ),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              /// CONTENT
              Expanded(
                child: TextField(
                  controller: contentCtrl,
                  maxLines: null,
                  expands: true,
                  decoration: const InputDecoration(
                    hintText: "Nội dung...",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}