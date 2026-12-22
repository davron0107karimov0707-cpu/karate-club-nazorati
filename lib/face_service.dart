import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class YuzKadrNatija {
  final List<double> kod;
  final double yaw; // O'ng (-) / Chap (+) burilish burchagi
  final double pitch; // Tepa (+) / Past (-) burilish burchagi

  YuzKadrNatija({
    required this.kod,
    required this.yaw,
    required this.pitch,
  });
}

class FaceService {
  static Interpreter? _interpreter;
  static final ImagePicker _picker = ImagePicker();

  static Future<void> initModel() async {
    _interpreter ??= await Interpreter.fromAsset('assets/mobilefacenet.tflite');
  }

  /// Jonli kamera kadrlaridan yuz kodini olish (Davomat uchun)
  static Future<List<double>?> rasmdanYuzKodiOlish(File rasmFayli) async {
    final natija = await rasmdanYuzBurchagiVaKodi(rasmFayli);
    return natija?.kod;
  }

  /// Kadrdan yuzning ham 192 talik kodini, ham bosh burilish burchaklarini olish
  static Future<YuzKadrNatija?> rasmdanYuzBurchagiVaKodi(File rasmFayli) async {
    await initModel();

    final inputImage = InputImage.fromFile(rasmFayli);
    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        enableTracking: false,
      ),
    );

    final faces = await faceDetector.processImage(inputImage);
    await faceDetector.close();

    if (faces.isEmpty) return null;

    final face = faces.first;
    final yaw = face.headEulerAngleY ?? 0.0;
    final pitch = face.headEulerAngleX ?? 0.0;

    final bytes = await rasmFayli.readAsBytes();
    final fullImage = img.decodeImage(bytes);
    if (fullImage == null) return null;

    final rect = face.boundingBox;
    final x = rect.left.toInt().clamp(0, fullImage.width - 1);
    final y = rect.top.toInt().clamp(0, fullImage.height - 1);
    final w = rect.width.toInt().clamp(1, fullImage.width - x);
    final h = rect.height.toInt().clamp(1, fullImage.height - y);

    final cropped = img.copyCrop(fullImage, x: x, y: y, width: w, height: h);
    final resized = img.copyResize(cropped, width: 112, height: 112);

    final input = List.generate(
      1,
      (_) => List.generate(
        112,
        (py) => List.generate(112, (px) {
          final pixel = resized.getPixel(px, py);
          return [
            (pixel.r - 127.5) / 128.0,
            (pixel.g - 127.5) / 128.0,
            (pixel.b - 127.5) / 128.0,
          ];
        }),
      ),
    );

    final output = List.generate(1, (_) => List.filled(192, 0.0));
    _interpreter!.run(input, output);

    final raw = List<double>.from(output[0]);
    return YuzKadrNatija(
      kod: _normalize(raw),
      yaw: yaw,
      pitch: pitch,
    );
  }

  /// 5 ta burchakdan olingan yuz kodlarini bitta aniq 3D yuz kodiga birlashtirish
  static List<double> ortachaYuzKodi(List<List<double>> kodlar) {
    if (kodlar.isEmpty) return [];
    final uzunlik = kodlar.first.length;
    final jami = List<double>.filled(uzunlik, 0.0);

    for (final k in kodlar) {
      for (int i = 0; i < uzunlik && i < k.length; i++) {
        jami[i] += k[i];
      }
    }

    final ortacha = jami.map((v) => v / kodlar.length).toList();
    return _normalize(ortacha);
  }

  /// Eski usul (zaxira uchun)
  static Future<List<double>?> kameradanYuzKodiOlish() async {
    await initModel();

    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
    );
    if (photo == null) return null;

    final natija = await rasmdanYuzBurchagiVaKodi(File(photo.path));
    if (natija == null) {
      throw Exception('Rasmda yuz aniqlanmadi! Yuzingizni kameraga to‘g‘ri tuting.');
    }
    return natija.kod;
  }

  static List<double> _normalize(List<double> vector) {
    double sum = 0.0;
    for (final v in vector) {
      sum += v * v;
    }
    final norm = sqrt(sum);
    if (norm == 0) return vector;
    return vector.map((v) => v / norm).toList();
  }

  /// Ikki yuz kodi orasidagi farqni hisoblash (Evklid masofasi)
  static double masofaHisobla(List<double> e1, List<double> e2) {
    double sum = 0.0;
    for (int i = 0; i < e1.length && i < e2.length; i++) {
      final diff = e1[i] - e2[i];
      sum += diff * diff;
    }
    return sqrt(sum);
  }

  /// Bazadagi sportchilar orasidan eng mosini topish
  static Map<String, dynamic>? engMosSportchiniTop(
    List<double> joriyYuz,
    List sportchilar,
  ) {
    Map<String, dynamic>? topilgan;
    double engKichikMasofa = 0.78; // Aniq tanish chegarasi

    for (final s in sportchilar) {
      final raw = s['yuz_kodi'];
      if (raw == null || raw.toString().isEmpty) continue;

      try {
        final List<dynamic> decoded = jsonDecode(raw.toString());
        final saqlanganYuz = decoded.map((e) => (e as num).toDouble()).toList();
        final masofa = masofaHisobla(joriyYuz, saqlanganYuz);

        if (masofa < engKichikMasofa) {
          engKichikMasofa = masofa;
          topilgan = Map<String, dynamic>.from(s);
        }
      } catch (_) {}
    }
    return topilgan;
  }
}
