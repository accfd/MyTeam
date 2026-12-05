/// Sealed class `Result<T>` untuk membungkus hasil operasi asinkron (Ok atau Error)
/// sesuai pola arsitektur Flutter (Compass / PAM).
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok._;
  const factory Result.error(Exception error) = Error._;

  bool get isOk => this is Ok<T>;
  bool get isError => this is Error<T>;

  Ok<T> get asOk => this as Ok<T>;
  Error<T> get asError => this as Error<T>;
}

final class Ok<T> extends Result<T> {
  const Ok._(this.value);
  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

final class Error<T> extends Result<T> {
  const Error._(this.error);
  final Exception error;

  String get message => error.toString().replaceFirst('Exception: ', '');

  @override
  String toString() => 'Result<$T>.error($error)';
}
