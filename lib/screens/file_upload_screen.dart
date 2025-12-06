import 'dart:io';
import 'package:flutter/material.dart';
import "package:file_picker/file_picker.dart";
import "package:firebase_storage/firebase_storage.dart";
import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";

class FileUploadScreen extends StatefulWidget {
  const FileUploadScreen({super.key});

  @override
  _FileUploadScreenState createState() => _FileUploadScreenState();
}

class _FileUploadScreenState extends State<FileUploadScreen> {
  File? selectedFile;
  String? fileName;
  bool _isUploading = false; // New state to manage loading

  Future<void> pickPDF() async {
    // Reset status before picking
    setState(() {
      selectedFile = null;
      fileName = null;
    });

    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf'],
    );

    if (result != null) {
      setState(() {
        selectedFile = File(result.files.single.path!);
        fileName = result.files.single.name;
      });
    }
  }

  Future<void> uploadPDF() async {
    if (selectedFile == null || _isUploading) return;

    setState(() {
      _isUploading = true;
    });

    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        throw Exception("User not logged in.");
      }

      // Firebase Storage location
      final storageRef =
      FirebaseStorage.instance.ref().child('users/$uid/files/$fileName');

      // Upload file
      final uploadTask = storageRef.putFile(selectedFile!);

      // Optional: Show upload progress
      // uploadTask.snapshotEvents.listen((TaskSnapshot snapshot) {
      //   print('Upload progress: ${snapshot.bytesTransferred / snapshot.totalBytes}');
      // });

      await uploadTask;

      // Get cloud URL
      final downloadURL = await storageRef.getDownloadURL();

      // Save URL in Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('files')
          .add({
        'name': fileName,
        'url': downloadURL,
        'uploadedAt': Timestamp.now(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("PDF uploaded successfully!"), backgroundColor: Colors.green),
      );

      Navigator.pop(context); // go back

    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Upload Failed: $e"), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isUploading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use the primary color from the theme
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Upload Document"),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // --- 1. Pick File Button (Pressable & Colored) ---
              ElevatedButton.icon(
                onPressed: pickPDF,
                icon: const Icon(Icons.picture_as_pdf, size: 24),
                label: const Text(
                  "Select PDF Document",
                  style: TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.teal, // Distinct color for picking
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // --- 2. Displayed Selected File Info ---
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: selectedFile != null ? Colors.blue.shade50 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: selectedFile != null ? Colors.blue.shade300 : Colors.grey.shade300,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      selectedFile != null ? 'File Ready for Upload' : 'No File Selected',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: selectedFile != null ? Colors.blue.shade800 : Colors.grey.shade600,
                      ),
                    ),
                    const Divider(height: 20, thickness: 1),
                    Row(
                      children: [
                        Icon(
                          Icons.file_copy,
                          color: selectedFile != null ? Colors.blue.shade700 : Colors.grey,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            fileName ?? 'Press "Select Document" above to choose a file.',
                            style: TextStyle(
                              fontSize: 16,
                              fontStyle: selectedFile == null ? FontStyle.italic : FontStyle.normal,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 40),

              // --- 3. Upload Button (Pressable, Colored, and Disabled Logic) ---
              ElevatedButton.icon(
                onPressed: selectedFile != null && !_isUploading ? uploadPDF : null,
                icon: _isUploading
                    ? const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 3,
                  ),
                )
                    : const Icon(Icons.cloud_upload, size: 24),
                label: Text(
                  _isUploading ? "Uploading..." : "Upload to CloudBox",
                  style: const TextStyle(fontSize: 18),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryColor, // Use the main theme color
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 18),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  // Disabled color logic is handled automatically by using onPressed: null
                ),
              ),

              // Helper text for guidance
              const SizedBox(height: 10),
              Text(
                selectedFile == null ? 'Please select a PDF file first.' : '',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.red.shade700, fontStyle: FontStyle.italic),
              ),
            ],
          ),
        ),
      ),
    );
  }
}