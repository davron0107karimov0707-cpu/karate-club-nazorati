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
class SportchilarPage extends StatefulWidget {
  const SportchilarPage({super.key});

  @override
  State<SportchilarPage> createState() => _SportchilarPageState();
}

class _SportchilarPageState extends State<SportchilarPage> {
    late Future<List<dynamic>> _malumotlarFuture;

  @override
  void initState() {
    super.initState();
    _malumotlarFuture = _malumotlarniYuklash();
  }

    Future<List<dynamic>> _malumotlarniYuklash() async {
    final data = await Supabase.instance.client
        .from('karate_club')
        .select();
        return List<dynamic>.from(data);
    }
  void _qaytaYuklash() {
    setState(() {
      _malumotlarFuture = _malumotlarniYuklash();
    });
  }

  String _asosiySarlavha(Map<String, dynamic> row) {
    for (final kalit in ['ism_familiya', 'full_name', 'ism', 'name', 'title']) {
      final qiymat = row[kalit];
      if (qiymat != null && qiymat.toString().trim().isNotEmpty) {
        return qiymat.toString();
      }
    }
    return 'Yozuv #${row['id'] ?? ''}';
  }

  String _qoshimchaMalumot(Map<String, dynamic> row) {
    final qismlar = <String>[];
    for (final entry in row.entries) {
      if (entry.key == 'id' ||
          entry.key == 'created_at' ||
          entry.value == null ||
          entry.value.toString().trim().isEmpty) {
        continue;
      }
      if (['ism_familiya', 'full_name', 'ism', 'name', 'title'].contains(entry.key) &&
          qismlar.isEmpty &&
          entry.value.toString() == _asosiySarlavha(row)) {
        continue;
      }
      qismlar.add('${entry.key}: ${entry.value}');
    }
    return qismlar.join(' • ');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sportchilar'),
        actions: [
          IconButton(
            onPressed: _qaytaYuklash,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yangilash',
          ),
        ],
      ),
        body: FutureBuilder<List<dynamic>>(
        future: _malumotlarFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Xatolik: ${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _qaytaYuklash,
                      child: const Text('Qayta urinish'),
                    ),
                  ],
                ),
              ),
            );
          }

          final yozuvlar = snapshot.data ?? [];
          if (yozuvlar.isEmpty) {
            return const Center(
              child: Text('karate_club jadvalida hozircha ma’lumot yo‘q'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: yozuvlar.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final row = yozuvlar[index];
              final tavsif = _qoshimchaMalumot(row);

              return Card(
                child: ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.sports_martial_arts),
                  ),
                  title: Text(_asosiySarlavha(row)),
                  subtitle: tavsif.isNotEmpty ? Text(tavsif) : null,
                ),
              );
            },
          );
        },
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

