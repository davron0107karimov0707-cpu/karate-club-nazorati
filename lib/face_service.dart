import 'dart:convert';
import 'dart:io';
import 'dart:math';
import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:tflite_flutter/tflite_flutter.dart';

class FaceService {
  static Interpreter? _interpreter;
  static final ImagePicker _picker = ImagePicker();

  static Future<void> initModel() async {
    _interpreter ??= await Interpreter.fromAsset('assets/mobilefacenet.tflite');
  }
  /// Jonli kamera kadrlaridan (File) to'g'ridan-to'g'ri yuz kodini olish
  static Future<List<double>?> rasmdanYuzKodiOlish(File rasmFayli) async {
    await initModel();

    final inputImage = InputImage.fromFile(rasmFayli);
    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(performanceMode: FaceDetectorMode.fast),
    );

    final faces = await faceDetector.processImage(inputImage);
    await faceDetector.close();

    if (faces.isEmpty) return null;

    final bytes = await rasmFayli.readAsBytes();
    final fullImage = img.decodeImage(bytes);
    if (fullImage == null) return null;

    final rect = faces.first.boundingBox;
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
    final norm = sqrt(raw.fold<double>(0.0, (sum, v) => sum + v * v));
    if (norm == 0) return raw;
    return raw.map((v) => v / norm).toList();
  }
  
  /// Kameradan rasm olib, yuzning 192 ta raqamli vektor kodini qaytaradi
  static Future<List<double>?> kameradanYuzKodiOlish() async {
    await initModel();

    final XFile? photo = await _picker.pickImage(
      source: ImageSource.camera,
      preferredCameraDevice: CameraDevice.front,
      imageQuality: 85,
    );
    if (photo == null) return null;

    final inputImage = InputImage.fromFilePath(photo.path);
    final faceDetector = FaceDetector(
      options: FaceDetectorOptions(performanceMode: FaceDetectorMode.accurate),
    );

    final faces = await faceDetector.processImage(inputImage);
    await faceDetector.close();

    if (faces.isEmpty) {
      throw Exception('Rasmda yuz aniqlanmadi. Yuzingizni kameraga aniq tuting.');
    }

    final bytes = await File(photo.path).readAsBytes();
    final fullImage = img.decodeImage(bytes);
    if (fullImage == null) return null;

    final rect = faces.first.boundingBox;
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

    return _normalize(output[0]);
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

  /// Ikki yuz kodi orasidagi farqni hisoblaydi (0.85 dan kichik bo'lsa — bir xil odam)
  static double masofaHisobla(List<double> e1, List<double> e2) {
    double sum = 0.0;
    for (int i = 0; i < e1.length && i < e2.length; i++) {
      final diff = e1[i] - e2[i];
      sum += diff * diff;
    }
    return sqrt(sum);
  }

  /// Bazadagi sportchilar orasidan eng mos keladiganini topadi
  static Map<String, dynamic>? engMosSportchiniTop(
    List<double> joriyYuz,
    List sportchilar,
  ) {
    Map<String, dynamic>? topilgan;
    double engKichikMasofa = 0.85; // Moslik chegarasi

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
