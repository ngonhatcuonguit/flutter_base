import 'package:flutter/material.dart';
import 'package:flutter_base/l10n/l10n.dart';
import 'package:flutter_base/services/network_service.dart';

/// Keep the navigator mounted and tappable when connectivity changes.
class NetworkStatusBanner extends StatelessWidget {
  const NetworkStatusBanner({
    super.key,
    required this.status,
    required this.child,
  });

  final Stream<NetworkStatus> status;
  final Widget child;

  @override
  Widget build(BuildContext context) => StreamBuilder<NetworkStatus>(
    stream: status,
    builder: (context, snapshot) {
      final offline = snapshot.data == NetworkStatus.offline;
      final colors = Theme.of(context).colorScheme;
      return Column(
        children: [
          if (offline)
            Material(
              color: colors.errorContainer,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Semantics(
                    liveRegion: true,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cloud_off_outlined,
                          size: 18,
                          color: colors.onErrorContainer,
                        ),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            context.l10n.offline,
                            style: TextStyle(color: colors.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Expanded(
            child: MediaQuery.removePadding(
              context: context,
              removeTop: offline,
              child: child,
            ),
          ),
        ],
      );
    },
  );
}
