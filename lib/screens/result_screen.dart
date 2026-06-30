import 'dart:io';
import 'package:flutter/material.dart';
import 'dashboard_screen.dart';

class ResultScreen extends StatelessWidget {
  final File imageFile;
  final List<String> detectedFoods;
  final Map<String, dynamic> nutritionData;
  final int score;
  final String recommendation;
  final List<String> insights;
  final List<String> recommendations;

  const ResultScreen({
    super.key,
    required this.imageFile,
    required this.detectedFoods,
    required this.nutritionData,
    required this.score,
    this.recommendation = '',
    this.insights = const [],
    this.recommendations = const [],
  });

  String _getScoreMessage() {
    if (score >= 80) return 'Excellent!';
    if (score >= 65) return 'Good!';
    if (score >= 50) return 'Fair';
    return 'Needs Improvement';
  }

  Color _getScoreColor() {
    if (score >= 80) return Colors.green;
    if (score >= 65) return Colors.lightBlue;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Analysis Results'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.home),
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const DashboardScreen()),
                (route) => false,
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  imageFile,
                  height: 200,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    const Text(
                      'Overall Nutrition Score',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _getScoreColor(),
                          width: 4,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              '$score',
                              style: TextStyle(
                                fontSize: 40,
                                fontWeight: FontWeight.bold,
                                color: _getScoreColor(),
                              ),
                            ),
                            Text(
                              '%',
                              style: TextStyle(
                                fontSize: 20,
                                color: _getScoreColor(),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _getScoreMessage(),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Detected Foods',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: detectedFoods.map((food) {
                        return Chip(
                          label: Text(food),
                          backgroundColor: Colors.blue.shade100,
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nutrition Breakdown',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _buildNutritionRow('Calories', '${nutritionData['calories']}', 'kcal'),
                    _buildNutritionRow('Protein', '${nutritionData['protein']}', 'g'),
                    _buildNutritionRow('Carbohydrates', '${nutritionData['carbs']}', 'g'),
                    _buildNutritionRow('Fat', '${nutritionData['fat']}', 'g'),
                    _buildNutritionRow('Fiber', '${nutritionData['fiber']}', 'g'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.psychology, color: Colors.orange),
                        SizedBox(width: 8),
                        Text(
                          'AI Recommendation',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      recommendation.isNotEmpty ? recommendation : _getDefaultRecommendation(),
                      style: const TextStyle(fontSize: 14, height: 1.5),
                    ),
                    if (insights.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Key Insights:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...insights.map((i) => Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: Text('• $i', style: const TextStyle(fontSize: 13)),
                      )),
                    ],
                    if (recommendations.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      const Text('Recommendations:', style: TextStyle(fontWeight: FontWeight.bold)),
                      ...recommendations.map((r) => Padding(
                        padding: const EdgeInsets.only(left: 8, top: 4),
                        child: Text('• $r', style: const TextStyle(fontSize: 13, color: Colors.blue)),
                      )),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const DashboardScreen()),
                    (route) => false,
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Back to Dashboard'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNutritionRow(String label, String value, String unit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 16, color: Colors.grey),
          ),
          Text(
            '$value $unit',
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  String _getDefaultRecommendation() {
    if (score >= 80) {
      return '🎉 Excellent meal! Great balance of nutrients. Keep up the good work!';
    } else if (score >= 65) {
      return '👍 Good meal! Consider adding more vegetables for extra vitamins and minerals.';
    } else if (score >= 50) {
      return '📊 Fair meal. Try to include more protein sources like beans, eggs, or fish.';
    } else {
      return '⚠️ This meal needs improvement. Focus on balanced portions of protein, carbohydrates, and vegetables.';
    }
  }
}