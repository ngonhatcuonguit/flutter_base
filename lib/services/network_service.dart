import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_base/base/error_reporter.dart';

enum NetworkStatus { connected, offline, unknown }

/// Tracks network interfaces only. The API can still fail on a connected device.
class NetworkService {
  NetworkService(this._connectivity, this._report);

  final Connectivity _connectivity;
  final ErrorReporter _report;

  Stream<NetworkStatus> watch() => Stream<NetworkStatus>.multi((controller) {
    var revision = 0;

    void update(List<ConnectivityResult> interfaces) {
      revision++;
      controller.add(statusOf(interfaces));
    }

    void failed(Object error, StackTrace stack) {
      _report(error, stack);
      controller.add(NetworkStatus.unknown);
    }

    Future<void> refresh() async {
      final current = ++revision;
      try {
        final result = await _connectivity.checkConnectivity();
        if (current == revision) update(result);
      } catch (error, stack) {
        if (current == revision) failed(error, stack);
      }
    }

    final listener = AppLifecycleListener(onResume: refresh);
    final subscription = _connectivity.onConnectivityChanged.listen(
      update,
      onError: failed,
    );
    unawaited(refresh());
    controller.onCancel = () {
      revision++;
      listener.dispose();
      return subscription.cancel();
    };
  }).distinct();

  static NetworkStatus statusOf(List<ConnectivityResult> interfaces) {
    if (interfaces.isEmpty) return NetworkStatus.unknown;
    return interfaces.any((item) => item != ConnectivityResult.none)
        ? NetworkStatus.connected
        : NetworkStatus.offline;
  }
}
