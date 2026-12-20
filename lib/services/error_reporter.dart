import 'package:flutter/foundation.dart';
import 'package:flutter_base/base/error_reporter.dart';

void reportError(Object error, StackTrace stack) {
  if (kDebugMode) {
    debugPrintStack(label: error.runtimeType.toString(), stackTrace: stack);
  }
}

void installErrorHandlers(ErrorReporter report) {
  FlutterError.onError = (details) {
    if (kDebugMode) FlutterError.presentError(details);
    report(details.exception, details.stack ?? StackTrace.current);
  };
  PlatformDispatcher.instance.onError = (error, stack) {
    report(error, stack);
    return true;
  };
}
