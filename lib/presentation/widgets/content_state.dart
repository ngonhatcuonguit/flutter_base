import 'package:flutter/material.dart';
import 'package:flutter_base/l10n/l10n.dart';

/// Shared placeholders for async screens and lists.
class ContentState extends StatelessWidget {
  const ContentState.loading({super.key})
    : message = null,
      onRetry = null,
      _loading = true;
  const ContentState.empty({super.key, this.message})
    : onRetry = null,
      _loading = false;
  const ContentState.error({
    super.key,
    this.message,
    required VoidCallback this.onRetry,
  }) : _loading = false;

  final bool _loading;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    if (_loading) return const Center(child: CircularProgressIndicator());
    final retry = onRetry;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              retry == null ? Icons.inbox_outlined : Icons.error_outline,
              size: 40,
            ),
            const SizedBox(height: 12),
            Text(
              message ??
                  (retry == null ? context.l10n.empty : context.l10n.loadError),
              textAlign: TextAlign.center,
            ),
            if (retry != null)
              TextButton(onPressed: retry, child: Text(context.l10n.retry)),
          ],
        ),
      ),
    );
  }
}
