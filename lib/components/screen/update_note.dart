import 'package:flutter/material.dart';
import 'package:note_app/components/Widgets/text_field.dart';
import 'package:note_app/components/DB/sqlite_database.dart';

class UpdateNote extends StatefulWidget {
  final int id;
  final String initialTitle;
  final String initialContent;

  const UpdateNote({
    super.key,
    required this.id,
    required this.initialTitle,
    required this.initialContent,
  });

  @override
  State<UpdateNote> createState() => _UpdateNoteState();
}

class _UpdateNoteState extends State<UpdateNote> {
  late TextEditingController titleController;
  late TextEditingController contentController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.initialTitle);
    contentController = TextEditingController(text: widget.initialContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 60),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text('Update Note', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 50),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: customTextField(
                controller: titleController,
                hintText: 'Title',
              ),
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: customTextField(
                controller: contentController,
                hintText: 'Content',
                isMultiline: true,
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.amber,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 15,
                ),
              ),
              onPressed: _isSaving ? null : () => updateNote(),
              child: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> updateNote() async {
    final title = titleController.text.trim();
    final content = contentController.text.trim();

    if (title.isEmpty && content.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a title or content')),
      );
      return;
    }

    setState(() => _isSaving = true);

    final updatedNote = {
      'title': title,
      'content': content,
      'date': DateTime.now().toIso8601String(),
    };

    try {
      final db = SqliteDatabase();
      await db.updateNote(widget.id, updatedNote); // 🔹 تحديث الملاحظة

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Note updated')));
        Navigator.of(context).pop({'updated': true, 'id': widget.id});
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error updating note: $e')));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}
