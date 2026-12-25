## 1.1.1

* Move `_isRegistered = true` after `initSharedPreferences` completes so initialization retries cleanly if no active `BuildContext` is available.
* Upgrade `an` series dependencies (`cancellable`, `anlifecycle`, `an_lifecycle_cancellable`, `an_viewmodel`, `remember`, `an_modules`) and add `an_state`, `an_toast`, `an_dialogs`, and `an_logger`.
* Add unit and widget tests for `ModuleCommon`, `ModularApp`, `LifecycleAppScopeExt`, and `SharedPreferences` extensions.
* Improve `README.md` documentation.

## 1.1.0

* Placed in CoreContainer by default.

## 1.0.0

* Package initialization.
