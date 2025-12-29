import 'package:flutter/foundation.dart';

class ButtonsBusyGate extends ChangeNotifier {
  bool _busy = false;
  bool get busy => _busy;

  bool tryLock() {
    if (_busy) return false;
    _busy = true;
    notifyListeners();
    return true;
  }

  void unlock() {
    if (!_busy) return;
    _busy = false;
    notifyListeners();
  }

  Future<void> run(Future<void> Function() action) async {
    if (!tryLock()) return;
    try {
      await action();
    } finally {
      unlock(); // garantit le reset même en cas d'erreur
    }
  }
}
