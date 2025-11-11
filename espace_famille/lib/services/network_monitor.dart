import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkMonitor {
  final StreamController<bool> _connectionController =
      StreamController<bool>.broadcast();

  Stream<bool> get onConnectionChange => _connectionController.stream;

  StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Démarre l'écoute continue de la connectivité réseau
  void startListening() {
    // Évite de démarrer plusieurs écoutes
    _subscription ??= Connectivity()
        .onConnectivityChanged
        .listen((List<ConnectivityResult> results) async {
      final hasInternet = await _verifyInternet(results);
      _connectionController.add(hasInternet);
    });

    // vérifier immédiatement l’état au démarrage
    _initCheck();
  }

  /// Stoppe le listener proprement
  void stopListening() {
    _subscription?.cancel();
    _subscription = null;
  }

  /// Vérifie l’accès réel à Internet (similaire à ta méthode originale)
  Future<bool> _verifyInternet(List<ConnectivityResult> results) async {
    if (results.contains(ConnectivityResult.none)) {
      return false;
    }

    try {
      final lookup = await InternetAddress.lookup('google.com');
      return lookup.isNotEmpty && lookup.first.rawAddress.isNotEmpty;
    } on SocketException {
      return false;
    }
  }

  /// Vérifie immédiatement l’état initial au démarrage
  Future<void> _initCheck() async {
    final results = await Connectivity().checkConnectivity();
    final hasInternet = await _verifyInternet(results);
    _connectionController.add(hasInternet);
  }
}
