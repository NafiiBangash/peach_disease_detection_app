import 'package:flutter/material.dart';
import 'package:peach_detect/utils/app_color.dart';

class TreatmentPage extends StatelessWidget {
  const TreatmentPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildDiseaseSection(
            "1. Brown Rot (Fruit Rot)",
            treatment: """
• Cut and throw away infected flowers, fruits, and branches
• Trim trees properly to let air pass through
• Pick up any fruits that fall to the ground
• Remove old, dried-up fruits hanging on the tree
""",
          ),
          _buildDiseaseSection(
            "2. Powdery Mildew (White Powder Disease)",

            treatment: """
• Remove infected parts of the plant
• Keep enough space between trees for fresh air
• Don't splash water on leaves while watering
""",
          ),
          _buildDiseaseSection(
            "3. Shot Hole Disease (Leaf Hole Disease)",
            treatment: """
• Spray Bordeaux mixture before rainy season
• Cut and remove infected branches
• Don't water plants from above (no overhead watering)
""",
          ),
          _buildDiseaseSection(
            "4. Healthy Tree (No Disease)",
            treatment: """
• Give proper water and fertilizer
• Trim branches on time
• Keep the area around trees clean
• Use protective spray to prevent disease
""",
          ),
          _buildTipsSection(),
        ],
      ),
    );
  }

  Widget _buildDiseaseSection(
    String title, {
    required String treatment,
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
            _buildSubSection("What to do (Treatment):", treatment),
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

  Widget _buildTipsSection() {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 4,
      color: cardBackground,
      child: const Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Extra Tips for All Farmers",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 10),
            Text("""
• Always spray before rainy season
• Clean the orchard regularly
• Keep diseased trees away from healthy ones
• Don’t water too much or too little
• Ask local agri-experts if unsure
""", style: TextStyle(fontSize: 15)),
          ],
        ),
      ),
    );
  }
}
