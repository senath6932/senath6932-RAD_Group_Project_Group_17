import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/expense_model.dart';

class ExpenseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> _expenseCollection() {
    final User? user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      throw StateError('You must be logged in to use expense data.');
    }

    final uid = user.uid;
    return _firestore.collection('users').doc(uid).collection('expenses');
  }

  ExpenseModel _expenseFromDoc(QueryDocumentSnapshot<Map<String, dynamic>> doc) {
    return ExpenseModel.fromMap(doc.data(), id: doc.id);
  }

  Future<void> addExpense(ExpenseModel expense) async {
    await _expenseCollection().add(expense.toMap());
  }

  Future<void> updateExpense(String expenseId, ExpenseModel expense) async {
    await _expenseCollection().doc(expenseId).update(expense.toUpdateMap());
  }

  Future<void> deleteExpense(String expenseId) async {
    await _expenseCollection().doc(expenseId).delete();
  }

  Stream<List<ExpenseModel>> watchExpenses() {
    return _expenseCollection().orderBy('date', descending: false).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs.map(_expenseFromDoc).toList(),
        );
  }

  Stream<List<ExpenseModel>> watchExpensesNewestFirst() {
    return _expenseCollection().orderBy('date', descending: true).snapshots().map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs.map(_expenseFromDoc).toList(),
        );
  }

  Stream<List<ExpenseModel>> getExpensesByCategory(String category) {
    final String normalizedCategory = category.trim();

    return _expenseCollection()
        .where('category', isEqualTo: normalizedCategory)
        .limit(50)
        .snapshots()
        .map(
          (QuerySnapshot<Map<String, dynamic>> snapshot) => snapshot.docs.map(_expenseFromDoc).toList(),
        );
  }
}
