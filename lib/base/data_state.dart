/// Exhaustive results for repositories. No Flutter or HTTP dependencies.
sealed class DataState<T> {
  const DataState();
}

final class DataSuccess<T> extends DataState<T> {
  const DataSuccess(this.data);
  final T data;
}

final class DataFailed<T> extends DataState<T> {
  const DataFailed(this.reason, {this.statusCode});
  final Failure reason;
  final int? statusCode;
}

enum Failure {
  configuration,
  unavailable,
  timeout,
  unauthorized,
  forbidden,
  notFound,
  rateLimited,
  server,
  rejected,
  invalidData,
  cancelled,
  storage,
  unexpected,
}
