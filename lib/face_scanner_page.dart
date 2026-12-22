import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'face_service.dart';

class FaceScannerPage extends StatefulWidget {
  final bool roYxatgaOlishRejimi;
  final String? sportchiIsmi;
  final List? sportchilar;
  final Future<void> Function(Map<String, dynamic> sportchi)? onSportchiTopildi;

  const FaceScannerPage({
    super.key,
    required this.roYxatgaOlishRejimi,
    this.sportchiIsmi,
    this.sportchilar,
    this.onSportchiTopildi,
  });

  @override
  State<FaceScannerPage> createState() => _FaceScannerPageState();
}

class _FaceScannerPageState extends State<FaceScannerPage> {
  static const MethodChannel _ttsChannel = MethodChannel('karate_nazorat/tts');

  CameraController? _controller;
  Timer? _scanTimer;
  bool _kameraTayyor = false;
  bool _ishlamoqda = false;
  String? _xato;

  // 5 bosqichli 3D Face ID uchun o'zgaruvchilar
  final List<List<double>> _yigilganKodlar = [];
  int _joriyBosqich = 0; // 0: To'g'ri, 1: O'ng, 2: Chap, 3: Tepa, 4: Past

  static const List> _bosqichlar = [
    {'nomi': '1/5: Kameraga TO‘G‘RI qarang', 'icon': Icons.face},
    {'nomi': '2/5: Boshni O‘NGGA buring', 'icon': Icons.arrow_forward},
    {'nomi': '3/5: Boshni CHAPGA buring', 'icon': Icons.arrow_back},
    {'nomi': '4/5: Boshni TEPAGA ko‘taring', 'icon': Icons.arrow_upward},
    {'nomi': '5/5: Boshni PASTGA eging', 'icon': Icons.arrow_downward},
  ];

  // Davomat rejimi uchun o'zgaruvchilar
  String _holatMatni = 'Yuzingizni oval ichiga joylashtiring';
  Color _ramkaRangi = Colors.cyanAccent;
  final Map<dynamic, DateTime> _oxirgiBelgilangan = {};
  String? _oxirgiTanilganIsm;

  @override
  void initState() {
    super.initState();
    _kameraniIshgaTushirish();
  }

  Future<void> _ovozChiqar(String matn) async {
    try {
      await _ttsChannel.invokeMethod('speak', {'text': matn});
    } catch (_) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  Future<void> _kameraniIshgaTushirish() async {
    try {
      final kameralar = await availableCameras();
      if (kameralar.isEmpty) {
        setState(() => _xato = 'Kamera topilmadi');
        return;
      }

      final kamera = kameralar.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => kameralar.first,
      );

      _controller = CameraController(
        kamera,
        ResolutionPreset.medium,
        enableAudio: false,
      );

      await _controller!.initialize();
      if (!mounted) return;

      setState(() {
        _kameraTayyor = true;
        if (widget.roYxatgaOlishRejimi) {
          _holatMatni = _bosqichlar[0]['nomi'];
        }
      });

      _skanerlashniBoshlash();
    } catch (e) {
      if (mounted) {
        setState(() => _xato = 'Kamera xatosi: $e');
      }
    }
  }

  void _skanerlashniBoshlash() {
    _scanTimer = Timer.periodic(const Duration(milliseconds: 850), (_) {
      _kadrniTekshirish(qoldaBosildi: false);
    });
  }

  bool _burchakMosmi(int bosqich, double yaw, double pitch) {
    switch (bosqich) {
      case 0: // To'g'ri
        return yaw.abs() <= 14 && pitch.abs() <= 14;
      case 1: // O'ng (old kamerada foydalanuvchi o'ngga burilganda yaw < -12 yoki > 12 bo'lishi mumkin, shuning uchun yon burilishni tekshiramiz)
        return yaw <= -12 || yaw >= 12;
      case 2: // Chap
        return yaw >= 12 || yaw <= -12;
      case 3: // Tepa
        return pitch >= 10;
      case 4: // Past
        return pitch <= -10;
      default:
        return true;
    }
  }

