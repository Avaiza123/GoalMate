import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

import 'package:flutter/material.dart';
import 'package:get/get_state_manager/src/simple/get_controllers.dart';

enum RequestState { Start, Loading, Success, Error }

class BaseViewModel extends GetxController {
  RequestState _requestState = RequestState.Start;
  String? _errorMessage;
  bool _isInProcess = false;

  RequestState get requestState => _requestState;
  String? get errorMessage => _errorMessage;
  bool get isInProcess => _isInProcess;

  void requestStarted({bool withProgress = true}) {
    if (!_isInProcess) {
      _isInProcess = true;
      _requestState = RequestState.Loading;

      // Show loader if needed
      if (withProgress) {
        // AppFullScreenLoader.openLoadingDialog();
      }

      notifyChildrens();
    }
  }

  void requestFinished({bool withProgress = true}) {
    _isInProcess = false;
    _requestState = RequestState.Success;

    if (withProgress) {
      // AppFullScreenLoader.stopLoading();
    }

    notifyChildrens();
  }

  void requestFinishedWithError(String error, {bool withProgress = true}) {
    _isInProcess = false;
    _requestState = RequestState.Error;
    _errorMessage = error;

    if (withProgress) {
      // AppFullScreenLoader.stopLoading();
    }

    notifyChildrens();
  }

  Future<void> handleRequest<T>({
    required Future<T> Function() call,
    required Function(T result) onSuccess,
    Function(Object error)? onError,
    bool defaultErrorHandling = true,
    bool withProgress = true,
  }) async {
    requestStarted(withProgress: withProgress);

    try {
      T result = await call();
      requestFinished(withProgress: withProgress);
      onSuccess(result);
    } catch (e) {
      requestFinishedWithError(e.toString(), withProgress: withProgress);
      if (defaultErrorHandling) {
        showError("Error", e.toString());
      }
      onError?.call(e);
    }
  }

  void showError(String? title, String? message) {
    // Show snackbar/dialog or log error
    // e.g. AppToastManager.showErrorToast(message ?? "Unknown error");
  }

  void showSuccess(String? title, String? message) {
    // AppToastManager.showSuccessToast(message: message ?? "Success");
  }
}

