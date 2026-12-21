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
      debugShowCheckedModeBanner: false,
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

  final List<String> _belbogTurlari = [
    'Oq',
    'Sariq',
    'To‘q sariq',
    'Yashil',
    'Ko‘k',
    'Jigarrang',
    'Qora',
  ];

  @override
  void initState() {
    super.initState();
    _malumotlarFuture = _malumotlarniYuklash();
  }

  Future<List<dynamic>> _malumotlarniYuklash() async {
    final data = await Supabase.instance.client
        .from('karate_club')
        .select()
        .order('id', ascending: false);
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
    if (row['belbog'] != null && row['belbog'].toString().trim().isNotEmpty) {
      qismlar.add('Belbog‘: ${row['belbog']}');
    }
    if (row['yosh'] != null) {
      qismlar.add('Yosh: ${row['yosh']}');
    }
    if (row['vazn'] != null) {
      qismlar.add('Vazn: ${row['vazn']} kg');
    }
    return qismlar.join(' • ');
  }

  void _sportchiFormasiOynasi({Map<String, dynamic>? mavjudSportchi}) {
    final tahrirlashRejimi = mavjudSportchi != null;

    final ismController = TextEditingController(
      text: tahrirlashRejimi ? (mavjudSportchi['ism_familiya'] ?? '').toString() : '',
    );
    final yoshController = TextEditingController(
      text: tahrirlashRejimi && mavjudSportchi['yosh'] != null
          ? mavjudSportchi['yosh'].toString()
          : '',
    );
    final vaznController = TextEditingController(
      text: tahrirlashRejimi && mavjudSportchi['vazn'] != null
          ? mavjudSportchi['vazn'].toString()
          : '',
    );

    String tanlanganBelbog = 'Oq';
    if (tahrirlashRejimi && mavjudSportchi['belbog'] != null) {
      final bazadagiBelbog = mavjudSportchi['belbog'].toString();
      if (_belbogTurlari.contains(bazadagiBelbog)) {
        tanlanganBelbog = bazadagiBelbog;
      }
    }

    bool saqlanmoqda = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(context).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      tahrirlashRejimi
                          ? 'Sportchi ma’lumotlarini tahrirlash'
                          : 'Yangi sportchi qo‘shish',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: ismController,
                      textCapitalization: TextCapitalization.words,
                      decoration: const InputDecoration(
                        labelText: 'Ism-familiya',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.person),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: tanlanganBelbog,
                      decoration: const InputDecoration(
                        labelText: 'Belbog‘ rangi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.sports_martial_arts),
                      ),
                      items: _belbogTurlari.map((belbog) {
                        return DropdownMenuItem(
                          value: belbog,
                          child: Text(belbog),
                        );
                      }).toList(),
                      onChanged: (yangi) {
                        if (yangi != null) {
                          setModalState(() => tanlanganBelbog = yangi);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: yoshController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Yoshi',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.cake),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextField(
                            controller: vaznController,
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            decoration: const InputDecoration(
                              labelText: 'Vazni (kg)',
                              border: OutlineInputBorder(),
                              prefixIcon: Icon(Icons.monitor_weight),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    ElevatedButton.icon(
                      onPressed: saqlanmoqda
                          ? null
                          : () async {
                              final ism = ismController.text.trim();
                              final yosh = int.tryParse(yoshController.text.trim());
                              final vazn = double.tryParse(
                                vaznController.text.trim().replaceAll(',', '.'),
                              );

                              if (ism.isEmpty) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text('Iltimos, ism-familiyani kiriting!'),
                                  ),
                                );
                                return;
                              }

                              setModalState(() => saqlanmoqda = true);

                              final malumot = <String, dynamic>{
                                'ism_familiya': ism,
                                'belbog': tanlanganBelbog,
                                'yosh': yosh,
                                'vazn': vazn,
                              };

                              try {
                                if (tahrirlashRejimi) {
                                  await Supabase.instance.client
                                      .from('karate_club')
                                      .update(malumot)
                                      .eq('id', mavjudSportchi['id']);
                                } else {
                                  await Supabase.instance.client
                                      .from('karate_club')
                                      .insert(malumot);
                                }

                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                _qaytaYuklash();
                                if (mounted) {
                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        tahrirlashRejimi
                                            ? 'Ma’lumotlar yangilandi!'
                                            : 'Sportchi muvaffaqiyatli qo‘shildi!',
                                      ),
                                    ),
                                  );
                                }
                              } catch (e) {
                                setModalState(() => saqlanmoqda = false);
                                if (mounted) {
                                  ScaffoldMessenger.of(this.context).showSnackBar(
                                    SnackBar(content: Text('Xatolik: $e')),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                      icon: saqlanmoqda
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.save),
                      label: Text(
                        saqlanmoqda
                            ? 'Saqlanmoqda...'
                            : (tahrirlashRejimi ? 'Yangilash' : 'Saqlash'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _sportchiniOchirish(Map<String, dynamic> row) async {
    final ism = _asosiySarlavha(row);

    final tasdiqlandi = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sportchini o‘chirish'),
          content: Text('«$ism» ni ro‘yxatdan o‘chirmoqchimisiz?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Bekor qilish'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('O‘chirish'),
            ),
          ],
        );
      },
    );

    if (tasdiqlandi != true) return;

    try {
      await Supabase.instance.client
          .from('karate_club')
          .delete()
          .eq('id', row['id']);

      _qaytaYuklash();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('«$ism» o‘chirildi')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('O‘chirishda xatolik: $e')),
        );
      }
    }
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _sportchiFormasiOynasi(),
        backgroundColor: Colors.red.shade700,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Qo‘shish'),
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
              child: Text('Hozircha sportchilar yo‘q. "+" tugmasini bosing.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
            itemCount: yozuvlar.length,
            separatorBuilder: (_, __) => const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final row = yozuvlar[index];
              final tavsif = _qoshimchaMalumot(row);

              return Card(
                child: ListTile(
                  onTap: () => _sportchiFormasiOynasi(mavjudSportchi: row),
                  leading: const CircleAvatar(
                    child: Icon(Icons.sports_martial_arts),
                  ),
                  title: Text(
                    _asosiySarlavha(row),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  subtitle: tavsif.isNotEmpty ? Text(tavsif) : null,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blueGrey),
                        tooltip: 'Tahrirlash',
                        onPressed: () =>
                            _sportchiFormasiOynasi(mavjudSportchi: row),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete_outline, color: Colors.red.shade700),
                        tooltip: 'O‘chirish',
                        onPressed: () => _sportchiniOchirish(row),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class DavomatPage extends StatefulWidget {
  const DavomatPage({super.key});

  @override
  State<DavomatPage> createState() => _DavomatPageState();
}

class _DavomatPageState extends State<DavomatPage> {
  DateTime _tanlanganSana = DateTime.now();
  bool _yuklanmoqda = true;
  String? _xato;

  List> _sportchilar = [];
  Map<int, Map<String, dynamic>> _kunlikDavomat = {};

  @override
  void initState() {
    super.initState();
    _malumotlarniYuklash();
  }

  String _sanaMatni(DateTime dt) {
    final yil = dt.year.toString().padLeft(4, '0');
    final oy = dt.month.to
      
