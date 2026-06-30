import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/api_service.dart';
import '../database/database_helper.dart';
import '../models/child_model.dart';
import '../models/meal_model.dart';
import 'result_screen.dart';

class UploadScreen extends StatefulWidget {
  const UploadScreen({super.key});

  @override
  State<UploadScreen> createState() => _UploadScreenState();
}

class _UploadScreenState extends State<UploadScreen> {
  File? _image;
  bool _isLoading = false;
  int? _selectedChildId;
  List<Child> _children = [];
  final DatabaseHelper _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadChildren();
  }

  Future<void> _loadChildren() async {
    final children = await _db.getAllChildren();
    setState(() {
      _children = children;
      if (children.isNotEmpty) {
        _selectedChildId = children[0].id;
      }
    });
  }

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

  Future<void> _analyzeAndSaveMeal() async {
    if (_image == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an image first')),
      );
      return;
    }

    if (_selectedChildId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a child first')),
      );
      return;
    }

    setState(() {
      _isLoading = true;
    });

    // Call the FastAPI backend
    final result = await ApiService.detectFood(_image!);

    setState(() {
      _isLoading = false;
    });

    if (!mounted) return;

    if (result['success']) {
      final data = result['data'];
      
      // Get detected foods
      List<String> detectedFoods = [];
      if (data['detected_foods'] != null) {
        detectedFoods = List<String>.from(data['detected_foods']);
      }
      
      // Get summary data
      final summary = data['summary'] ?? {};
      final aiFeedback = data['ai_feedback'] ?? {};
      
      int score = aiFeedback['balance_score'] ?? 70;
      if (score is double) score = score.toInt();
      
      // Create and save the meal
      final meal = Meal(
        childId: _selectedChildId!,
        date: DateTime.now().toIso8601String(),
        foods: detectedFoods.map((f) => {'name': f, 'portion': 100}).toList(),
        calories: (summary['total_calories'] ?? 0).toInt(),
        protein: (summary['total_protein'] ?? 0).toDouble(),
        carbs: (summary['total_carbs'] ?? 0).toDouble(),
        fat: (summary['total_fat'] ?? 0).toDouble(),
        fiber: (summary['total_fiber'] ?? 0).toDouble(),
        score: score,
      );
      
      await _db.insertMeal(meal);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Meal saved for child! Score: ${meal.score}%')),
      );
      
      // Show results
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultScreen(
            imageFile: _image!,
            detectedFoods: detectedFoods,
            nutritionData: {
              'calories': summary['total_calories'] ?? 0,
              'protein': summary['total_protein'] ?? 0,
              'carbs': summary['total_carbs'] ?? 0,
              'fat': summary['total_fat'] ?? 0,
              'fiber': summary['total_fiber'] ?? 0,
            },
            score: score,
            recommendation: aiFeedback['summary'] ?? 'Analysis complete',
            insights: aiFeedback['insights'] != null ? List<String>.from(aiFeedback['insights']) : [],
            recommendations: aiFeedback['recommendations'] != null ? List<String>.from(aiFeedback['recommendations']) : [],
          ),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result['error'])),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Upload Meal'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              // Child selector dropdown
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Select Child',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      DropdownButtonFormField<int>(
                        value: _selectedChildId,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
                        ),
                        items: _children.map((child) {
                          return DropdownMenuItem(
                            value: child.id,
                            child: Text(child.name),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedChildId = value;
                          });
                        },
                        hint: const Text('Select a child'),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              // Image picker
              Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.fastfood,
                        size: 50,
                        color: Colors.blue,
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Select an Image',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Take a photo or choose from gallery',
                        style: TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.camera),
                            icon: const Icon(Icons.camera),
                            label: const Text('Camera'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                          ),
                          const SizedBox(width: 16),
                          ElevatedButton.icon(
                            onPressed: () => _pickImage(ImageSource.gallery),
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Gallery'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              if (_image != null) ...[
                Card(
                  elevation: 4,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(16),
                          topRight: Radius.circular(16),
                        ),
                        child: Image.file(
                          _image!,
                          height: 250,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _analyzeAndSaveMeal,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white,
                                  )
                                : const Text(
                                    'Analyze & Save Meal',
                                    style: TextStyle(fontSize: 16),
                                  ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}