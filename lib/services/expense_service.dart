import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseService {
  final _firestore = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get uid => _auth.currentUser!.uid;

  Future<void> addExpense(String title, double amount, String category, String type) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .add({
      'title': title,
      'amount': amount,
      'category': category,
      'type': type,
      'date': Timestamp.now(),
    });
  }

  Stream<QuerySnapshot> getExpenses() {
    return _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots();
  }

  Future<void> deleteExpense(String id) async {
    await _firestore
        .collection('users')
        .doc(uid)
        .collection('expenses')
        .doc(id)
        .delete();
  }
}
