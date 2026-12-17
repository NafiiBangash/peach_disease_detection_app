import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../core/ml/model_service.dart';

class SegmentationPage extends StatefulWidget {
  const SegmentationPage({super.key});

  @override
  State<SegmentationPage> createState() => _SegmentationPageState();
}

class _SegmentationPageState extends State<SegmentationPage> {
  final ModelService _modelService = ModelService();
  final ImagePicker _picker = ImagePicker();

  bool _isModelReady = false;
  bool _isProcessing = false;
  File? _selectedImage;
  double _imageAspectRatio = 1.0;
  List<SegmentationResult> _results = [];

  @override
  void initState() {
    super.initState();
    _initModel();
  }

  Future<void> _initModel() async {
    await _modelService.init();
    if (!mounted) return;
    setState(() {
      _isModelReady = true;
    });
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    if (!_isModelReady || _isProcessing) return;

    final XFile? picked = await _picker.pickImage(source: source);
    if (picked == null) return;

    final file = File(picked.path);
    final bytes = await file.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final aspectRatio = frame.image.width / frame.image.height;

    setState(() {
      _selectedImage = file;
      _imageAspectRatio = aspectRatio;
      _isProcessing = true;
      _results = [];
    });

    final predictions = await _modelService.runSegmentation(file);

    if (!mounted) return;
    setState(() {
      _results = predictions;
      _isProcessing = false;
    });
  }

  @override
  void dispose() {
    _modelService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('YOLO11 Segmentation')),
      body: Column(
        children: [
          // Image + Mask & Box Overlay
          Expanded(
            flex: 3,
            child: Center(
              child: _selectedImage == null
                  ? const Text('Pick an image to run detection')
                  : AspectRatio(
                aspectRatio: _imageAspectRatio,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(_selectedImage!, fit: BoxFit.fill),
                    if (_results.isNotEmpty)
                      CustomPaint(
                        painter: _SegmentationPainter(_results),
                      ),
                    if (_isProcessing)
                      const ColoredBox(
                        color: Colors.black38,
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // Detected Classes List
          Expanded(
            flex: 2,
            child: _results.isEmpty
                ? Center(
              child: Text(
                _isModelReady
                    ? (_isProcessing ? 'Analyzing...' : 'No detections')
                    : 'Loading model...',
              ),
            )
                : ListView.builder(
              itemCount: _results.length,
              itemBuilder: (context, index) {
                final item = _results[index];
                final pct = (item.confidence * 100).toStringAsFixed(1);
                return ListTile(
                  leading: CircleAvatar(
                    backgroundColor: _classColor(item.classIndex),
                    child: Text('${item.classIndex}'),
                  ),
                  title: Text(item.label),
                  subtitle: Text('Confidence: $pct%'),
                );
              },
            ),
          ),

          // Action Buttons
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: _isModelReady
                      ? () => _pickAndAnalyze(ImageSource.gallery)
                      : null,
                  icon: const Icon(Icons.photo_library),
                  label: const Text('Gallery'),
                ),
                ElevatedButton.icon(
                  onPressed: _isModelReady
                      ? () => _pickAndAnalyze(ImageSource.camera)
                      : null,
                  icon: const Icon(Icons.camera_alt),
                  label: const Text('Camera'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

Color _classColor(int classIndex) {
  const palette = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
  ];
  return palette[classIndex % palette.length];
}

class _SegmentationPainter extends CustomPainter {
  final List<SegmentationResult> results;

  _SegmentationPainter(this.results);

  @override
  void paint(Canvas canvas, Size size) {
    for (final res in results) {
      final color = _classColor(res.classIndex);

      // 1. Draw 160x160 segmentation mask
      final maskPaint = Paint()..color = color.withValues(alpha: 0.4);
      final cellW = size.width / ModelService.protoSize;
      final cellH = size.height / ModelService.protoSize;

      for (int y = 0; y < ModelService.protoSize; y++) {
        for (int x = 0; x < ModelService.protoSize; x++) {
          if (res.mask[y][x] > 0.5) {
            canvas.drawRect(
              Rect.fromLTWH(x * cellW, y * cellH, cellW + 0.5, cellH + 0.5),
              maskPaint,
            );
          }
        }
      }

      // 2. Draw bounding box
      final boxPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      final rect = Rect.fromLTRB(
        res.box[0] * size.width,
        res.box[1] * size.height,
        res.box[2] * size.width,
        res.box[3] * size.height,
      );
      canvas.drawRect(rect, boxPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentationPainter oldDelegate) {
    return oldDelegate.results != results;
  }
}