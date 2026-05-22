import 'package:flutter/foundation.dart';

/// View state enum for managing UI states.
enum ViewState { idle, loading, success, error }

/// Base ViewModel class that feature ViewModels can extend.
abstract class BaseViewModel extends ChangeNotifier {
  ViewState _state = ViewState.idle;
  String? _errorMessage;

  ViewState get state => _state;
  String? get errorMessage => _errorMessage;
  bool get isLoading => _state == ViewState.loading;
  bool get hasError => _state == ViewState.error;

  @protected
  void setLoading() {
    _state = ViewState.loading;
    _errorMessage = null;
    notifyListeners();
  }

  @protected
  void setSuccess() {
    _state = ViewState.success;
    _errorMessage = null;
    notifyListeners();
  }

  @protected
  void setError([String? message]) {
    _state = ViewState.error;
    _errorMessage = message;
    notifyListeners();
  }

  @protected
  void setIdle() {
    _state = ViewState.idle;
    _errorMessage = null;
    notifyListeners();
  }

  void onInit() {}
}
