# an_modules_common

Common utility extensions and bootstrap widgets for [`an_modules`](https://pub.dev/packages/an_modules).

It integrates [`an_modules`](https://pub.dev/packages/an_modules), [`anlifecycle`](https://pub.dev/packages/anlifecycle), [`an_viewmodel`](https://pub.dev/packages/an_viewmodel), [`an_state`](https://pub.dev/packages/an_state), [`an_toast`](https://pub.dev/packages/an_toast), [`an_dialogs`](https://pub.dev/packages/an_dialogs), [`an_logger`](https://pub.dev/packages/an_logger), and [`shared_preferences`](https://pub.dev/packages/shared_preferences) out of the box, with automatic plugin registration into the `core` container across all Flutter platforms.

## Features

- **Auto-registered core module (`ModuleCommon`)**: Automatically registered in `kCoreContainerId` via Flutter's plugin mechanism across Android, iOS, Web, Windows, macOS, Linux, and Fuchsia.
- **Modular app entry (`runModularApp` / `ModularApp`)**: Wraps `MaterialApp` with `LifecycleApp`, `LifecycleNavigatorObserver.hookMode()`, `Module.app.generateRouteFactory`, and `AppInitializer.builder`.
- **SharedPreferences initialization & extensions**: Initializes `SharedPreferences` during `core` startup and exposes it directly on `ILifecycle` and `ViewModel`.
- **App scope lookup (`LifecycleAppScopeExt`)**: Quickly locate the root `LifecycleAppOwnerState` and its `LiveExtData` from any `ILifecycle`.

## Installation

Add `an_modules_common` to your `pubspec.yaml`:

```yaml
dependencies:
  an_modules_common: ^1.1.1
```

Then run:

```bash
flutter pub get
```

## Quick Start

Use `runModularApp` to start a modularized Flutter application:

```dart
import 'package:an_modules_common/an_modules_common.dart';
import 'package:flutter/material.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runModularApp(
    configs: const AppConfigs(
      title: 'Modular Demo',
      initializing: Initializing(),
    ),
    themeConfigs: AppThemeConfigs(
      theme: ThemeData.light(),
      darkTheme: ThemeData.dark(),
    ),
    navigatorConfigs: const AppNavigatorConfigs(
      initialRoute: '/',
    ),
  );
}

class Initializing extends StatelessWidget {
  const Initializing({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }
}
```

### Configuration Classes

`runModularApp` and `ModularApp` accept grouped configuration objects for `MaterialApp`:

- `AppConfigs`: `title`, `onGenerateTitle`, `color`, `restorationScopeId`, `scrollBehavior`, `builder`, and `initializing`.
- `AppNavigatorConfigs`: `navigatorKey`, `initialRoute`, `onGenerateInitialRouteName`, `onUnknownRoute`, and `navigatorObservers`.
- `AppThemeConfigs`: `theme`, `darkTheme`, `highContrastTheme`, `highContrastDarkTheme`, `themeMode`, `themeAnimationDuration`, and `themeAnimationCurve`.
- `AppLocalizationConfigs`: `locale`, `localizationsDelegates`, `localeListResolutionCallback`, `localeResolutionCallback`, and `supportedLocales`.
- `AppDebugConfigs`: `showPerformanceOverlay`, `checkerboardRasterCacheImages`, `checkerboardOffscreenLayers`, `showSemanticsDebugger`, `debugShowCheckedModeBanner`, and `debugShowMaterialGrid`.

## Usage

### Access `SharedPreferences` from `ILifecycle` or `ViewModel`

Because `ModuleCommon` initializes `SharedPreferences` in the `core` container and stores it in the root `LifecycleApp` `extData`, you can access it synchronously once app initialization completes:

```dart
// Inside a widget with access to ILifecycle
final prefs = Lifecycle.of(context, listen: false).sharedPreferences;
final token = prefs.getString('token');

// Inside a ViewModel
class MyViewModel extends ViewModel {
  String? get token => sharedPreferences.getString('token');
}
```

### Access App Scope `LiveExtData`

```dart
final appScope = Lifecycle.of(context, listen: false).findAppScope();
final appExtData = Lifecycle.of(context, listen: false).getAppExtData();
```

> **Note:** `ModuleCommon` expects a `LifecycleApp` ancestor when the `core` container initializes. When using `ModularApp` / `runModularApp` this is already configured automatically. If you mount `ModuleContainerInitializer` directly outside `ModularApp`, ensure `LifecycleApp` wraps the widget tree that triggers `core` initialization.

## Additional Information

- [an_modules](https://pub.dev/packages/an_modules)
- [anlifecycle](https://pub.dev/packages/anlifecycle)
- [cancellable](https://pub.dev/packages/cancellable)
- [an_lifecycle_cancellable](https://pub.dev/packages/an_lifecycle_cancellable)
- [an_viewmodel](https://pub.dev/packages/an_viewmodel)
- [an_state](https://pub.dev/packages/an_state)
- [an_toast](https://pub.dev/packages/an_toast)
- [an_dialogs](https://pub.dev/packages/an_dialogs)
- [an_logger](https://pub.dev/packages/an_logger)
- [remember](https://pub.dev/packages/remember)
