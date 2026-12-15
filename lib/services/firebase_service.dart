import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/spending.dart';

class FirebaseService {
  final CollectionReference<Map<String, dynamic>> records;
  FirebaseService(this.records);

  static Future<FirebaseService> connect() async {
    final auth = FirebaseAuth.instance;
    final user =
        await auth.authStateChanges().first ??
        (await auth.signInAnonymously()).user!;
    final db = FirebaseFirestore.instance;
    if (kDebugMode) {
      debugPrint(
        'Masroufi Firebase project=${db.app.options.projectId} '
        'anonymous=${user.isAnonymous}',
      );
    }
    db.settings = const Settings(
      persistenceEnabled: true,
      webPersistentTabManager: WebPersistentMultipleTabManager(),
    );
    return FirebaseService(
      db.collection('users').doc(user.uid).collection('records'),
    );
  }

  String newId() => records.doc().id;
  Future<void> saveExpense(Expense e) => records.doc(e.id).set(e.toFirestore());
  Future<void> deleteExpense(String id) => records.doc(id).delete();
  Future<void> saveCategory(SpendCategory c) =>
      records.doc(c.id).set(c.toFirestore());
  Future<void> categoryGoal(String id, double value) =>
      records.doc(id).update({'goalTarget': value});
  Future<void> overallGoal(double value) =>
      records.doc('profile').update({'overallGoal': value});

  Stream<SpendingData> watch() async* {
    await for (final snapshot in records.snapshots(
      includeMetadataChanges: true,
    )) {
      if (snapshot.docs.isEmpty) {
        if (!snapshot.metadata.isFromCache &&
            !snapshot.metadata.hasPendingWrites) {
          await _initializeOnce();
        }
        continue;
      }
      final data = {for (final doc in snapshot.docs) doc.id: doc.data()};
      if (!data.containsKey('profile')) {
        if (snapshot.metadata.isFromCache) continue;
        throw StateError('Missing profile');
      }
      final spending = SpendingData.fromRecords(data);
      if (kDebugMode) {
        debugPrint(
          'Masroufi Firestore cache=${snapshot.metadata.isFromCache} '
          'pending=${snapshot.metadata.hasPendingWrites}',
        );
      }
      yield spending;
    }
  }

  // The server transaction checks the marker again in case two tabs started together.
  Future<void> _initializeOnce() async {
    final profile = records.doc('profile');
    await records.firestore.runTransaction((transaction) async {
      if ((await transaction.get(profile)).exists) return;
      transaction.set(profile, {'overallGoal': 2000.0, 'initialized': true});
      for (final category in buildSeedData()) {
        transaction.set(records.doc(category.id), category.toFirestore());
        for (final expense in category.expenses) {
          transaction.set(records.doc(expense.id), expense.toFirestore());
        }
      }
    });
  }
}
