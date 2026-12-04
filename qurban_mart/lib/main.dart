import 'package:flutter/material.dart';

import 'core/supabase_client.dart';
import 'HomePage.dart';
import 'Login.dart'; // Menghubungkan ke file Login.dart

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Qurbanmart App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 235, 235, 235),
        ),
        useMaterial3: true,
        fontFamily: 'Poppins',
      ),
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(), // Menampilkan Splash Screen pertama kali
    );
  }
}
//test

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    // Berpindah ke LoginPage setelah 3 detik
    Future.delayed(const Duration(seconds: 3), () {
      if (!mounted) return;
      final isSignedIn = supabase.auth.currentUser != null;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => isSignedIn ? const HomePage() : const LoginPage(),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Image.asset(
          'Asset/image/QurbanMart.png',
          width: 250,
          fit: BoxFit.contain,
        ),
      ),
    );
  }
}
