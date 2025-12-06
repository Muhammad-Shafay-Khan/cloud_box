import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotepadScreen extends StatefulWidget {
  const NotepadScreen({super.key});

  @override
  _NotepadScreenState createState() => _NotepadScreenState();
}

class _NotepadScreenState extends State<NotepadScreen> {
  final TextEditingController titleController = TextEditingController();
  final TextEditingController contentController = TextEditingController();
  bool _isSaving = false; // New state for showing a loading indicator

  @override
  void dispose() {
    titleController.dispose();
    contentController.dispose();
    super.dispose();
  }

  Future<void> saveNote() async {
    // Prevent multiple saves or saving when empty
    if (_isSaving || titleController.text.isEmpty || contentController.text.isEmpty) {
      if (!mounted) return;
      if (titleController.text.isEmpty || contentController.text.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Title and Content cannot be empty."), backgroundColor: Colors.orange),
        );
      }
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) throw Exception("User not logged in.");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('notes')
          .add({
        'title': titleController.text,
        'content': contentController.text,
        'timestamp': Timestamp.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Note saved successfully!"), backgroundColor: Colors.green),
      );

      Navigator.pop(context); // go back

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving note: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use the primary color from the theme
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      // The background color is inherited from the MaterialApp theme
      appBar: AppBar(
        title: const Text("Create New Note"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // --- 1. Title Field (Displayed Input) ---
            TextField(
              controller: titleController,
              autofocus: true, // Focus here when the screen opens
              decoration: InputDecoration(
                labelText: "Title",
                hintText: "Enter the note title...",
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(10)),
                ),
                focusedBorder: OutlineInputBorder( // Highlight when active
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  borderSide: BorderSide(color: primaryColor, width: 2),
                ),
                labelStyle: TextStyle(color: primaryColor),
              ),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 16),

            // --- 2. Content Field (Displayed Input) ---
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(10)),
                  border: Border.all(color: Colors.grey.shade400),
                ),
                child: TextField(
                  controller: contentController,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top, // Start text at the top
                  keyboardType: TextInputType.multiline,
                  decoration: const InputDecoration(
                    labelText: "Write your note here...",
                    hintText: "Start typing...",
                    border: InputBorder.none, // Remove default border
                    contentPadding: EdgeInsets.all(12),
                  ),
                  style: const TextStyle(fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // --- 3. Save Button (Pressable & Colored) ---
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                // Button is pressable only when not saving
                onPressed: _isSaving ? null : saveNote,
                icon: _isSaving
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
                    : const Icon(Icons.save),
                label: Text(
                  _isSaving ? "Saving..." : "Save Note to Cloud",
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green.shade600, // Use a distinct green color
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
              ),
            )
          ],
        ),
      ),
    );
  }
}