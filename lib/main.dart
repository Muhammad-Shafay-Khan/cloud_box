import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

// importing screens
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/file_upload_screen.dart';
import 'screens/notepad_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp( const CloudBox());
}

class CloudBox extends StatelessWidget{
  const CloudBox({super.key});
  @override
  Widget build(BuildContext context){
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Cloud Box',
      // --- ADDED THEME FOR CONSISTENT COLORS ---
      theme: ThemeData(
        // Set the primary color for buttons, app bar, etc.
        primarySwatch: Colors.deepPurple,
        // Set a default background color for the scaffold (screens)
        scaffoldBackgroundColor: Colors.white,
        // Define a color scheme
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      // ------------------------------------------
      initialRoute: '/login', // the starting screen begins here
      routes: {
        '/login': (context) =>  LoginScreen(),
        '/home': (context) =>  HomeScreen(),
        '/upload': (context) =>  FileUploadScreen(),
        '/edit_note': (context) =>  NotepadScreen(),
      },

    );
  }
}