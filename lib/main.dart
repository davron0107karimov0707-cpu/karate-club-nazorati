import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const String supabaseUrl = 'https://esyugmlokuyhjpyijhfo.supabase.co';
const String supabaseAnonKey = 'sb_publishable_FgT8qYuENO8DXX8NUSDTOg_cW2UGZpd';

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
      title: 'Yangi Oʻzbekiston Karate Clubi',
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
        title: const Text('Yangi Oʻzbekiston Karate Clubi'),
      ),
                  body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 136,
                height: 136,
                decoration: BoxDecoration(
                  color: const Color(0xFFB71C1C),
                  shape: BoxShape.circle,
                  boxShadow: [
                  BoxShadow(
                      color: Colors.black26,
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                  child: ClipOval(
                  child: Image.asset(
                    'IMG_20261203_064202_899.jpg',
                    width: 136,
                    height: 136,
                    fit: BoxFit.cover,
                  ),
                ),
                
              ),
              const SizedBox(height: 28),
              const Text(
                'Yangi O‘zbekiston Karate Clubiga Xush kelibsiz!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E1E1E),
                ),
              ),               
              const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const SportchilarPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.groups),
                    label: const Text('Sportchilar'),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const DavomatPage(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.fact_check),
                    label: const Text('Davomat'),
                  ),
                ),
              
            ],
          ),
        ),
      ),
    );
  }
}
class SportchilarPage extends StatelessWidget {
  const SportchilarPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sportchilar')),
      body: const Center(
        child: Text('Sportchilar ro‘yxati shu yerda ko‘rinadi'),
      ),
    );
  }
}

class DavomatPage extends StatelessWidget {
  const DavomatPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Davomat')),
      body: const Center(
        child: Text('Davomat nazorati shu yerda bo‘ladi'),
      ),
    );
  }
}

