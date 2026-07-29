import 'package:flutter/foundation.dart';

enum ViewModelState { idle, loading, error }

abstract class ViewModel extends ChangeNotifier {
  ViewModelState _state = ViewModelState.idle;
  Object? _error;
  StackTrace? _stackTrace;

  ViewModelState get state => _state;
  Object? get error => _error;
  StackTrace? get stackTrace => _stackTrace;
  bool get isLoading => _state == ViewModelState.loading;
  bool get hasError => _state == ViewModelState.error;

  void setState(ViewModelState newState) {
    _state = newState;
    if (newState != ViewModelState.error) {
      _error = null;
      _stackTrace = null;
    }
    notifyListeners();
  }

  void setError(Object error, [StackTrace? stackTrace]) {
    _state = ViewModelState.error;
    _error = error;
    _stackTrace = stackTrace;
    notifyListeners();
  }

  void reset() {
    _state = ViewModelState.idle;
    _error = null;
    _stackTrace = null;
    notifyListeners();
  }
}
