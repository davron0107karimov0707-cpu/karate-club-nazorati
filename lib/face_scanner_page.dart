import 'dart:async';
import 'dart:io';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'face_service.dart';

class FaceScannerPage extends StatefulWidget {
  /// true bo'lsa — bitta sportchining yuzini saqlash rejimi (yuz kodi qaytaradi)
  /// false bo'lsa — uzluksiz davomat rejimi (sportchilarni birin-ketin taniydi)
  final bool roYxatgaOlishRejimi;
  final String? sportchiIsmi;
  final List sportchilar;
  final Future<void> Function(Map sportchi)? onSportchiTopildi;

  const FaceScannerPage({
    super.key,
    this.roYxatgaOlishRejimi = false,
    this.sportchiIsmi,
    this.sportchilar = const [],
    this.onSportchiTopildi,
  });

  @override
  State<FaceScannerPage> createState() => _FaceScannerPageState();
}

class _FaceScannerPageState extends State<FaceScannerPage> {
  CameraController? _controller;
  List<CameraDescription> _kameralar = [];
  int _tanlanganKameraIndex = 0;
  bool _tayyor = false;
  bool _tekshirilmoqda = false;
  Timer? _skanerTimer;

  String _holatMatni = 'Yuzingizni ramka ichiga tuting...';
  Color _ramkaRangi = Colors.white70;
  final Set<dynamic> _belgilanganIdlar = {};
  DateTime _oxirgiTanishVaqti = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _kameraniIshgaTushirish();
  }

  Future<void> _kameraniIshgaTushirish() async {
    try {
      _kameralar = await availableCameras();
      if (_kameralar.isEmpty) {
        setState(() => _holatMatni = 'Kamera topilmadi');
        return;
      }

      // Old kamerani birinchi bo'lib tanlash (bo'lsa)
      final oldIndex = _kameralar.indexWhere(
        (k) => k.lensDirection == CameraLensDirection.front,
      );
      _tanlanganKameraIndex = oldIndex != -1 ? oldIndex : 0;
      await _kameraTanlash(_tanlanganKameraIndex);
    } catch (e) {
      if (mounted) {
        setState(() => _holatMatni = 'Kamera xatosi: $e');
      }
    }
  }

  Future<void> _kameraTanlash(int index) async {
    _skanerTimer?.cancel();
    await _controller?.dispose();

    final controller = CameraController(
      _kameralar[index],
      ResolutionPreset.medium,
      enableAudio: false,
    );

    await controller.initialize();
    if (!mounted) return;

    setState(() {
      _controller = controller;
      _tayyor = true;
    });

    // Har 900 millisekundda avtomatik yuzni tekshirish
    _skanerTimer = Timer.periodic(
      const Duration(milliseconds: 900),
      (_) => _avtomatikSkanerlash(),
    );
  }

  Future<void> _kameraniAlmashtirish() async {
    if (_kameralar.length < 2) return;
    setState(() => _tayyor = false);
    _tanlanganKameraIndex = (_tanlanganKameraIndex + 1) % _kameralar.length;
    await _kameraTanlash(_tanlanganKameraIndex);
  }

  Future<void> _avtomatikSkanerlash() async {
    if (!_tayyor ||
        _tekshirilmoqda ||
        _controller == null ||
        !_controller!.value.isInitialized) {
      return;
    }

    // Topilgandan keyin 1.5 soniya kutish (qayta-qayta o'qimasligi uchun)
    if (DateTime.now().difference(_oxirgiTanishVaqti).inMilliseconds < 1500) {
      return;
    }

    _tekshirilmoqda = true;
    XFile? rasm;

    try {
      rasm = await _controller!.takePicture();
      final fayl = File(rasm.path);
      final inputImage = InputImage.fromFile(fayl);

      final detector = FaceDetector(
        options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast),
      );
      final yuzlar = await detector.processImage(inputImage);
      await detector.close();

      if (yuzlar.isEmpty) {
        if (mounted && _ramkaRangi != Colors.greenAccent) {
          setState(() {
            _ramkaRangi = Colors.white70;
            _holatMatni = widget.roYxatgaOlishRejimi
                ? '${widget.sportchiIsmi ?? "Sportchi"}: yuzni ramkaga tuting'
                : 'Yuzingizni ramka ichiga tuting...';
          });
        }
        return;
      }

      if (mounted) {
        setState(() {
          _ramkaRangi = Colors.amber;
          _holatMatni = 'Yuz aniqlandi, tekshirilmoqda...';
        });
      }

      // Yuz vektorini ajratish
      final kod = await FaceService.rasmdanYuzKodiOlish(fayl);
      if (kod == null) return;

      // 1-REJIM: Yangi sportchi yuzini saqlash
      if (widget.roYxatgaOlishRejimi) {
        _skanerTimer?.cancel();
        if (mounted) {
          setState(() {
            _ramkaRangi = Colors.greenAccent;
            _holatMatni = '✅ Yuz muvaffaqiyatli olindi!';
          });
          await Future.delayed(const Duration(milliseconds: 500));
          if (mounted) Navigator.pop(context, kod);
        }
        return;
      }

      // 2-REJIM: Jonli davomat — bazadan sportchini topish
      final topilgan = FaceService.engMosSportchiniTop(kod, widget.sportchilar);

      if (topilgan != null) {
        _oxirgiTanishVaqti = DateTime.now();
        final id = topilgan['id'];
        final ism = topilgan['ism_familiya'] ?? topilgan['ism'] ?? 'Sportchi';

        if (!_belgilanganIdlar.contains(id)) {
          _belgilanganIdlar.add(id);
          if (widget.onSportchiTopildi != null) {
            await widget.onSportchiTopildi!(topilgan);
          }
        }

        if (mounted) {
          setState(() {
            _ramkaRangi = Colors.greenAccent;
            _holatMatni = '✅ $ism — Keldi!';
          });
        }
      } else {
        if (mounted) {
          setState(() {
            _ramkaRangi = Colors.orangeAccent;
            _holatMatni = '⚠️ Bazada topilmadi';
          });
        }
      }
    } catch (_) {
      // Kadrlarni o'tkazib yuborish
    } finally {
      if (rasm != null) {
        try {
          await File(rasm.path).delete();
        } catch (_) {}
      }
      _tekshirilmoqda = false;
    }
  }

  @override
  void dispose() {
    _skanerTimer?.cancel();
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
              ? 'Yuzni ro‘yxatga olish'
              : 'Face ID Davomat (${_belgilanganIdlar.length})',
        ),
        actions: [
          if (_kameralar.length > 1)
            IconButton(
              onPressed: _kameraniAlmashtirish,
              icon: const Icon(Icons.cameraswitch),
              tooltip: 'Kamerani almashtirish',
            ),
        ],
      ),
      body: !_tayyor || _controller == null
          ? const Center(
              child: CircularProgressIndicator(color: Colors.greenAccent),
            )
          : Stack(
              fit: StackFit.expand,
              children: [
                CameraPreview(_controller!),
                // Face ID oval ramkasi
                Center(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    width: 260,
                    height: 330,
                    decoration: BoxDecoration(
                      border: Border.all(color: _ramkaRangi, width: 4),
                      borderRadius: BorderRadius.circular(160),
                    ),
                  ),
                ),
                // Pastki holat paneli
                Positioned(
                  left: 20,
                  right: 20,
                  bottom: 36,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: _ramkaRangi, width: 1.5),
                    ),
                    child: Text(
                      _holatMatni,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: _ramkaRangi,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
