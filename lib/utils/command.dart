import 'dart:async';
import 'package:flutter/foundation.dart';
import 'result.dart';

typedef CommandAction0<T> = Future<Result<T>> Function();
typedef CommandAction1<T, A> = Future<Result<T>> Function(A);

/// Command Pattern untuk mengelola siklus hidup aksi asinkron pada ViewModel
/// (Idle -> Running -> Completed / Error) tanpa variabel `bool isLoading` manual.
abstract class Command<T> extends ChangeNotifier {
  bool _running = false;
  Result<T>? _result;

  bool get running => _running;
  Result<T>? get result => _result;
  bool get completed => _result is Ok<T>;
  bool get error => _result is Error<T>;

  String? get errorMessage {
    final res = _result;
    if (res is Error<T>) return res.message;
    return null;
  }

  void clearResult() {
    _result = null;
    notifyListeners();
  }

  Future<void> _execute(Future<Result<T>> Function() action) async {
    if (_running) return;
    _running = true;
    _result = null;
    notifyListeners();

    try {
      _result = await action();
    } catch (e) {
      _result = Result.error(e is Exception ? e : Exception(e.toString()));
    } finally {
      _running = false;
      notifyListeners();
    }
  }
}

/// Command tanpa argumen (misalnya `loadTeams`, `refreshProfile`).
class Command0<T> extends Command<T> {
  Command0(this._action);
  final CommandAction0<T> _action;

  Future<void> execute() => _execute(_action);
}

/// Command dengan 1 argumen (misalnya `deleteTeam(id)`, `login(params)`).
class Command1<T, A> extends Command<T> {
  Command1(this._action);
  final CommandAction1<T, A> _action;

  Future<void> execute(A argument) => _execute(() => _action(argument));
}
