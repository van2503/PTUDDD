import 'package:flutter/material.dart';
import '../models/note.dart';
import '../services/storage_service.dart';
import 'detail_screen.dart';
import 'package:intl/intl.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Note> notes = [];
  List<Note> filtered = [];

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    notes = await StorageService.loadNotes();
    filtered = notes;
    setState(() {});
  }

  void search(String text) {
    filtered = notes
        .where((n) =>
            n.title.toLowerCase().contains(text.toLowerCase()))
        .toList();
    setState(() {});
  }

  Future<void> openDetail(Note? note) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailScreen(note: note),
      ),
    );
    loadData();
  }

  void delete(Note note) async {
    notes.remove(note);
    await StorageService.saveNotes(notes);
    loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:
            const Text("Smart Note - Trinh Thi Van - 2351160564"),
      ),

      /// BUTTON THÊM MỚI
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => openDetail(null),
        icon: const Icon(Icons.add),
        label: const Text("Thêm mới"),
      ),

      body: Column(
        children: [
          /// SEARCH BAR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: search,
              decoration: InputDecoration(
                hintText: "Tìm theo tiêu đề...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade200,
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          /// GRID NOTE
          Expanded(
            child: filtered.isEmpty
                ? const Center(
                    child: Text(
                        "Bạn chưa có ghi chú nào, hãy tạo mới nhé!"),
                  )
                : GridView.builder(
                    padding: const EdgeInsets.all(12),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2, // 2 cột
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,

                      // ⭐ QUAN TRỌNG — tránh overflow
                      childAspectRatio: 1.7,
                    ),
                    itemCount: filtered.length,
                    itemBuilder: (_, i) {
                      final note = filtered[i];

                      return Dismissible(
                        key: Key(note.id),
                        background: Container(
                          color: Colors.red,
                          alignment:
                              Alignment.centerRight,
                          padding:
                              const EdgeInsets.only(
                                  right: 20),
                          child: const Icon(
                            Icons.delete,
                            color: Colors.white,
                          ),
                        ),
                        onDismissed: (_) =>
                            delete(note),confirmDismiss: (_) async {
                      bool? ok = await showDialog(
                        context: context,
                        builder: (_) => AlertDialog(
                          title: const Text("Xác nhận"),
                          content: const Text(
                            "Bạn có chắc chắn muốn xóa ghi chú này không?",
                          ),
                          actions: [
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, false),
                              child: const Text("Hủy"),
                            ),
                            TextButton(
                              onPressed: () =>
                                  Navigator.pop(context, true),
                              child: const Text("OK"),
                            ),
                          ],
                        ),
                      );

                      if (ok == true) {
                        delete(note);
                      }

                      return ok ?? false;
                    },

                        /// NOTE CARD
                        child: Card(
                          elevation: 3,
                          shape:
                              RoundedRectangleBorder(
                            borderRadius:
                                BorderRadius.circular(
                                    18),
                          ),
                          child: InkWell(
                            borderRadius:
                                BorderRadius.circular(
                                    18),
                            onTap: () =>
                                openDetail(note),
                            child: Padding(
                              padding:
                                  const EdgeInsets.all(
                                      12),
                              child: Column(
                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,
                                children: [
                                  /// TITLE
                                  Text(
                                    note.title,
                                    maxLines: 1,
                                    overflow:
                                        TextOverflow
                                            .ellipsis,
                                    style:
                                        const TextStyle(
                                      fontSize: 16,
                                      fontWeight:
                                          FontWeight.bold,
                                    ),
                                  ),

                                  const SizedBox(
                                      height: 6),

                                  /// CONTENT
                                  Expanded(
                                    child: Text(
                                      note.content,
                                      maxLines: 3,
                                      overflow:
                                          TextOverflow
                                              .ellipsis,
                                      style: TextStyle(
                                          color: Colors
                                              .grey[700]),
                                    ),
                                  ),

                                  /// DATE
                                  Align(
                                    alignment: Alignment
                                        .bottomRight,
                                    child: Text(
                                      DateFormat(
                                              "dd/MM/yyyy HH:mm")
                                          .format(note
                                              .updatedAt),
                                      style:
                                          const TextStyle(
                                              fontSize:
                                                  12),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}