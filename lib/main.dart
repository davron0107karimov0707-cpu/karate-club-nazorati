import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://esyugmlokuyhjpyijhfo.supabase.co';
const String supabaseAnonKey = 'SIZNING_SUPABASE_ANON_KEY';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );
  runApp(const KarateNazoratApp());
}

class KarateNazoratApp extends StatelessWidget {
  const KarateNazoratApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Karate Nazorat',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.red),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Karate Nazorat'),
      ),
      body: const Center(
        child: Text(
          'Karate Nazorat tizimiga xush kelibsiz!',
          style: TextStyle(fontSize: 18),
        ),
      ),
    );
  }
}
