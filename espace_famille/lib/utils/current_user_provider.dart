import 'package:espace_famille/models/transfer_models.dart';
import 'package:espace_famille/services/shared_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';

class CurrentUserProvider with ChangeNotifier {
  User? _user;
  List<Household> _households = [];
  List<Household> _householdsUserIncluded = [];
  String? _lastSelectedhouseholdId;
  bool _initialWaiting = true;

  String? get householdId => _getHouseholdId();
  User? get user => _user;
  bool get initialWaiting => _initialWaiting;
  List<Household> get getAllHouseHoldsUserIncluded => _householdsUserIncluded;
  List<Household> get getAllHouseHolds => _households;

  CurrentUserProvider() {
    FirebaseAuth.instance.authStateChanges().listen((user) {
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
