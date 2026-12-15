import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/spending.dart';
import '../services/firebase_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final FirebaseService service;
  StreamSubscription<SpendingData>? _subscription;
  Timer? _timer;
  bool _disposed = false;
  bool failed = false;
  SpendingData? _data;
  bool get ready => _data != null;
  List<SpendCategory> get categories => _data?.categories ?? const [];
  double? get overallGoal => _data?.overallGoal;
  double get totalThisMonth {
    final now = DateTime.now();
    return categories.fold<double>(0, (sum, c) => sum + c.totalForMonth(now));
  }

  ExpenseProvider(this.service) {
    _listen();
  }
  void _listen() {
    _timer = Timer(
      const Duration(seconds: 15),
      () => _error(TimeoutException('Waiting for data')),
    );
    _subscription = service.watch().listen((data) {
      _timer?.cancel();
      failed = false;
      _data = data;
      notifyListeners();
    }, onError: _error);
  }

  void _error(Object error) {
    if (_disposed) return;
    debugPrint('Masroufi sync failed: $error');
    _timer?.cancel();
    failed = true;
    notifyListeners();
  }

  Future<void> retry() async {
    await _subscription?.cancel();
    if (_disposed) return;
    failed = false;
    _data = null;
    _listen();
    notifyListeners();
  }

  // Firestore emits local changes before the server confirms the write.
  void _write(Future<void> write) {
    unawaited(write.catchError(_error));
  }

  void addExpense(SpendCategory category, double amount, String? note) {
    _write(
      service.saveExpense(
        Expense(
          id: service.newId(),
          categoryId: category.id,
          amount: amount,
          note: note,
          date: DateTime.now(),
        ),
      ),
    );
  }

  void addCategory(String name, IconChoice choice) {
    _write(
      service.saveCategory(
        SpendCategory(
          id: service.newId(),
          position: DateTime.now().microsecondsSinceEpoch,
          name: name,
          icon: choice.icon,
          color: choice.color,
        ),
      ),
    );
  }

  void deleteExpense(Expense e) {
    // Dismissible needs the row gone during this frame.
    for (final c in categories) {
      if (c.id == e.categoryId) {
        c.expenses.removeWhere((item) => item.id == e.id);
      }
    }
    notifyListeners();
    _write(service.deleteExpense(e.id));
  }

  void undoDelete(Expense e) => _write(service.saveExpense(e));
  void setOverallGoal(double value) => _write(service.overallGoal(value));
  void setCategoryGoal(SpendCategory c, double value) =>
      _write(service.categoryGoal(c.id, value));

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }
}
