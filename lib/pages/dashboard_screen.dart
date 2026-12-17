// ignore_for_file: deprecated_member_use
import 'dart:io';
import 'dart:ui' as ui;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:peach_detect/utils/app_color.dart';
import '../core/ml/model_service.dart'; // Adjust path if needed (e.g., '../core/ml/model_service.dart')

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final ModelService _modelService = ModelService();
  final ImagePicker _picker = ImagePicker();

  File? _imageFile;
  double _imageAspectRatio = 1.0;
  bool _isModelReady = false;
  bool _isAnalyzing = false;
  List<SegmentationResult> _results = [];
  String _activeInfoTitle = '';
  String _activeInfoBody = '';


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

  @override
  void dispose() {
    _modelService.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    final pickedFile = await _picker.pickImage(source: source);

    if (pickedFile != null) {
      final file = File(pickedFile.path);
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();

      setState(() {
        _imageFile = file;
        _imageAspectRatio = frame.image.width / frame.image.height;
        _results = [];
        _activeInfoTitle = '';
        _activeInfoBody = '';
      });
    }
  }

  Future<bool> _ensureDiagnosed() async {
    if (_imageFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please take or upload a picture first.')),
      );
      return false;
    }
    if (!_isModelReady) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Model is still loading, please wait...')),
      );
      return false;
    }
    if (_results.isNotEmpty) return true;

    setState(() => _isAnalyzing = true);
    final predictions = await _modelService.runSegmentation(_imageFile!);
    if (!mounted) return false;

    setState(() {
      _results = predictions;
      _isAnalyzing = false;
    });

    if (_results.isEmpty) {
      setState(() {
        _activeInfoTitle = 'Diagnosis Result';
        _activeInfoBody = 'No condition detected above confidence threshold.';
      });
      return false;
    }
    return true;
  }

  Future<void> _onGetDiagnosis() async {
    final ok = await _ensureDiagnosed();
    if (!ok) return;

    final top = _results.first;
    final confidencePct = (top.confidence * 100).toStringAsFixed(1);
    setState(() {
      _activeInfoTitle = 'Diagnosis';
      _activeInfoBody = 'Detected: ${top.label} ($confidencePct% confidence)';
    });
  }

  Widget buildButton({
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 38),
      label: Text(label, style: const TextStyle(fontSize: 21)),
      style: ElevatedButton.styleFrom(
        // backgroundColor: const Color.fromARGB(255, 255, 255, 255),
        backgroundColor: cardBackground,
        foregroundColor: const Color.fromARGB(255, 0, 0, 0),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: const BorderSide(color: Color.fromARGB(255, 0, 0, 0), width: 2),
        ),
        elevation: 4,
      ),
    );
  }

  Widget _buildGridActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return SizedBox(
      width: 150,
      height: 120,
      child: ElevatedButton(
        onPressed: onTap,
        style: ElevatedButton.styleFrom(
          // backgroundColor: const Color.fromARGB(255, 255, 255, 255),
          backgroundColor: cardBackground,
          foregroundColor: const Color.fromARGB(255, 0, 0, 0),
          padding: const EdgeInsets.symmetric(vertical: 12),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: const BorderSide(
              color: Color.fromARGB(255, 0, 0, 0),
              width: 2,
            ),
          ),
          elevation: 5,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: Colors.black),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: double.infinity,
                  height: 60,
                  color: Colors.black,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Peach Doctor',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(onPressed: _logout, icon: const Icon(Icons.logout,color: Colors.white,size: 30,))
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Image preview + Segmentation mask & bounding box overlay
                if (_imageFile != null)
                  SizedBox(
                    height: 300,
                    child: AspectRatio(
                      aspectRatio: _imageAspectRatio,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.file(_imageFile!, fit: BoxFit.fill),
                          if (_results.isNotEmpty)
                            CustomPaint(
                              painter: _SegmentationPainter(_results),
                            ),
                          if (_isAnalyzing)
                            const ColoredBox(
                              color: Colors.black38,
                              child: Center(
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  )
                else
                  const Icon(Icons.image, size: 100, color: Colors.grey),

                // Result card shown when any of the 4 buttons is tapped
                if (_activeInfoBody.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: cardBackground,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black, width: 2),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _activeInfoTitle,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          _activeInfoBody,
                          style: const TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 30),
                buildButton(
                  icon: Icons.camera_alt,
                  label: "Take a picture",
                  onTap: () => _pickImage(ImageSource.camera),
                ),
                const SizedBox(height: 15),
                buildButton(
                  icon: Icons.image,
                  label: "Upload from Gallery",
                  onTap: () => _pickImage(ImageSource.gallery),
                ),
                const SizedBox(height: 30),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildGridActionButton(
                      icon: Icons.search,
                      label: 'Get Diagnosis',
                      onTap: _onGetDiagnosis,
                    ),
                    _buildGridActionButton(
                      icon: Icons.yard_rounded,
                      label: 'Get Symptoms',
                      onTap: () {
                        Navigator.pushNamed(context, '/symptoms');
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildGridActionButton(
                      icon: Icons.medical_information,
                      label: 'Get Medicines',
                      onTap: () {
                        Navigator.pushNamed(context, '/medicine');
                      },
                    ),
                    _buildGridActionButton(
                      icon: Icons.health_and_safety,
                      label: 'Get Treatment',
                      onTap: () {
                        Navigator.pushNamed(context, '/treatment');
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SegmentationPainter extends CustomPainter {
  final List<SegmentationResult> results;

  _SegmentationPainter(this.results);

  static const _palette = [
    Colors.red,
    Colors.green,
    Colors.blue,
    Colors.orange,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    for (final res in results) {
      final color = _palette[res.classIndex % _palette.length];

      // Draw 160x160 segmentation mask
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

      // Draw bounding box
      final boxPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5;

      canvas.drawRect(
        Rect.fromLTRB(
          res.box[0] * size.width,
          res.box[1] * size.height,
          res.box[2] * size.width,
          res.box[3] * size.height,
        ),
        boxPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _SegmentationPainter oldDelegate) {
    return oldDelegate.results != results;
  }
}