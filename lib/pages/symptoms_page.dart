import 'package:flutter/material.dart';
import 'package:peach_detect/utils/app_color.dart';

class SymptomsPage extends StatelessWidget {
  final int? detectedClassIndex;

  const SymptomsPage({super.key, this.detectedClassIndex});

  static const List _allSymptoms = [
  {
  'title': '1. Brown Rot (Fruit Rot)',
  'symptoms': '''
- Flowers dry up and turn brown  
- Sticky gum comes out from twigs  
- Soft brown spots appear on fruits  
- A gray-brown mold grows on infected fruits  
''',
  },
  {
  'title': '2. Powdery Mildew (White Powder Disease)',
  'symptoms': '''
- White powder appears on leaves, buds, and fruits  
- Leaves may curl or twist  
- Fruits lose shine and look dull  
''',
  },
  {
  'title': '3. Shot Hole Disease (Leaf Hole Disease)',
  'symptoms': '''
- Leaves get dark spots which fall out and make holes  
- Fruits may get brown or purple spots  
- Sticky gum may come out from buds or branches  
''',
  },
  {
  'title': '4. Healthy Tree (No Disease)',
  'symptoms': '''
- Green, shiny leaves  
- Clean, smooth, and healthy fruits  
- No signs of spots, bugs, or damage  
''',
  },
  ];

  @override
  Widget build(BuildContext context) {
    final itemsToShow = (detectedClassIndex != null &&
        detectedClassIndex! >= 0 &&
        detectedClassIndex! < _allSymptoms.length)
        ? [_allSymptoms[detectedClassIndex!]]
        : _allSymptoms;

    return Scaffold(
      backgroundColor: backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: itemsToShow
            .map((item) => _buildSymptomSection(item['title']!, item['symptoms']!))
            .toList(),
      ),
    );
  }

  Widget _buildSymptomSection(String title, String symptoms) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 3,
      color: cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(symptoms, style: const TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}