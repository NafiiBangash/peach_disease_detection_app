import 'package:flutter/material.dart';
import 'package:peach_detect/utils/app_color.dart';

class MedicinePage extends StatelessWidget {
  const MedicinePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDiseaseSection(
            "1. Brown Rot (Fruit Rot)",
            sprays: """
• Thiophanate-methyl
• Propiconazole
• Difenoconazole
""",
          ),
          _buildDiseaseSection(
            "2. Powdery Mildew (White Powder Disease)",
            sprays: """
• Sulfur spray
• Copper-based spray
• Dithane M-45
""",
          ),
          _buildDiseaseSection(
            "3. Shot Hole Disease (Leaf Hole Disease)",
            sprays: """
• Bordeaux mixture
• Copper sprays
""",
          ),
          _buildDiseaseSection(
            "4. Healthy Tree (No Disease)",
            sprays: """
• Use general protective sprays (sulfur or copper-based)
""",
          ),
        ],
      ),
    );
  }

  Widget _buildDiseaseSection(String title, {
    required String sprays,
  }) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      color: cardBackground,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSubSection("Sprays/Medicines:", sprays),
          ],
        ),
      ),
    );
  }

  Widget _buildSubSection(String heading, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(heading,
              style:
              const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          const SizedBox(height: 4),
          Text(content, style: const TextStyle(fontSize: 15)),
        ],
      ),
    );
  }
}