  Future<void> _kadrniTekshirish({required bool qoldaBosildi}) async {
    if (!_kameraTayyor || _controller == null || !_controller!.value.isInitialized) return;
    if (_ishlamoqda || !mounted) return;

    _ishlamoqda = true;
    XFile? rasm;

    try {
      rasm = await _controller!.takePicture();
      final fayl = File(rasm.path);

      if (widget.roYxatgaOlishRejimi) {
        final natija = await FaceService.rasmdanYuzBurchagiVaKodi(fayl);
        if (!mounted) return;

        if (natija == null) {
          setState(() {
            _ramkaRangi = Colors.orangeAccent;
            if (qoldaBosildi) {
              _holatMatni = 'Yuz aniqlanmadi! Oval ichiga qarang';
            }
          });
          return;
        }

        final mosBurchak = qoldaBosildi || _burchakMosmi(_joriyBosqich, natija.yaw, natija.pitch);

        if (mosBurchak) {
          _yigilganKodlar.add(natija.kod);
          HapticFeedback.mediumImpact();

          if (_joriyBosqich < _bosqichlar.length - 1) {
            setState(() {
              _joriyBosqich++;
              _ramkaRangi = Colors.greenAccent;
              _holatMatni = _bosqichlar[_joriyBosqich]['nomi'];
            });
          } else {
            // Barcha 5 ta burchak yig'ildi!
            _scanTimer?.cancel();
            setState(() {
              _ramkaRangi = Colors.greenAccent;
              _holatMatni = 'Yuz 3D formatda saqlandi!';
            });

            final yakuniyKod = FaceService.ortachaYuzKodi(_yigilganKodlar);
            await Future.delayed(const Duration(milliseconds: 400));
            if (mounted) Navigator.pop(context, yakuniyKod);
          }
        } else {
          setState(() {
            _ramkaRangi = Colors.amberAccent;
            _holatMatni = _bosqichlar[_joriyBosqich]['nomi'];
          });
        }
      } else {
        // DAVOMAT REJIMI (Tugmasiz jonli Face ID + "Keldi" ovozi)
        final yuzKodi = await FaceService.rasmdanYuzKodiOlish(fayl);
        if (!mounted) return;

        if (yuzKodi == null) {
          setState(() {
            _ramkaRangi = Colors.cyanAccent;
            _holatMatni = 'Yuzingizni oval ichiga joylashtiring';
          });
          return;
        }

        final topilgan = FaceService.engMosSportchiniTop(
          yuzKodi,
          widget.sportchilar ?? [],
        );

        if (topilgan == null) {
          setState(() {
            _ramkaRangi = Colors.orangeAccent;
            _holatMatni = 'Yuz tanilmadi! Qayta urinib ko‘ring';
          });
        } else {
          final id = topilgan['id'];
          final ism = (topilgan['ism_familiya'] ?? topilgan['ism'] ?? 'Sportchi').toString();
          final hozir = DateTime.now();
          final oxirgiVaqt = _oxirgiBelgilangan[id];

          setState(() {
            _ramkaRangi = Colors.greenAccent;
            _oxirgiTanilganIsm = ism;
            _holatMatni = '✅ $ism — Keldi!';
          });

          if (oxirgiVaqt == null || hozir.difference(oxirgiVaqt).inSeconds > 15) {
            _oxirgiBelgilangan[id] = hozir;
            HapticFeedback.heavyImpact();
            _ovozChiqar('$ism, keldi');
            if (widget.onSportchiTopildi != null) {
              await widget.onSportchiTopildi!(topilgan);
            }
          }
        }
      }
    } catch (_) {
      // Kadr o'tkazib yuborildi
    } finally {
      if (rasm != null) {
        try {
          await File(rasm.path).delete();
        } catch (_) {}
      }
      _ishlamoqda = false;
    }
  }

  @override
  void dispose() {
    _scanTimer?.cancel();
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: Text(
          widget.roYxatgaOlishRejimi
              ? '3D Face ID: ${widget.sportchiIsmi ?? ''}'
              : 'Jonli Face ID Davomat',
        ),
      ),
      body: _xato != null
          ? Center(
              child: Text(
                _xato!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 16),
              ),
            )
          : !_kameraTayyor
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.cyanAccent),
                )
              : Stack(
                  fit: StackFit.expand,
                  children: [
                    CameraPreview(_controller!),
                    CustomPaint(
                      painter: _FaceOverlayPainter(ramkaRangi: _ramkaRangi),
                    ),
                    // 5 bosqichli progress indikatori (faqat ro'yxatga olishda)
                    if (widget.roYxatgaOlishRejimi)
                      Positioned(
                        top: 24,
                        left: 24,
                        right: 24,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(5, (index) {
                            final bajarildi = index < _yigilganKodlar.length;
                            final joriy = index == _joriyBosqich;
                            return Container(
                              margin: const EdgeInsets.symmetric(horizontal: 5),
                              width: joriy ? 42 : 30,
                              height: 8,
                              decoration: BoxDecoration(
                                color: bajarildi
                                    ? Colors.greenAccent
                                    : (joriy ? Colors.cyanAccent : Colors.white30),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            );
                          }),
                        ),
                      ),
                    Positioned(
                      bottom: 32,
                      left: 20,
                      right: 20,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_oxirgiTanilganIsm != null && !widget.roYxatgaOlishRejimi)
                            Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.green.shade700.withOpacity(0.92),
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: Text(
                                '🔊 $_oxirgiTanilganIsm — Keldi!',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 14,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.75),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: _ramkaRangi, width: 1.5),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                if (widget.roYxatgaOlishRejimi) ...[
                                  Icon(
                                    _bosqichlar[_joriyBosqich]['icon'] as IconData,
                                    color: _ramkaRangi,
                                    size: 26,
                                  ),
                                  const SizedBox(width: 10),
                                ],
                                Flexible(
                                  child: Text(
                                    _holatMatni,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Sportchi qo'shishda tugmani bosib rasmga olish tugmasi
                          if (widget.roYxatgaOlishRejimi) ...[
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 52,
                              child: ElevatedButton.icon(
                                onPressed: () => _kadrniTekshirish(qoldaBosildi: true),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.cyanAccent.shade700,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                icon: const Icon(Icons.camera_alt, size: 24),
                                label: Text(
                                  'Rasmga olish (${_yigilganKodlar.length + 1}/5)',
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _FaceOverlayPainter extends CustomPainter {
  final Color ramkaRangi;
  _FaceOverlayPainter({required this.ramkaRangi});

  @override
  void paint(Canvas canvas, Size size) {
    final overlayPaint = Paint()..color = Colors.black.withOpacity(0.55);
    final ovalRect = Rect.fromCenter(
      center: Offset(size.width / 2, size.height * 0.40),
      width: size.width * 0.68,
      height: size.height * 0.40,
    );

    final backgroundPath = Path()
      ..addRect(Rect.fromLTWH(0, 0, size.width, size.height));
    final ovalPath = Path()..addOval(ovalRect);
    final combinedPath = Path.combine(
      PathOperation.difference,
      backgroundPath,
      ovalPath,
    );

    canvas.drawPath(combinedPath, overlayPaint);

    final borderPaint = Paint()
      ..color = ramkaRangi
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4.0;

    canvas.drawOval(ovalRect, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _FaceOverlayPainter oldDelegate) {
    return oldDelegate.ramkaRangi != ramkaRangi;
  }
}
