import 'dart:async';

import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

import '../services/network_monitor.dart';

class CurrentUserProvider with ChangeNotifier {
  ///Subscriptions
  StreamSubscription<User?>? _authSub;
  StreamSubscription<bool>? _netSub;

  ///Context properties
  User? _user;
  User? get user => _user;
  List<Household> _households = [];
  String? get householdId => _getHouseholdId();
  List<Household> _householdsUserIncluded = [];
  List<Household> get getAllHouseHoldsUserIncluded => _householdsUserIncluded;
  List<Household> get getAllHouseHolds => _households;
  String? _lastSelectedhouseholdId;
  bool _initialWaiting = true;
  bool get initialWaiting => _initialWaiting;

  ///Connection check properties
  final NetworkMonitor _networkMonitor = NetworkMonitor();
  bool _connectionCheck = true;
  bool get connectionCheck => _connectionCheck;

  CurrentUserProvider() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _user = null;
        _householdsUserIncluded = [];
        _households = [];
        notifyListeners();
      } else {
        setCurrentUser(user);
      }
      _initialWaiting = false;
    });

    _networkMonitor.startListening();

    _netSub = _networkMonitor.onConnectionChange.listen((isConnected) {
      _connectionCheck = isConnected;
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
    _user = user;
    _households = await SharedService().getUserhouseholds(userId: user.uid);
    _householdsUserIncluded = await SharedService()
        .getUserhouseholds(userId: user.uid, includeUser: true);
    _lastSelectedhouseholdId =
        await SharedService().getLastSelectedHouseholdId(user.uid);
    notifyListeners();
  }

  Future<void> clear() async {
    await FirebaseAuth.instance.signOut();
  }

  String? _getHouseholdId() {
    if (_households.isEmpty) {
      return null;
    }

    if (_lastSelectedhouseholdId == null) {
      return _households.first.id;
    }

    return _lastSelectedhouseholdId;
  }
}
