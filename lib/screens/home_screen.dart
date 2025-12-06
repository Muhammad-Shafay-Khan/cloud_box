import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Get the primary color from the app theme (DeepPurple)
    final primaryColor = Theme.of(context).colorScheme.primary;

    return Scaffold(
      appBar: AppBar(
        title: const Text("CloudBox Home"),
        backgroundColor: primaryColor, // Use the primary color for the AppBar
        foregroundColor: Colors.white, // White text/icons on the AppBar
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            // --- 1. Displayed Header ---
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 15),

            // --- 2. Pressable and Colored Action Buttons ---
            // Wrap in a Row to place them side-by-side
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: <Widget>[
                // Upload File Button
                _ActionCard(
                  icon: Icons.upload_file,
                  title: 'Upload File',
                  color: Colors.teal,
                  onTap: () {
                    // Ensures we use the correct route name as defined in main.dart
                    Navigator.pushNamed(context, '/upload');
                  },
                ),

                // Create Note Button
                _ActionCard(
                  icon: Icons.edit_note,
                  title: 'Create Note',
                  color: Colors.orange,
                  onTap: () {
                    // Ensures we use the correct route name as defined in main.dart
                    // Note: Your main.dart used '/edit_note', I'll use that here.
                    Navigator.pushNamed(context, '/edit_note');
                  },
                ),
              ],
            ),

            const SizedBox(height: 30),

            // --- 3. Displayed Content List Header ---
            const Text(
              'Your Recent Documents',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.blueGrey,
              ),
            ),
            const SizedBox(height: 10),

            // --- 4. Pressable and Displayed File List (Placeholder) ---
            // This is where all your saved files/notes will be listed
            Expanded(
              child: ListView(
                children: const <Widget>[
                  _DocumentListItem(
                    icon: Icons.picture_as_pdf,
                    title: 'Annual Report 2024.pdf',
                    subtitle: '2.5 MB - PDF Document',
                    color: Colors.red,
                  ),
                  _DocumentListItem(
                    icon: Icons.text_snippet,
                    title: 'Meeting Notes.txt',
                    subtitle: 'Last edited today',
                    color: Colors.blue,
                  ),
                  _DocumentListItem(
                    icon: Icons.image,
                    title: 'Project Sketch.png',
                    subtitle: 'Image File',
                    color: Colors.green,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Reusable Widget for Action Buttons ---
class _ActionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.icon,
    required this.title,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // GestureDetector makes the card pressable and gives a visual ripple effect
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: MediaQuery.of(context).size.width / 2.5, // About 40% of screen width
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1), // Light background tint
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            Icon(icon, size: 40, color: color), // Colored Icon
            const SizedBox(height: 8),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                // Darker text color
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Reusable Widget for List Items ---
class _DocumentListItem extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  const _DocumentListItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    // ListTile provides a pressable, easy-to-use row layout
    return ListTile(
      onTap: () {
        // TODO: Implement logic to open the selected file/note
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Opening $title...')),
        );
      },
      leading: Icon(icon, color: color, size: 30), // Colored icon on the left
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16), // Displayed arrow
    );
  }
}