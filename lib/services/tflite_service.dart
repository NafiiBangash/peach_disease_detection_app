import 'dart:io';

import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class TFLiteService {
  Interpreter? _interpreter;
  List<String> labels = [];

  Future<void> loadModel() async {
    _interpreter = await Interpreter.fromAsset(
      'assets/model/best_float16.tflite',
    );

    final labelData = await rootBundle.loadString(
      'assets/model/labels.txt',
    );

    labels = labelData.split('\n');
  }

  Future<Map<String, dynamic>> predict(File imageFile) async {
    final imageBytes = await imageFile.readAsBytes();

    img.Image? originalImage = img.decodeImage(imageBytes);

    if (originalImage == null) {
      return {
        'label': 'Invalid Image',
        'confidence': 0.0,
      };
    }

    // Resize image according to model input size
    img.Image resizedImage = img.copyResize(
      originalImage,
      width: 224,
      height: 224,
    );

    var input = imageToByteListFloat32(resizedImage);

    var output = List.generate(
      1,
          (_) => List.filled(labels.length, 0.0),
    );

    _interpreter!.run(input, output);

    List<double> scores = List<double>.from(output[0]);

    double maxScore = scores[0];
    int maxIndex = 0;

    for (int i = 1; i < scores.length; i++) {
      if (scores[i] > maxScore) {
        maxScore = scores[i];
        maxIndex = i;
      }
    }

    return {
      'label': labels[maxIndex],
      'confidence': maxScore,
    };
  }

  List<List<List<List<double>>>> imageToByteListFloat32(
      img.Image image,
      ) {
    return [
      List.generate(
        224,
            (y) => List.generate(
          224,
              (x) {
            final pixel = image.getPixel(x, y);

            return [
              pixel.r / 255.0,
              pixel.g / 255.0,
              pixel.b / 255.0,
            ];
          },
        ),
      ),
    ];
  }
}