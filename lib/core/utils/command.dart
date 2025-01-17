import 'dart:developer';

import 'package:flutter/cupertino.dart';
import 'package:pfc_app/core/utils/result.dart';

abstract class Command<TSuccess, TFailure> extends ChangeNotifier {
  bool get isRunning => _isRunning;

  bool get isSuccess => _result is Success;
  bool get isFailure => _result is Failure;

  Result<TSuccess, TFailure>? _result;
  bool _isRunning = false;

  Future<void> _execute(
      Future<Result<TSuccess, TFailure>> Function() action) async {
    if (isRunning) {
      return;
    }
    log("_logInWithGoogle", name: "AuthViewModel");

    _isRunning = true;
    _result = null;
    notifyListeners();

    _result = await action();
    _isRunning = false;
    notifyListeners();
  }
}

class Command0<TSuccess, TFailure> extends Command<TSuccess, TFailure> {
  final Future<Result<TSuccess, TFailure>> Function() _action;

  Command0(this._action);
  Future<void> execute() => _execute(_action);
}

class Command1<TSuccess, TFailure, TParam1>
    extends Command<TSuccess, TFailure> {
  final Future<Result<TSuccess, TFailure>> Function(TParam1) _action;

  Command1(this._action);
  Future<void> execute(TParam1 param1) => _execute(() => _action(param1));
}

class Command2<TSuccess, TFailure, TParam1, TParam2>
    extends Command<TSuccess, TFailure> {
  final Future<Result<TSuccess, TFailure>> Function(TParam1, TParam2, TParam2)
      _action;

  Command2(this._action);
  Future<void> execute(TParam1 param1, TParam2 param2, TParam2 param3) =>
      _execute(() => _action(param1, param2, param3));
}
