import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../database/database_helper.dart';
import '../models/meal_model.dart';
import '../services/api_service.dart';

class AddMealScreen extends StatefulWidget {
  final int childId;
  const AddMealScreen({super.key, required this.childId});

  @override
  State<AddMealScreen> createState() => _AddMealScreenState();
}

class _AddMealScreenState extends State<AddMealScreen> {
  File? _image;
  bool _isLoading = false;
  final DatabaseHelper _db = DatabaseHelper.instance;

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await ImagePicker().pickImage(source: source);
      if (picked != null) {
        setState(() {
          _image = File(picked.path);
        });
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error picking image: $e')),
      );
    }
  }

  Future<void> _analyzeAndSave() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image')),
      );
      return;
    }

    setState(() => _isLoading = true);

    // Call your FastAPI backend with YOLO model
    final result = await ApiService.detectFood(_image!);

    if (!mounted) return;

    if (result['success']) {
      final data = result['data'];
      final detectedFoods = data['detected_foods'] ?? ['Unknown'];
      final summary = data['summary'] ?? {};
      final aiFeedback = data['ai_feedback'] ?? {};
      
      final meal = Meal(
        childId: widget.childId,
        date: DateTime.now().toIso8601String(),
        foods: detectedFoods.map((f) => {'name': f, 'portion': 100}).toList(),
        calories: summary['total_calories'] ?? 0,
        protein: (summary['total_protein'] ?? 0).toDouble(),
        carbs: (summary['total_carbs'] ?? 0).toDouble(),
        fat: (summary['total_fat'] ?? 0).toDouble(),
        fiber: (summary['total_fiber'] ?? 0).toDouble(),
        score: aiFeedback['balance_score'] ?? 70,
      );

      await _db.insertMeal(meal);
      
      setState(() => _isLoading = false);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Meal recorded! Score: ${meal.score}%')),
      );
      Navigator.pop(context);
    } else {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Meal'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            if (_image != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(_image!, height: 200, width: double.infinity, fit: BoxFit.cover),
              )
            else
              Container(
                height: 150,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Center(child: Text('No image selected')),
              ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library),
                    label: const Text('Gallery'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _pickImage(ImageSource.camera),
                    icon: const Icon(Icons.camera),
                    label: const Text('Camera'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _analyzeAndSave,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Analyze & Save Meal', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}