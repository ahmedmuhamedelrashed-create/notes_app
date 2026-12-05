import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

/// Connectivity as the app needs it: "is there a network right now".
///
/// The interface exists so tests and the sync layer never touch the plugin.
abstract interface class ConnectivityService {
  Future<bool> isOnline();

  /// Emits on every connectivity change; the value is the current state.
  Stream<bool> get onStatusChanged;
}

class ConnectivityPlusService implements ConnectivityService {
  ConnectivityPlusService([Connectivity? connectivity])
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> isOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _hasNetwork(results);
  }

  @override
  Stream<bool> get onStatusChanged {
    return _connectivity.onConnectivityChanged.map(_hasNetwork).distinct();
  }

  static bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}
