import 'package:flutter/material.dart';
import 'package:note_app/components/DB/sqlite_database.dart';
import 'package:note_app/components/screen/add_note.dart';
import 'package:note_app/components/screen/update_note.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final SqliteDatabase db = SqliteDatabase();

  Future<List<Map<String, dynamic>>> getNotes() async {
    return await db.getAllNotes();
  }

  void _deleteNote(int id) async {
    await db.deleteNote(id);
    refreshData();
  }

  void refreshData() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('My Notes', style: Theme.of(context).textTheme.titleMedium),
        centerTitle: true,
      ),

      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: getNotes(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          List<Map<String, dynamic>>? notes = snapshot.data;

          if (notes == null || notes.isEmpty) {
            return const Center(
              child: Text('No notes yet!', style: TextStyle(fontSize: 18)),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            itemBuilder: (context, index) {
              final note = notes[index];
              return Card(
                margin: const EdgeInsets.all(8),
                child: ListTile(
                  title: Text(
                    note['title'] ?? '',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  subtitle: Text(
                    note['content'] ?? '',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),

                  trailing: Row(
                    mainAxisSize:
                        MainAxisSize.min, // مهم عشان ما ياخذ كل المساحة
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          // 1️⃣ استدعاء صفحة التعديل
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => UpdateNote(
                                id: note['id'],
                                initialTitle: note['title'],
                                initialContent: note['content'],
                              ),
                            ),
                          );

                          // 2️⃣ إذا حصل تحديث، حدث القائمة
                          if (result != null && result['updated'] == true) {
                            setState(() {}); // refreshData()
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () async {
                          _deleteNote(note['id']);
                          setState(() {});
                        },
                      ),
                    ],
                  ),

                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(note['title']),
                        content: Text(note['content']),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddNote()),
          );
          refreshData();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
