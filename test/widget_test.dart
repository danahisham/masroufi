import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:my_firstapp/main.dart';
import 'package:my_firstapp/models/spending.dart';
import 'package:my_firstapp/providers/expense_provider.dart';
import 'package:my_firstapp/services/firebase_service.dart';

class TestService implements FirebaseService {
  final events = StreamController<SpendingData>();
  final pending = Completer<void>();
  String? deleted;
  Expense? restored;
  @override
  Stream<SpendingData> watch() => events.stream;
  @override
  Future<void> deleteExpense(String id) {
    deleted = id;
    return pending.future;
  }

  @override
  Future<void> saveExpense(Expense expense) async {
    restored = expense;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  test('Demo data round trips through Firestore fields', () {
    final records = <String, Map<String, dynamic>>{
      'profile': {'overallGoal': 2000},
    };
    for (final c in buildSeedData()) {
      records[c.id] = c.toFirestore();
      for (final e in c.expenses) {
        records[e.id] = e.toFirestore();
      }
    }
    expect(records.length, 53);
    final data = SpendingData.fromRecords(records);
    expect(data.categories.first.nameKey, 'cat_food');
    expect(data.categories.first.goalTarget, 600);
    expect(data.categories.first.totalForMonth(DateTime.now()), 450);
    expect(data.categories.first.icon, Icons.shopping_cart_outlined);
    expect(data.categories.first.color, const Color(0xFF2563EB));
    expect(data.overallGoal, 2000);
  });
  test('SharedPreferences restores user settings', () async {
    SharedPreferences.setMockInitialValues({});
    final original = AppSettings();
    await original.setCurrency('USD');
    await original.setLanguage('ar');
    await original.setDarkMode(true);
    final saved = AppSettings();
    await saved.load();
    expect(saved.currency, 'USD');
    expect(saved.isArabic, isTrue);
    expect(saved.darkMode, isTrue);
  });
  testWidgets(
    'Provider rebuilds and deletion and undo do not wait for the network',
    (tester) async {
      final service = TestService();
      final provider = ExpenseProvider(service);
      addTearDown(provider.dispose);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: provider,
          child: Consumer<ExpenseProvider>(
            builder: (_, data, child) => Text(
              '${data.totalThisMonth} / ${data.overallGoal}',
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
      );
      final data = SpendingData(buildSeedData(), 2000);
      service.events.add(data);
      await tester.pumpAndSettle();
      expect(find.text('1240.0 / 2000.0'), findsOneWidget);
      final expense = data.categories.first.expenses.first;
      provider.deleteExpense(expense);
      await tester.pump();
      expect(service.deleted, expense.id);
      expect(find.text('970.0 / 2000.0'), findsOneWidget);
      provider.undoDelete(expense);
      expect(service.restored, same(expense));
      expect(service.pending.isCompleted, isFalse);
      service.pending.complete();
      service.events.add(SpendingData(buildSeedData(), 3000));
      await tester.pumpAndSettle();
      expect(find.text('1240.0 / 3000.0'), findsOneWidget);
    },
  );
}
