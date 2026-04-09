import 'package:cloud_firestore/cloud_firestore.dart';

class DatabaseService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveLevel(String uid, String name, int level) async {
    await _db.collection('players').doc(uid).set({
      'playerName': name,
      'completedLevel': level,
      'lastPlayed': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}