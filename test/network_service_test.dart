import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_base/services/network_service.dart';
import 'package:flutter_test/flutter_test.dart';

class _Connectivity extends Fake implements Connectivity {
  final initial = Completer<List<ConnectivityResult>>();
  final changes = StreamController<List<ConnectivityResult>>();

  @override
  Future<List<ConnectivityResult>> checkConnectivity() => initial.future;

  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

void main() {
  test('distinguishes unavailable status and multiple interfaces', () {
    expect(NetworkService.statusOf([]), NetworkStatus.unknown);
    expect(
      NetworkService.statusOf([ConnectivityResult.none]),
      NetworkStatus.offline,
    );
    expect(
      NetworkService.statusOf([
        ConnectivityResult.vpn,
        ConnectivityResult.wifi,
      ]),
      NetworkStatus.connected,
    );
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'ignores stale checks, deduplicates changes and releases listeners',
    () async {
      final connectivity = _Connectivity();
      final events = <NetworkStatus>[];
      final service = NetworkService(connectivity, (_, _) {});
      final subscription = service.watch().listen(events.add);
      connectivity.changes.add([ConnectivityResult.wifi]);
      await Future<void>.delayed(Duration.zero);
      connectivity.initial.complete([ConnectivityResult.none]);
      connectivity.changes.add([ConnectivityResult.mobile]);
      await Future<void>.delayed(Duration.zero);
      expect(events, [NetworkStatus.connected]);
      await subscription.cancel();
      expect(connectivity.changes.hasListener, isFalse);
      await connectivity.changes.close();
    },
  );
}
