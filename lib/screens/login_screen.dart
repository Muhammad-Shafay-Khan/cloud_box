import 'package:flutter/material.dart';

class LoginScreen extends StatelessWidget {
  // Use const constructor for better performance
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Scaffold provides the basic structure (app bar, body, etc.)
    return Scaffold(
      // The background color is inherited from the MaterialApp theme
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            // Centers widgets vertically on the screen
            mainAxisAlignment: MainAxisAlignment.center,
            // Widgets displayed top-to-bottom
            children: <Widget>[
              // 1. Displayed Text/Title
              const Text(
                'CloudBox Login',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple, // Using a theme color
                ),
              ),
              const SizedBox(height: 40),

              // 2. Email Input Field (Display/Input)
              TextField(
                decoration: InputDecoration(
                  labelText: 'Email',
                  hintText: 'Enter your email',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 20),

              // 3. Password Input Field (Display/Input)
              TextField(
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: 'Enter your password',
                  prefixIcon: const Icon(Icons.lock),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                ),
                obscureText: true, // Hides the input text for security
              ),
              const SizedBox(height: 40),

              // 4. Pressable and Colored Login Button
              SizedBox(
                width: double.infinity, // Makes the button full width
                child: ElevatedButton(
                  // The onPressed function makes the button pressable
                  onPressed: () {
                    // Navigate to the home screen when pressed
                    Navigator.pushNamed(context, '/home');
                    // In a real app, you would add Firebase authentication logic here!
                  },
                  style: ElevatedButton.styleFrom(
                    // Custom Color and Style
                    backgroundColor: Colors.deepPurple, // Main button color
                    foregroundColor: Colors.white, // Text color
                    padding: const EdgeInsets.symmetric(vertical: 15),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10.0),
                    ),
                  ),
                  child: const Text(
                    "Login",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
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