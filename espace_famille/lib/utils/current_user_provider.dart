import 'dart:async';
import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/household_service.dart';
import 'package:espace_famille/services/member_service.dart';
import 'package:espace_famille/services/network_monitor.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

class CurrentUserProvider with ChangeNotifier {
  ///Subscriptions
  StreamSubscription<User?>? _authSub;
  StreamSubscription<bool>? _netSub;

  ///Context properties
  Member? _member;
  Member? get member => _member;
  List<Household> _households = [];
  Household? get household => _getHousehold();
  List<Household> _householdsUserIncluded = [];
  List<Household> get getAllHouseHoldsUserIncluded => _householdsUserIncluded;
  List<Household> get getAllHouseHolds => _households;
  bool _initialWaiting = true;
  bool get initialWaiting => _initialWaiting;

  ///Connection check properties
  final NetworkMonitor _networkMonitor = NetworkMonitor();
  bool _connectionCheck = true;
  bool get connectionCheck => _connectionCheck;

  CurrentUserProvider() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) async {
      //everytime there is a change on auth, _initialWaiting is activated
      _initialWaiting = true;
      notifyListeners();

      if (user == null) {
        _member = null;
        _householdsUserIncluded = [];
        _households = [];
      } else {
        await setCurrentUser(user);
      }
      _initialWaiting = false;
      notifyListeners();
    });

    _networkMonitor.startListening();

    _netSub = _networkMonitor.onConnectionChange.listen((isConnected) {
      _connectionCheck = isConnected;
      notifyListeners();
    });
  }

  @override
  void dispose() {
    _authSub?.cancel();
    _netSub?.cancel();
    _networkMonitor.stopListening();
    super.dispose();
  }

  Future<void> setCurrentUser(User user) async {
    _member = await MemberService().getMember(user.uid);
    _households = await HouseholdService().getMemberHouseholds(memberId: user.uid);
    // [_householdsUserIncluded] is a property used to display household groceries
    // at the sametime as user's household.
    _householdsUserIncluded = await HouseholdService().getMemberHouseholds(memberId: user.uid, includeUser: true);
    notifyListeners();
  }

  Future<void> clear() async {
    await FirebaseAuth.instance.signOut();
  }

  Household? _getHousehold() {
    if (_households.isEmpty) {
      return null;
    }
    return _households.first;
  }
}
