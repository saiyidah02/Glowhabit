import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';

import '../models/vanity_product.dart';
import '../services/vanity_reminders.dart';

class VanityShelfProvider extends ChangeNotifier {
  VanityShelfProvider() {
    if (_demoMode) {
      loading = false;
    } else {
      _auth = FirebaseAuth.instance.authStateChanges().listen(_setUser);
    }
    _dateTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      final today = DateTime.now();
      if (today.day == _date.day &&
          today.month == _date.month &&
          today.year == _date.year)
        return;
      _date = today;
      notifyListeners();
    });
  }

  final _reminders = VanityReminders();
  static const _demoMode = bool.fromEnvironment('VANITY_DEMO');
  StreamSubscription<User?>? _auth;
  int _nextDemoId = 0;
  late final Timer _dateTimer;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>?
  _productsSubscription;
  String? _uid;
  List<VanityProduct> _products = [];
  DateTime _date = DateTime.now();
  bool loading = true;
  String? error;

  bool get canUseShelf => _demoMode || _uid != null;
  List<VanityProduct> get active =>
      _products.where((p) => !p.isDeleted).toList();
  List<VanityProduct> get deleted =>
      _products.where((p) => p.isDeleted).toList();
  List<VanityProduct> get expiryAlerts {
    final now = DateTime.now();
    return active
        .where((p) => p.daysLeft(now) <= VanityProduct.warningDays)
        .toList();
  }

  CollectionReference<Map<String, dynamic>> _collection(String uid) =>
      FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .collection('vanityProducts');

  void _setUser(User? user) {
    _productsSubscription?.cancel();
    final uid = user?.uid;
    _uid = uid;
    _products = [];
    error = null;
    loading = uid != null;
    notifyListeners();
    if (uid == null) {
      _reminders.sync(null, const []);
      return;
    }
    _productsSubscription = _collection(uid).snapshots().listen(
      (snapshot) {
        if (_uid != uid) return;
        _products =
            snapshot.docs
                .map((doc) => VanityProduct.fromFirestore(doc.id, doc.data()))
                .toList()
              ..sort((a, b) => a.expiry.compareTo(b.expiry));
        loading = false;
        error = null;
        if (!snapshot.metadata.isFromCache || _products.isNotEmpty) {
          _reminders.sync(uid, active);
        }
        notifyListeners();
      },
      onError: (Object problem) {
        if (_uid != uid) return;
        loading = false;
        error =
            problem is FirebaseException && problem.code == 'permission-denied'
            ? 'Vanity Shelf access was denied. Check the Firestore rules.'
            : 'Could not load your products. Please try again.';
        notifyListeners();
      },
    );
  }

  void retry() => _setUser(FirebaseAuth.instance.currentUser);

  Future<void> add(VanityProduct product) async {
    if (_demoMode) {
      _products.add(VanityProduct.fromFirestore(
        'demo-${_nextDemoId++}',
        Map<String, dynamic>.from(product.toFirestore()),
      ));
      _products.sort((a, b) => a.expiry.compareTo(b.expiry));
      notifyListeners();
      return;
    }
    final uid = _uid;
    if (uid == null) throw StateError('Please sign in to save products.');
    await _collection(uid).add(product.toFirestore());
    try {
      await _reminders.requestPermission();
      if (_uid == uid) _reminders.sync(uid, active);
    } catch (error) {
      debugPrint('GlowHabit notification permission was unavailable: $error');
    }
  }

  Future<void> setDeleted(VanityProduct product, bool deleted) async {
    if (_demoMode) {
      final index = _products.indexWhere((item) => item.id == product.id);
      if (index == -1) return;
      _products[index] = VanityProduct.fromFirestore(product.id, {
        ...product.toFirestore(),
        'isDeleted': deleted,
      });
      notifyListeners();
      return;
    }
    final uid = _uid;
    if (uid == null) throw StateError('Please sign in to update products.');
    await _collection(uid).doc(product.id).update({'isDeleted': deleted});
  }

  @override
  void dispose() {
    _auth?.cancel();
    _productsSubscription?.cancel();
    _dateTimer.cancel();
    super.dispose();
  }
}
