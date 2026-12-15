import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:flutter/material.dart';

bool sameMonth(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month;

class Expense {
  final String id;
  final String categoryId;
  final double amount;
  Map<String, dynamic> toFirestore() => {
    'type': 'expense',
    'categoryId': categoryId,
    'amount': amount,
    'note': note,
    'date': Timestamp.fromDate(date),
  };
  factory Expense.fromFirestore(String id, Map<String, dynamic> data) =>
      Expense(
        id: id,
        categoryId: data['categoryId'],
        amount: (data['amount'] as num).toDouble(),
        note: data['note'],
        date: (data['date'] as Timestamp).toDate(),
      );
  final String? note;
  final DateTime date;

  Expense({
    required this.id,
    required this.categoryId,
    required this.amount,
    this.note,
    required this.date,
  });
}

class SpendCategory {
  final String id;
  final int position;
  final String name;
  Map<String, dynamic> toFirestore() => {
    'type': 'category',
    'name': name,
    'nameKey': nameKey,
    'icon': kIconChoices.firstWhere((c) => c.icon == icon).key,
    'color': color.toARGB32(),
    'goalTarget': goalTarget,
    'position': position,
  };
  factory SpendCategory.fromFirestore(String id, Map<String, dynamic> data) {
    final choice = kIconChoices.firstWhere(
      (c) => c.key == data['icon'],
      orElse: () => kIconChoices.first,
    );
    return SpendCategory(
      id: id,
      position: data['position'],
      name: data['name'],
      nameKey: data['nameKey'],
      icon: choice.icon,
      color: Color(data['color']),
      goalTarget: (data['goalTarget'] as num?)?.toDouble(),
    );
  }
  final String? nameKey; // set for the built-in (translatable) categories
  final IconData icon;
  final Color color;
  final double? goalTarget;
  final List<Expense> expenses = [];

  SpendCategory({
    required this.id,
    required this.position,
    required this.name,
    this.nameKey,
    required this.icon,
    required this.color,
    this.goalTarget,
  });

  double totalForMonth(DateTime month) => expenses
      .where((e) => sameMonth(e.date, month))
      .fold<double>(0, (sum, e) => sum + e.amount);
}

class IconChoice {
  final IconData icon;
  final Color color;
  final String key;
  const IconChoice(this.key, this.icon, this.color);
}

const List<IconChoice> kIconChoices = [
  IconChoice('shopping_cart', Icons.shopping_cart_outlined, Color(0xFF2563EB)),
  IconChoice(
    'directions_car',
    Icons.directions_car_outlined,
    Color(0xFF7C3AED),
  ),
  IconChoice('receipt_long', Icons.receipt_long_outlined, Color(0xFFD97706)),
  IconChoice('movie', Icons.movie_outlined, Color(0xFF16A34A)),
  IconChoice('home', Icons.home_outlined, Color(0xFFDB2777)),
  IconChoice(
    'local_hospital',
    Icons.local_hospital_outlined,
    Color(0xFFDC2626),
  ),
  IconChoice('school', Icons.school_outlined, Color(0xFF0891B2)),
  IconChoice('pets', Icons.pets_outlined, Color(0xFF65A30D)),
];

List<SpendCategory> buildSeedData() {
  final now = DateTime.now();

  final food = SpendCategory(
    id: 'food',
    position: 0,
    name: 'Food',
    nameKey: 'cat_food',
    icon: Icons.shopping_cart_outlined,
    color: const Color(0xFF2563EB),
    goalTarget: 600,
  );
  final transport = SpendCategory(
    id: 'transport',
    position: 1,
    name: 'Transport',
    nameKey: 'cat_transport',
    icon: Icons.directions_car_outlined,
    color: const Color(0xFF7C3AED),
    goalTarget: 200,
  );
  final bills = SpendCategory(
    id: 'bills',
    position: 2,
    name: 'Bills',
    nameKey: 'cat_bills',
    icon: Icons.receipt_long_outlined,
    color: const Color(0xFFD97706),
  );
  final fun = SpendCategory(
    id: 'fun',
    position: 3,
    name: 'Fun',
    nameKey: 'cat_fun',
    icon: Icons.movie_outlined,
    color: const Color(0xFF16A34A),
  );

  // monthly base totals + a multiplier per "months ago" (0 = this month)
  const multipliers = [1.0, 0.9, 1.2, 0.85, 1.1, 0.95];
  final plan = <SpendCategory, List<dynamic>>{
    food: [450.0, 'Groceries', 'Restaurant'],
    transport: [190.0, 'Uber', 'Metro'],
    bills: [400.0, 'Electricity', 'Internet'],
    fun: [200.0, 'Cinema', 'Games'],
  };

  plan.forEach((cat, info) {
    final base = info[0] as double;
    for (var ago = 0; ago < multipliers.length; ago++) {
      final month = DateTime(now.year, now.month - ago, 1);
      final days = ago == 0 ? [1, 1] : [3, 17];
      final parts = [0.6, 0.4];
      for (var i = 0; i < 2; i++) {
        cat.expenses.add(
          Expense(
            id: 'demo_${cat.id}_${ago}_$i',
            categoryId: cat.id,
            amount: (base * multipliers[ago] * parts[i]).roundToDouble(),
            note: info[i + 1] as String,
            date: DateTime(month.year, month.month, days[i]),
          ),
        );
      }
    }
  });

  return [food, transport, bills, fun];
}

class SpendingData {
  final List<SpendCategory> categories;
  final double? overallGoal;
  SpendingData(this.categories, this.overallGoal);

  factory SpendingData.fromRecords(Map<String, Map<String, dynamic>> records) {
    final categories = <String, SpendCategory>{};
    final expenses = <Expense>[];
    records.forEach((id, data) {
      if (data['type'] == 'category') {
        categories[id] = SpendCategory.fromFirestore(id, data);
      }
      if (data['type'] == 'expense') {
        expenses.add(Expense.fromFirestore(id, data));
      }
    });
    for (final e in expenses) {
      categories[e.categoryId]?.expenses.add(e);
    }
    final sorted = categories.values.toList()
      ..sort((a, b) => a.position.compareTo(b.position));
    return SpendingData(
      sorted,
      (records['profile']?['overallGoal'] as num?)?.toDouble(),
    );
  }
}
