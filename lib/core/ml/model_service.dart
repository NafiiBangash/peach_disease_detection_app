import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/services.dart';
import 'package:image/image.dart' as img;
import 'package:tflite_flutter/tflite_flutter.dart';

class SegmentationResult {
  final int classIndex;
  final String label;
  final double confidence;
  /// Normalized [x1, y1, x2, y2] in 0.0..1.0 range
  final List<double> box;
  /// 160x160 probability mask (values > 0.5 belong to the segmented object)
  final List<List<double>> mask;

  SegmentationResult({
    required this.classIndex,
    required this.label,
    required this.confidence,
    required this.box,
    required this.mask,
  });
}

class ModelService {
  Interpreter? _interpreter;
  List<String> _labels = [];

  static const int inputSize = 640; // From metadata.yaml imgsz
  static const int numClasses = 4;  // From metadata.yaml names (0..3)
  static const int maskDim = 32;
  static const int protoSize = 160; // 640 / 4

  List<String> get labels => _labels;

  Future<void> init() async {
    final options = InterpreterOptions()..threads = 4;

    if (Platform.isAndroid) {
      options.addDelegate(XNNPackDelegate());
    } else if (Platform.isIOS) {
      options.addDelegate(GpuDelegate());
    }

    _interpreter = await Interpreter.fromAsset(
      'assets/ml/best_float16.tflite',
      options: options,
    );

    final rawLabels = await rootBundle.loadString('assets/ml/labels.txt');
    _labels = rawLabels
        .split('\n')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
  }

  Future<List<SegmentationResult>> runSegmentation(
      File imageFile, {
        double confThreshold = 0.5,
        double iouThreshold = 0.45,
      }) async {
    if (_interpreter == null) throw StateError('Interpreter not initialized');

    // 1. Decode & resize to [640, 640]
    final bytes = await imageFile.readAsBytes();
    final decoded = img.decodeImage(bytes)!;
    final resized = img.copyResize(decoded, width: inputSize, height: inputSize);

    // 2. Build [1, 640, 640, 3] input tensor
    final input = List.generate(
      1,
          (_) => List.generate(
        inputSize,
            (y) => List.generate(inputSize, (x) {
          final pixel = resized.getPixel(x, y);
          return [pixel.r / 255.0, pixel.g / 255.0, pixel.b / 255.0];
        }),
      ),
    );

    // 3. Allocate BOTH output tensors for YOLO11s-seg
    // Output 0: [1, 4 + 4 + 32, 8400] = [1, 40, 8400]
    final output0 = List.generate(
      1,
          (_) => List.generate(4 + numClasses + maskDim, (_) => List.filled(8400, 0.0)),
    );
    // Output 1: [1, 160, 160, 32] prototype masks
    final output1 = List.generate(
      1,
          (_) => List.generate(
        protoSize,
            (_) => List.generate(protoSize, (_) => List.filled(maskDim, 0.0)),
      ),
    );

    _interpreter!.runForMultipleInputs([input], {0: output0, 1: output1});

    return _postProcess(
      preds: output0[0],
      protos: output1[0],
      confThreshold: confThreshold,
      iouThreshold: iouThreshold,
    );
  }

  List<SegmentationResult> _postProcess({
    required List<List<double>> preds,
    required List<List<List<double>>> protos,
    required double confThreshold,
    required double iouThreshold,
  }) {
    final candidates = <_Candidate>[];

    // Iterate over 8400 anchor predictions
    for (int i = 0; i < 8400; i++) {
      double maxScore = -1.0;
      int bestClass = -1;

      for (int c = 0; c < numClasses; c++) {
        final score = preds[4 + c][i];
        if (score > maxScore) {
          maxScore = score;
          bestClass = c;
        }
      }

      if (maxScore < confThreshold) continue;

      final cx = preds[0][i];
      final cy = preds[1][i];
      final w = preds[2][i];
      final h = preds[3][i];

      final x1 = (cx - w / 2).clamp(0.0, 1.0);
      final y1 = (cy - h / 2).clamp(0.0, 1.0);
      final x2 = (cx + w / 2).clamp(0.0, 1.0);
      final y2 = (cy + h / 2).clamp(0.0, 1.0);

      final maskCoeffs = List<double>.generate(
        maskDim,
            (m) => preds[4 + numClasses + m][i],
      );

      candidates.add(_Candidate(
        classIndex: bestClass,
        confidence: maxScore,
        box: [x1, y1, x2, y2],
        maskCoeffs: maskCoeffs,
      ));
    }

    // Sort by confidence descending & run NMS
    candidates.sort((a, b) => b.confidence.compareTo(a.confidence));
    final kept = <_Candidate>[];

    for (final cand in candidates) {
      bool suppress = false;
      for (final k in kept) {
        if (cand.classIndex == k.classIndex && _iou(cand.box, k.box) > iouThreshold) {
          suppress = true;
          break;
        }
      }
      if (!suppress) kept.add(cand);
    }

    // Generate 160x160 mask for each surviving detection
    return kept.map((k) {
      final mask = _decodeMask(k.maskCoeffs, protos, k.box);
      final label = k.classIndex < _labels.length
          ? _labels[k.classIndex]
          : 'Class ${k.classIndex}';
      return SegmentationResult(
        classIndex: k.classIndex,
        label: label,
        confidence: k.confidence,
        box: k.box,
        mask: mask,
      );
    }).toList();
  }

  List<List<double>> _decodeMask(
      List<double> coeffs,
      List<List<List<double>>> protos,
      List<double> box,
      ) {
    final x1 = (box[0] * protoSize).floor();
    final y1 = (box[1] * protoSize).floor();
    final x2 = (box[2] * protoSize).ceil();
    final y2 = (box[3] * protoSize).ceil();

    return List.generate(protoSize, (y) {
      return List.generate(protoSize, (x) {
        if (x < x1 || x > x2 || y < y1 || y > y2) return 0.0;
        double sum = 0.0;
        for (int m = 0; m < maskDim; m++) {
          sum += coeffs[m] * protos[y][x][m];
        }
        return 1.0 / (1.0 + math.exp(-sum)); // Sigmoid
      });
    });
  }

  double _iou(List<double> a, List<double> b) {
    final interX1 = math.max(a[0], b[0]);
    final interY1 = math.max(a[1], b[1]);
    final interX2 = math.min(a[2], b[2]);
    final interY2 = math.min(a[3], b[3]);

    final interArea =
        math.max(0.0, interX2 - interX1) * math.max(0.0, interY2 - interY1);
    final areaA = (a[2] - a[0]) * (a[3] - a[1]);
    final areaB = (b[2] - b[0]) * (b[3] - b[1]);
    return interArea / (areaA + areaB - interArea + 1e-6);
  }

  void dispose() {
    _interpreter?.close();
  }
}

class _Candidate {
  final int classIndex;
  final double confidence;
  final List<double> box;
  final List<double> maskCoeffs;

  _Candidate({
    required this.classIndex,
    required this.confidence,
    required this.box,
    required this.maskCoeffs,
  });
}