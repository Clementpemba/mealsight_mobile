class Meal {
  int? id;
  int childId;
  String date;
  List<Map<String, dynamic>> foods;
  int calories;
  double protein;
  double carbs;
  double fat;
  double fiber;
  int score;

  Meal({
    this.id,
    required this.childId,
    required this.date,
    required this.foods,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.fiber,
    required this.score,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'childId': childId,
      'date': date,
      'foods': foods.map((f) => '${f['name']}|${f['portion']}').join(','),
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'fiber': fiber,
      'score': score,
    };
  }

  factory Meal.fromMap(Map<String, dynamic> map) {
    List<Map<String, dynamic>> foods = [];
    if (map['foods'] != null && map['foods'].toString().isNotEmpty) {
      final parts = map['foods'].toString().split(',');
      for (var part in parts) {
        final foodParts = part.split('|');
        if (foodParts.length == 2) {
          foods.add({
            'name': foodParts[0],
            'portion': int.parse(foodParts[1]),
          });
        }
      }
    }
    return Meal(
      id: map['id'],
      childId: map['childId'],
      date: map['date'],
      foods: foods,
      calories: map['calories'],
      protein: map['protein'].toDouble(),
      carbs: map['carbs'].toDouble(),
      fat: map['fat'].toDouble(),
      fiber: map['fiber'].toDouble(),
      score: map['score'],
    );
  }
}