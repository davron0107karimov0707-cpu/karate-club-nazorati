import 'dart:convert';
import 'face_service.dart';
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
                            const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HisobotPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.bar_chart),
                  label: const Text('Oylik Hisobot'),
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
                        builder: (context) => const TolovlarPage(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.payments),
                  label: const Text('Oylik To‘lovlar'),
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
  bool _yuklanmoqda = true;
  String? _xato;
  List _barchaSportchilar = [];
  String _qidiruvMatni = '';
  String _tanlanganFiltrBelbog = 'Barchasi';
  Future<void> _yuzniSaqlash(Map<String, dynamic> sportchi) async {
    try {
      final yuzKodi = await FaceService.kameradanYuzKodiOlish();
      if (yuzKodi == null) return;

      await Supabase.instance.client
          .from('karate_club')
          .update({'yuz_kodi': jsonEncode(yuzKodi)})
          .eq('id', sportchi['id']);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${sportchi['ism']}ning yuzi muvaffaqiyatli saqlandi!'),
            backgroundColor: Colors.green,
          ),
        );
        _malumotlarniYuklash();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xatolik: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  final List _belbogTurlari = [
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
    _malumotlarniYuklash();
  }

  Future<void> _malumotlarniYuklash() async {
    setState(() {
      _yuklanmoqda = true;
      _xato = null;
    });
    try {
      final data = await Supabase.instance.client
          .from('karate_club')
          .select()
          .order('id', ascending: false);
      if (!mounted) return;
      setState(() {
        _barchaSportchilar = List.from(data);
        _yuklanmoqda = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _xato = e.toString();
        _yuklanmoqda = false;
      });
    }
  }

  String _asosiySarlavha(Map row) {
    for (final kalit in ['ism_familiya', 'full_name', 'ism', 'name', 'title']) {
      final qiymat = row[kalit];
      if (qiymat != null && qiymat.toString().trim().isNotEmpty) {
        return qiymat.toString();
      }
    }
    return 'Yozuv #${row['id'] ?? ''}';
  }

  String _qoshimchaMalumot(Map row) {
    final qismlar = [];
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

  void _sportchiFormasiOynasi({Map? mavjudSportchi}) {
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
                    DropdownButtonFormField(
                      value: tanlanganBelbog,
                      decoration: const InputDecoration(
                        labelText: 'Belbog‘ rangi',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.sports_martial_arts),
                      ),
                      items: _belbogTurlari.map((belbog) {
                        return DropdownMenuItem(
                          value: belbog.toString(),
                          child: Text(belbog.toString()),
                        );
                      }).toList(),
                      onChanged: (yangi) {
                        if (yangi != null) {
                          setModalState(() => tanlanganBelbog = yangi.toString());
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

                              final malumot = {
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
                                _malumotlarniYuklash();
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

  Future<void> _sportchiniOchirish(Map row) async {
    final ism = _asosiySarlavha(row);

    final tasdiqlandi = await showDialog(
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

      _malumotlarniYuklash();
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
    final filtrlangan = _barchaSportchilar.where((row) {
      final ism = _asosiySarlavha(row).toLowerCase();
      final belbog = (row['belbog'] ?? '').toString();
      final ismMos = ism.contains(_qidiruvMatni.toLowerCase());
      final belbogMos = _tanlanganFiltrBelbog == 'Barchasi' ||
          belbog == _tanlanganFiltrBelbog;
      return ismMos && belbogMos;
    }).toList();

    final filtrTurlari = ['Barchasi', ..._belbogTurlari];

    return Scaffold(
      appBar: AppBar(
        title: Text('Sportchilar (${filtrlangan.length})'),
        actions: [
          IconButton(
            onPressed: _malumotlarniYuklash,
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: TextField(
              onChanged: (qiymat) => setState(() => _qidiruvMatni = qiymat),
              decoration: InputDecoration(
                hintText: 'Ism-familiya bo‘yicha qidirish...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              scrollDirection: Axis.horizontal,
              itemCount: filtrTurlari.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, i) {
                final b = filtrTurlari[i].toString();
                final tanlangan = _tanlanganFiltrBelbog == b;
                return ChoiceChip(
                  label: Text(b),
                  selected: tanlangan,
                  selectedColor: Colors.red.shade700,
                  labelStyle: TextStyle(
                    color: tanlangan ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _tanlanganFiltrBelbog = b),
                );
              },
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: _yuklanmoqda
                ? const Center(child: CircularProgressIndicator())
                : _xato != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Xatolik: $_xato', textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _malumotlarniYuklash,
                                child: const Text('Qayta urinish'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : filtrlangan.isEmpty
                        ? const Center(
                            child: Text('Mos sportchi topilmadi.'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                            itemCount: filtrlangan.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final row = filtrlangan[index];
                              final tavsif = _qoshimchaMalumot(row);

                              return Card(
                                child: ListTile(
                                  onTap: () =>
                                      _sportchiFormasiOynasi(mavjudSportchi: row),
                                  leading: const CircleAvatar(
                                    child: Icon(Icons.sports_martial_arts),
                                  ),
                                  title: Text(
                                    _asosiySarlavha(row),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle:
                                      tavsif.isNotEmpty ? Text(tavsif) : null,
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                                              IconButton(
                          icon: Icon(
                            row['yuz_kodi'] != null &&
                                    row['yuz_kodi'].toString().isNotEmpty
                                ? Icons.face
                                : Icons.add_a_photo,
                            color: row['yuz_kodi'] != null &&
                                    row['yuz_kodi'].toString().isNotEmpty
                                ? Colors.green
                                : Colors.grey,
                          ),
                          tooltip: 'Yuzni saqlash',
                          onPressed: () => _yuzniSaqlash(row),
                        ),
                                      
                                      IconButton(
                                        icon: const Icon(
                                          Icons.edit,
                                          color: Colors.blueGrey,
                                        ),
                                        onPressed: () => _sportchiFormasiOynasi(
                                          mavjudSportchi: row,
                                        ),
                                      ),
                                      IconButton(
                                        icon: Icon(
                                          Icons.delete_outline,
                                          color: Colors.red.shade700,
                                        ),
                                        onPressed: () =>
                                            _sportchiniOchirish(row),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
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

  List _sportchilar = [];
  Map _kunlikDavomat = {};
  Future<void> _kameraOrqaliDavomat() async {
    try {
      final joriyYuz = await FaceService.kameradanYuzKodiOlish();
      if (joriyYuz == null) return;

      final topilgan = FaceService.engMosSportchiniTop(joriyYuz, _sportchilar);

      if (topilgan == null) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Yuz tanilmadi! Avval sportchining yuzini saqlang.'),
              backgroundColor: Colors.orange,
            ),
          );
        }
        return;
      }

      await _holatBelgilash(topilgan, 'Keldi');

      if (mounted) {
        final ism = topilgan['ism_familiya'] ?? topilgan['ism'] ?? 'Sportchi';
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('✅ $ism aniqlandi va "Keldi" belgilandi!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Xatolik: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }
  
  @override
  void initState() {
    super.initState();
    _malumotlarniYuklash();
  }
  Future<void> _barchaniKeldiBelgilash() async {
    for (final sportchi in _sportchilar) {
      await _holatBelgilash(sportchi, 'Keldi');
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Barcha sportchilar "Keldi" deb belgilandi!')),
      );
    }
  }
  
  String _sanaMatni(DateTime dt) {
    final yil = dt.year.toString().padLeft(4, '0');
    final oy = dt.month.toString().padLeft(2, '0');
    final kun = dt.day.toString().padLeft(2, '0');
    return '$yil-$oy-$kun';
  }

  String _chiroyliSana(DateTime dt) {
    final kun = dt.day.toString().padLeft(2, '0');
    final oy = dt.month.toString().padLeft(2, '0');
    return '$kun.$oy.${dt.year}';
  }

    Future<void> _malumotlarniYuklash() async {
    setState(() {
      _yuklanmoqda = true;
      _xato = null;
    });

    try {
      final client = Supabase.instance.client;
      final sanaStr = _sanaMatni(_tanlanganSana);

      final sportchilarData = await client
          .from('karate_club')
          .select()
          .order('ism_familiya', ascending: true);

      final davomatData = await client
          .from('davomat')
          .select()
          .eq('sana', sanaStr);

      final holatXaritasi = {};
      for (final d in davomatData) {
        final sId = d['sportchi_id'];
        if (sId is int) {
          holatXaritasi[sId] = Map.from(d);
        } else if (sId != null) {
          final parsed = int.tryParse(sId.toString());
          if (parsed != null) {
            holatXaritasi[parsed] = Map.from(d);
          }
        }
      }

      if (!mounted) return;
      setState(() {
        _sportchilar = List.from(sportchilarData);
        _kunlikDavomat = holatXaritasi;
        _yuklanmoqda = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _xato = e.toString();
        _yuklanmoqda = false;
      });
    }
  }

  Future<void> _sanaTanlash() async {
    final tanlangan = await showDatePicker(
      context: context,
      initialDate: _tanlanganSana,
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (tanlangan != null && tanlangan != _tanlanganSana) {
      setState(() => _tanlanganSana = tanlangan);
      _malumotlarniYuklash();
    }
  }

  Future<void> _holatBelgilash(Map sportchi, String yangiHolat) async {
    final int sportchiId = sportchi['id'] is int
        ? sportchi['id']
        : int.parse(sportchi['id'].toString());
    final String ism =
        (sportchi['ism_familiya'] ?? 'Sportchi #$sportchiId').toString();
    final String sanaStr = _sanaMatni(_tanlanganSana);
    final mavjudYozuv = _kunlikDavomat[sportchiId];

    setState(() {
      _kunlikDavomat[sportchiId] = {
        if (mavjudYozuv != null) ...mavjudYozuv,
        'sportchi_id': sportchiId,
        'ism_familiya': ism,
        'sana': sanaStr,
        'holat': yangiHolat,
      };
    });

    try {
      final client = Supabase.instance.client;
      if (mavjudYozuv != null && mavjudYozuv['id'] != null) {
        await client
            .from('davomat')
            .update({'holat': yangiHolat, 'ism_familiya': ism})
            .eq('id', mavjudYozuv['id']);
      } else {
        final kiritilgan = await client
            .from('davomat')
            .insert({
              'sportchi_id': sportchiId,
              'ism_familiya': ism,
              'sana': sanaStr,
              'holat': yangiHolat,
            })
            .select()
            .single();
        if (mounted) {
          setState(() {
            _kunlikDavomat[sportchiId] = Map.from(kiritilgan);
          });
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Saqlashda xatolik: $e')),
        );
        _malumotlarniYuklash();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    int kelganlarSoni = 0;
    int kelmaganlarSoni = 0;
    for (final v in _kunlikDavomat.values) {
      if (v['holat'] == 'Keldi') kelganlarSoni++;
      if (v['holat'] == 'Kelmadi') kelmaganlarSoni++;
    }
              
    return Scaffold(
      appBar: AppBar(
        title: const Text('Davomat'),
        actions: [
                    IconButton(
            onPressed: _sportchilar.isEmpty ? null : _kameraOrqaliDavomat,
            icon: const Icon(Icons.face_retouching_natural),
            tooltip: 'Kamera orqali davomat',
          ),
          
                    IconButton(
            onPressed: _sportchilar.isEmpty ? null : _barchaniKeldiBelgilash,
            icon: const Icon(Icons.done_all),
            tooltip: 'Barchani Keldi belgilash',
          ),
          
          IconButton(
            onPressed: _malumotlarniYuklash,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yangilash',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.calendar_today, color: Colors.red.shade700),
                        const SizedBox(width: 10),
                        Text(
                          _chiroyliSana(_tanlanganSana),
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    OutlinedButton.icon(
                      onPressed: _sanaTanlash,
                      icon: const Icon(Icons.edit_calendar, size: 18),
                      label: const Text('Sanani tanlash'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'Jami: ${_sportchilar.length}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      'Keldi: $kelganlarSoni',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    Text(
                      'Kelmadi: $kelmaganlarSoni',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _yuklanmoqda
                ? const Center(child: CircularProgressIndicator())
                : _xato != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Xatolik: $_xato',
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _malumotlarniYuklash,
                                child: const Text('Qayta urinish'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _sportchilar.isEmpty
                        ? const Center(
                            child: Text(
                              'Avval "Sportchilar" bo‘limidan sportchi qo‘shing.',
                            ),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: _sportchilar.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final sportchi = _sportchilar[index];
                              final int sportchiId = sportchi['id'] is int
                                  ? sportchi['id']
                                  : int.parse(sportchi['id'].toString());
                              final String ism =
                                  (sportchi['ism_familiya'] ?? 'Sportchi')
                                      .toString();
                              final String belbog =
                                  (sportchi['belbog'] ?? '').toString();
                              final String? holat =
                                  _kunlikDavomat[sportchiId]?['holat']
                                      ?.toString();

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              ism,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            if (belbog.isNotEmpty)
                                              Text(
                                                'Belbog‘: $belbog',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      ChoiceChip(
                                        label: const Text('Keldi'),
                                        selected: holat == 'Keldi',
                                        selectedColor: Colors.green.shade600,
                                        labelStyle: TextStyle(
                                          color: holat == 'Keldi'
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        onSelected: (_) =>
                                            _holatBelgilash(sportchi, 'Keldi'),
                                      ),
                                      const SizedBox(width: 8),
                                      ChoiceChip(
                                        label: const Text('Kelmadi'),
                                        selected: holat == 'Kelmadi',
                                        selectedColor: Colors.red.shade700,
                                        labelStyle: TextStyle(
                                          color: holat == 'Kelmadi'
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: FontWeight.w600,
                                        ),
                                        onSelected: (_) => _holatBelgilash(
                                            sportchi, 'Kelmadi'),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
class HisobotPage extends StatefulWidget {
  const HisobotPage({super.key});

  @override
  State<HisobotPage> createState() => _HisobotPageState();
}

class _HisobotPageState extends State<HisobotPage> {
  DateTime _tanlanganOy = DateTime(DateTime.now().year, DateTime.now().month);
  bool _yuklanmoqda = true;
  String? _xato;

  List _sportchilar = [];
  List _oylikYozuvlar = [];

  final List _oyNomlari = [
    'Yanvar',
    'Fevral',
    'Mart',
    'Aprel',
    'May',
    'Iyun',
    'Iyul',
    'Avgust',
    'Sentabr',
    'Oktabr',
    'Noyabr',
    'Dekabr',
  ];

  @override
  void initState() {
    super.initState();
    _hisobotniYuklash();
  }

  String _sanaFormat(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  Future<void> _hisobotniYuklash() async {
    setState(() {
      _yuklanmoqda = true;
      _xato = null;
    });

    try {
      final client = Supabase.instance.client;
      final oyBoshi = DateTime(_tanlanganOy.year, _tanlanganOy.month, 1);
      final keyingiOyBoshi =
          DateTime(_tanlanganOy.year, _tanlanganOy.month + 1, 1);

      final sportchilarData = await client
          .from('karate_club')
          .select()
          .order('ism_familiya', ascending: true);

      final davomatData = await client
          .from('davomat')
          .select()
          .gte('sana', _sanaFormat(oyBoshi))
          .lt('sana', _sanaFormat(keyingiOyBoshi));

      if (!mounted) return;
      setState(() {
        _sportchilar = List.from(sportchilarData);
        _oylikYozuvlar = List.from(davomatData);
        _yuklanmoqda = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _xato = e.toString();
        _yuklanmoqda = false;
      });
    }
  }

  void _oyniOzgartirish(int farq) {
    setState(() {
      _tanlanganOy = DateTime(_tanlanganOy.year, _tanlanganOy.month + farq);
    });
    _hisobotniYuklash();
  }

  @override
  Widget build(BuildContext context) {
    final oyNomi = '${_oyNomlari[_tanlanganOy.month - 1]} ${_tanlanganOy.year}';

    final mashgulotKunlari = {};
    for (final y in _oylikYozuvlar) {
      if (y['sana'] != null) {
        mashgulotKunlari[y['sana'].toString()] = true;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Oylik Davomat Hisoboti'),
        actions: [
          IconButton(
            onPressed: _hisobotniYuklash,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yangilash',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _oyniOzgartirish(-1),
                      icon: const Icon(Icons.chevron_left, size: 28),
                      tooltip: 'Oldingi oy',
                    ),
                    Text(
                      oyNomi,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _oyniOzgartirish(1),
                      icon: const Icon(Icons.chevron_right, size: 28),
                      tooltip: 'Keyingi oy',
                    ),
                  ],
                ),
                Text(
                  'O‘tkazilgan mashg‘ulot kunlari: ${mashgulotKunlari.length} kun',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade800,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _yuklanmoqda
                ? const Center(child: CircularProgressIndicator())
                : _xato != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Xatolik: $_xato', textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _hisobotniYuklash,
                                child: const Text('Qayta urinish'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _sportchilar.isEmpty
                        ? const Center(
                            child: Text('Sportchilar ro‘yxati bo‘sh.'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: _sportchilar.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final sportchi = _sportchilar[index];
                              final sId = sportchi['id'].toString();
                              final ism =
                                  (sportchi['ism_familiya'] ?? 'Sportchi')
                                      .toString();
                              final belbog =
                                  (sportchi['belbog'] ?? '').toString();

                              int keldi = 0;
                              int kelmadi = 0;
                              for (final y in _oylikYozuvlar) {
                                if (y['sportchi_id'].toString() == sId) {
                                  if (y['holat'] == 'Keldi') keldi++;
                                  if (y['holat'] == 'Kelmadi') kelmadi++;
                                }
                              }

                              final jami = keldi + kelmadi;
                              final foiz =
                                  jami > 0 ? ((keldi / jami) * 100).round() : 0;

                              Color foizRangi = Colors.grey;
                              if (jami > 0) {
                                if (foiz >= 80) {
                                  foizRangi = Colors.green.shade700;
                                } else if (foiz >= 50) {
                                  foizRangi = Colors.orange.shade800;
                                } else {
                                  foizRangi = Colors.red.shade700;
                                }
                              }

                              return Card(
                                child: Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              ism,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: foizRangi.withOpacity(0.12),
                                              borderRadius:
                                                  BorderRadius.circular(20),
                                            ),
                                            child: Text(
                                              '$foiz%',
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: foizRangi,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (belbog.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          'Belbog‘: $belbog',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                      const SizedBox(height: 10),
                                      LinearProgressIndicator(
                                        value: jami > 0 ? keldi / jami : 0,
                                        backgroundColor: Colors.grey.shade200,
                                        color: foizRangi,
                                        minHeight: 6,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      const SizedBox(height: 8),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            'Keldi: $keldi kun',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.green.shade800,
                                            ),
                                          ),
                                          Text(
                                            'Kelmadi: $kelmadi kun',
                                            style: TextStyle(
                                              fontWeight: FontWeight.w600,
                                              color: Colors.red.shade800,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
class TolovlarPage extends StatefulWidget {
  const TolovlarPage({super.key});

  @override
  State<TolovlarPage> createState() => _TolovlarPageState();
}

class _TolovlarPageState extends State<TolovlarPage> {
  DateTime _tanlanganOy = DateTime(DateTime.now().year, DateTime.now().month);
  bool _yuklanmoqda = true;
  String? _xato;

  List _sportchilar = [];
  Map _oylikTolovlar = {};

  final List _oyNomlari = [
    'Yanvar',
    'Fevral',
    'Mart',
    'Aprel',
    'May',
    'Iyun',
    'Iyul',
    'Avgust',
    'Sentabr',
    'Oktabr',
    'Noyabr',
    'Dekabr',
  ];

  @override
  void initState() {
    super.initState();
    _malumotlarniYuklash();
  }

  String _oyKaliti(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$y-$m';
  }

  String _summaFormat(dynamic son) {
    final s = (son ?? 0).toString();
    final buf = StringBuffer();
    int sanoq = 0;
    for (int i = s.length - 1; i >= 0; i--) {
      buf.write(s[i]);
      sanoq++;
      if (sanoq % 3 == 0 && i != 0) {
        buf.write(' ');
      }
    }
    return buf.toString().split('').reversed.join();
  }

  Future<void> _malumotlarniYuklash() async {
    setState(() {
      _yuklanmoqda = true;
      _xato = null;
    });

    try {
      final client = Supabase.instance.client;
      final oyStr = _oyKaliti(_tanlanganOy);

      final sportchilarData = await client
          .from('karate_club')
          .select()
          .order('ism_familiya', ascending: true);

      final tolovlarData = await client
          .from('tolovlar')
          .select()
          .eq('oy', oyStr);

      final xarita = {};
      for (final t in tolovlarData) {
        final sId = t['sportchi_id'].toString();
        xarita[sId] = Map.from(t);
      }

      if (!mounted) return;
      setState(() {
        _sportchilar = List.from(sportchilarData);
        _oylikTolovlar = xarita;
        _yuklanmoqda = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _xato = e.toString();
        _yuklanmoqda = false;
      });
    }
  }

  void _oyniOzgartirish(int farq) {
    setState(() {
      _tanlanganOy = DateTime(_tanlanganOy.year, _tanlanganOy.month + farq);
    });
    _malumotlarniYuklash();
  }

  Future<void> _tolovOynasi(Map sportchi) async {
    final sIdStr = sportchi['id'].toString();
    final int sId = int.parse(sIdStr);
    final ism = (sportchi['ism_familiya'] ?? 'Sportchi').toString();
    final mavjud = _oylikTolovlar[sIdStr];
    final oyStr = _oyKaliti(_tanlanganOy);
    final oyNomi = '${_oyNomlari[_tanlanganOy.month - 1]} ${_tanlanganOy.year}';

    final summaController = TextEditingController(
      text: mavjud != null ? (mavjud['summa'] ?? '200000').toString() : '200000',
    );

    await showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(ism),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Oy: $oyNomi'),
              const SizedBox(height: 12),
              TextField(
                controller: summaController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'To‘lov summasi (so‘m)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            if (mavjud != null)
              TextButton(
                onPressed: () async {
                  Navigator.pop(dialogContext);
                  try {
                    await Supabase.instance.client
                        .from('tolovlar')
                        .delete()
                        .eq('id', mavjud['id']);
                    _malumotlarniYuklash();
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Xatolik: $e')),
                      );
                    }
                  }
                },
                child: Text(
                  'Bekor qilish',
                  style: TextStyle(color: Colors.red.shade700),
                ),
              ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Yopish'),
            ),
            ElevatedButton(
              onPressed: () async {
                final tozaMatn =
                    summaController.text.replaceAll(RegExp(r'[^0-9]'), '');
                final summa = int.tryParse(tozaMatn) ?? 0;
                Navigator.pop(dialogContext);

                try {
                  final client = Supabase.instance.client;
                  if (mavjud != null) {
                    await client
                        .from('tolovlar')
                        .update({'summa': summa, 'ism_familiya': ism})
                        .eq('id', mavjud['id']);
                  } else {
                    await client.from('tolovlar').insert({
                      'sportchi_id': sId,
                      'ism_familiya': ism,
                      'oy': oyStr,
                      'summa': summa,
                    });
                  }
                  _malumotlarniYuklash();
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Saqlashda xatolik: $e')),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green.shade700,
                foregroundColor: Colors.white,
              ),
              child: const Text('Saqlash'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final oyNomi = '${_oyNomlari[_tanlanganOy.month - 1]} ${_tanlanganOy.year}';

    int tolaganlar = 0;
    int jamiSumma = 0;
    for (final s in _sportchilar) {
      final t = _oylikTolovlar[s['id'].toString()];
      if (t != null) {
        tolaganlar++;
        jamiSumma += int.tryParse((t['summa'] ?? 0).toString()) ?? 0;
      }
    }
    final tolamaganlar = _sportchilar.length - tolaganlar;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Oylik To‘lovlar'),
        actions: [
          IconButton(
            onPressed: _malumotlarniYuklash,
            icon: const Icon(Icons.refresh),
            tooltip: 'Yangilash',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.red.shade50,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.red.shade200),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () => _oyniOzgartirish(-1),
                      icon: const Icon(Icons.chevron_left, size: 28),
                    ),
                    Text(
                      oyNomi,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      onPressed: () => _oyniOzgartirish(1),
                      icon: const Icon(Icons.chevron_right, size: 28),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Text(
                      'To‘ladi: $tolaganlar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.green.shade800,
                      ),
                    ),
                    Text(
                      'Qarzdor: $tolamaganlar',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.red.shade800,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  'Jami tushum: ${_summaFormat(jamiSumma)} so‘m',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _yuklanmoqda
                ? const Center(child: CircularProgressIndicator())
                : _xato != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('Xatolik: $_xato', textAlign: TextAlign.center),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: _malumotlarniYuklash,
                                child: const Text('Qayta urinish'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : _sportchilar.isEmpty
                        ? const Center(
                            child: Text('Sportchilar ro‘yxati bo‘sh.'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                            itemCount: _sportchilar.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final sportchi = _sportchilar[index];
                              final sIdStr = sportchi['id'].toString();
                              final ism =
                                  (sportchi['ism_familiya'] ?? 'Sportchi')
                                      .toString();
                              final belbog =
                                  (sportchi['belbog'] ?? '').toString();
                              final tolov = _oylikTolovlar[sIdStr];
                              final tolagan = tolov != null;

                              return Card(
                                child: ListTile(
                                  onTap: () => _tolovOynasi(sportchi),
                                  leading: CircleAvatar(
                                    backgroundColor: tolagan
                                        ? Colors.green.shade100
                                        : Colors.red.shade100,
                                    child: Icon(
                                      tolagan ? Icons.check : Icons.close,
                                      color: tolagan
                                          ? Colors.green.shade800
                                          : Colors.red.shade800,
                                    ),
                                  ),
                                  title: Text(
                                    ism,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    tolagan
                                        ? 'To‘langan: ${_summaFormat(tolov['summa'])} so‘m'
                                        : (belbog.isNotEmpty
                                            ? 'Belbog‘: $belbog • To‘lanmagan'
                                            : 'To‘lanmagan'),
                                    style: TextStyle(
                                      color: tolagan
                                          ? Colors.green.shade800
                                          : Colors.red.shade700,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  trailing: ElevatedButton(
                                    onPressed: () => _tolovOynasi(sportchi),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: tolagan
                                          ? Colors.green.shade600
                                          : Colors.red.shade700,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Text(tolagan ? 'To‘ladi' : 'To‘lash'),
                                  ),
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
