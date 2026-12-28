import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

/// Creates the first virtual profile exactly once.
/// The initial balance and rating are fixed values; existing profiles are
/// never reset when the user signs in again.
class UserProfileService {
  UserProfileService._();

  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static Future<Map<String, dynamic>> ensureProfile(User user) async {
    final reference = _firestore.collection('users').doc(user.uid);

    return _firestore.runTransaction((transaction) async {
      final snapshot = await transaction.get(reference);
      if (snapshot.exists) {
        return snapshot.data()!;
      }

      final profile = <String, dynamic>{
        'uid': user.uid,
        'email': user.email ?? '',
        'displayName': user.displayName ?? 'Jogador',
        'photoUrl': user.photoURL,
        'availablePoints': 1000,
        'rating': 1000,
        'role': 'user',
        'createdAt': FieldValue.serverTimestamp(),
      };
      transaction.set(reference, profile);
      return profile;
    });
  }
}
