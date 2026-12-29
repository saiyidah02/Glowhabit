import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? get currentUserId => _auth.currentUser?.uid;

  // Kept under the original method name for compatibility with other screens.
  // Create a profile only when it does not exist; never overwrite an
  // existing user's name, photo, membership or timestamps at login.
  Future<void> createOrUpdateUserProfile() async {
    final user = _auth.currentUser;
    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    final userDoc = _firestore.collection('users').doc(user.uid);
    // Returning users with a cached profile can start even when offline.
    // Never use an absent cached document as evidence that the user is new.
    try {
      final cached = await userDoc.get(
        const GetOptions(source: Source.cache),
      );
      if (cached.exists) return;
    } catch (_) {
      // No cached profile yet; fall back to the normal Firestore read.
    }

    final snapshot = await userDoc.get();
    if (snapshot.exists) return;

    // A transaction prevents two sessions from creating the same profile
    // and resetting an existing subscription to free.
    await _firestore.runTransaction<void>((transaction) async {
      final latest = await transaction.get(userDoc);
      if (latest.exists) return;
      if (_auth.currentUser?.uid != user.uid) {
        throw StateError('The active account has changed.');
      }

      transaction.set(userDoc, {
        'uid': user.uid,
        'name': user.displayName ?? '',
        'email': user.email ?? '',
        if (user.photoURL?.isNotEmpty == true) 'photoURL': user.photoURL!,
        'subscriptionStatus': 'free',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    });
  }

  Stream<DocumentSnapshot<Map<String, dynamic>>> getUserProfile() {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    return _firestore.collection('users').doc(user.uid).snapshots();
  }

  Future<void> updateUserName(String newName) async {
    final user = _auth.currentUser;

    if (user == null) {
      throw StateError('No authenticated user found.');
    }

    await user.updateDisplayName(newName);
    await user.reload();

    final updatedUser = _auth.currentUser;

    if (updatedUser == null || updatedUser.uid != user.uid) {
      throw StateError('The active account has changed.');
    }

    await _firestore.collection('users').doc(updatedUser.uid).set({
      'name': updatedUser.displayName ?? newName,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
