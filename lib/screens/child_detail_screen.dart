import 'package:flutter/material.dart';
import '../models/child_model.dart';
import '../models/meal_model.dart';
import '../database/database_helper.dart';
import 'add_meal_screen.dart';

class ChildDetailScreen extends StatefulWidget {
  final Child child;
  const ChildDetailScreen({super.key, required this.child});

  @override
  State<ChildDetailScreen> createState() => _ChildDetailScreenState();
}

class _ChildDetailScreenState extends State<ChildDetailScreen> {
  List<Meal> _meals = [];
  final DatabaseHelper _db = DatabaseHelper.instance;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    final meals = await _db.getMealsByChild(widget.child.id!);
    setState(() {
      _meals = meals;
    });
  }

  double _getAvgScore() {
    if (_meals.isEmpty) return 0;
    double sum = 0;
    for (var meal in _meals) {
      sum += meal.score;
    }
    return sum / _meals.length;
  }

  Future<void> _deleteMeal(Meal meal) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Meal'),
        content: const Text('Delete this meal record?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(context, true), child: const Text('Delete', style: TextStyle(color: Colors.red))),
        ],
      ),
    );
    if (confirm == true) {
      await _db.deleteMeal(meal.id!);
      _loadMeals();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Meal deleted')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final avgScore = _getAvgScore();
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.child.name),
        backgroundColor: Colors.blue,
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.blue.shade50,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatCard('Age', '${widget.child.getAge()} yrs', Icons.cake),
                _buildStatCard('Meals', '${_meals.length}', Icons.restaurant),
                _buildStatCard('Avg Score', '${avgScore.toInt()}%', Icons.star, color: _getScoreColor(avgScore)),
              ],
            ),
          ),
          Expanded(
            child: _meals.isEmpty
                ? const Center(child: Text('No meals recorded yet'))
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _meals.length,
                    itemBuilder: (context, index) {
                      final meal = _meals[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getScoreColor(meal.score.toDouble()).withOpacity(0.2),
                            child: Text('${meal.score}%', style: TextStyle(color: _getScoreColor(meal.score.toDouble()), fontWeight: FontWeight.bold)),
                          ),
                          title: Text(meal.foods.map((f) => f['name']).join(', ')),
                          subtitle: Text('${_formatDate(meal.date)} • ${meal.calories} kcal'),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => _deleteMeal(meal),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => AddMealScreen(childId: widget.child.id!)),
          );
          _loadMeals();
        },
        backgroundColor: Colors.blue,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, {Color color = Colors.blue}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 4),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
          Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green;
    if (score >= 65) return Colors.lightBlue;
    if (score >= 50) return Colors.orange;
    return Colors.red;
  }

  String _formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    return '${date.day}/${date.month}/${date.year}';
  }
}