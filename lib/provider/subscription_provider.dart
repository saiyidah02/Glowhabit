
import 'package:flutter/material.dart';

// users membership.
// 1. Free or Pro membership status.
// 2. Free trial activation.
// 3. Subscription activation.
// 4. Subscription expiry.
// 5. Subscription cancellation.
//
// ChangeNotifier allows other screens to update
// automatically when membership information changes.

class SubscriptionProvider extends ChangeNotifier {

  // ----------------------------------------------------
  // 1. SUBSCRIPTION VARIABLES
  // ----------------------------------------------------

  // default membership is free
  bool _isPro = false;

  // checks whether the user has already used the free trial.
  bool _hasUsedTrial = false;

  // identifies whether the current Pro access is a free trial.
  bool _isTrial = false;

  // the subscription expiry date.
  DateTime? _expiryDate;


  // ----------------------------------------------------
  // 2. GETTERS
  // Other screens use these getters to read the values.
  // Do not access the private variables directly.
  // ----------------------------------------------------

  // checks whether the user currently has an active Pro membership.
  bool get isPro {
    if (!_isPro || _expiryDate == null) {
      return false;
    }

    // membership is active only before its expiry date.
    return DateTime.now().isBefore(_expiryDate!);
  }

  // checks whether the user has previously used the trial.
  bool get hasUsedTrial => _hasUsedTrial;

  // checks whether the current Pro membership is a trial.
  bool get isTrial => isPro && _isTrial;

  // returns the membership expiry date.
  DateTime? get expiryDate => _expiryDate;


  // ----------------------------------------------------
  // 3. START FREE TRIAL
  // called when the user presses START FREE TRIAL.
  // ----------------------------------------------------

  bool startFreeTrial() {

    // prevent users from activating the trial twice.
    if (_hasUsedTrial || isPro) {
      return false;
    }

    // activate the Pro trial.
    _hasUsedTrial = true;
    _isPro = true;
    _isTrial = true;

    // trial duration
    _expiryDate = DateTime.now().add(
      const Duration(days: 14),
    );

    // notify Pro Screen and Profile Screen to refresh.
    notifyListeners();

    return true;
  }


  // ----------------------------------------------------
  // 4. ACTIVATE DEMO SUBSCRIPTION
  // ----------------------------------------------------

  void activateDemoSubscription() {

    // change membership to PRO.
    _isPro = true;

    // a paid-demo status, not a free trial.
    _isTrial = false;

    // subscription period.
    _expiryDate = DateTime.now().add(
      const Duration(days: 30),
    );

    notifyListeners();
  }


  // ----------------------------------------------------
  // 5. CHECK SUBSCRIPTION EXPIRY
  // Call when checking whether membership has expired.
  // ----------------------------------------------------

  void checkExpiry() {

    // check whether the stored expiry date has passed.
    if (_expiryDate != null &&
        !DateTime.now().isBefore(_expiryDate!)) {

      // return the user to FREE membership.
      _isPro = false;
      _isTrial = false;
      _expiryDate = null;

      // refresh the application interface.
      notifyListeners();
    }
  }


  // ----------------------------------------------------
  // 6. CANCEL SUBSCRIPTION
  // rsed when the user cancels their membership.
  // ----------------------------------------------------

  void cancelSubscription() {

    // reset membership information.
    _isPro = false;
    _isTrial = false;
    _expiryDate = null;

    // update all connected screens.
    notifyListeners();
  }

}
