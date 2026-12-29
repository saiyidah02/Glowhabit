
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfileService {

  final FirebaseAuth _auth = FirebaseAuth.instance;

  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;


  String? get currentUserId {
    return _auth.currentUser?.uid;
  }


  Future<void> createOrUpdateUserProfile() async {

    final User? user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    final DocumentReference<Map<String, dynamic>> userDoc =
        _firestore.collection('users').doc(user.uid);

    final DocumentSnapshot<Map<String, dynamic>> snapshot =
        await userDoc.get();

    final Map<String, dynamic> userData = {

      'uid': user.uid,

      'name': user.displayName ?? '',

      'email': user.email ?? '',

      // 'photoURL': user.photoURL,

      'updatedAt': FieldValue.serverTimestamp(),
    };


    if (!snapshot.exists) {

      await userDoc.set({

        ...userData,

        'subscriptionStatus': 'free',

        'createdAt': FieldValue.serverTimestamp(),

      });

    } else {

      await userDoc.set(
        userData,
        SetOptions(merge: true),
      );
    }
  }


  Stream<DocumentSnapshot<Map<String, dynamic>>>
      getUserProfile() {

    final User? user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    return _firestore
        .collection('users')
        .doc(user.uid)
        .snapshots();
  }


  Future<void> updateUserName(String newName) async {

    final User? user = _auth.currentUser;

    if (user == null) {
      throw Exception('No authenticated user found.');
    }

    // name in euthentication
    await user.updateDisplayName(newName);

    await user.reload();

    final User? updatedUser = _auth.currentUser;

    if (updatedUser == null) {
      throw Exception('Unable to retrieve updated user.');
    }

    // name in firestore
    await _firestore
        .collection('users')
        .doc(updatedUser.uid)
        .set({

      'name': updatedUser.displayName ?? newName,

      'updatedAt': FieldValue.serverTimestamp(),

    }, SetOptions(merge: true));
  }

}
