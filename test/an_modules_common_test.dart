import 'dart:async';

import 'package:an_lifecycle_cancellable/an_lifecycle_cancellable.dart';
import 'package:an_modules/an_modules.dart';
import 'package:an_modules_common/an_modules_common.dart';
import 'package:an_viewmodel/an_viewmodel.dart';
import 'package:anlifecycle/anlifecycle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _TestViewModel extends ViewModel {
  SharedPreferences get prefs => sharedPreferences;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('config defaults', () {
    test('default config values match expectations', () {
      const debugConfigs = AppDebugConfigs();
      expect(debugConfigs.debugShowMaterialGrid, isFalse);
      expect(debugConfigs.showPerformanceOverlay, isFalse);
      expect(debugConfigs.checkerboardRasterCacheImages, isFalse);
      expect(debugConfigs.checkerboardOffscreenLayers, isFalse);
      expect(debugConfigs.showSemanticsDebugger, isFalse);
      expect(debugConfigs.debugShowCheckedModeBanner, isTrue);

      const navConfigs = AppNavigatorConfigs();
      expect(navConfigs.navigatorKey, isNull);
      expect(navConfigs.initialRoute, isNull);
      expect(navConfigs.onGenerateInitialRouteName, isNull);
      expect(navConfigs.onUnknownRoute, isNotNull);
      expect(navConfigs.navigatorObservers, isEmpty);

      const themeConfigs = AppThemeConfigs();
      expect(themeConfigs.themeMode, ThemeMode.system);
      expect(themeConfigs.themeAnimationDuration, kThemeAnimationDuration);
      expect(themeConfigs.themeAnimationCurve, Curves.linear);

      const localizationConfigs = AppLocalizationConfigs();
      expect(localizationConfigs.supportedLocales,
          const <Locale>[Locale('en', 'US')]);

      const appConfigs = AppConfigs();
      expect(appConfigs.title, isEmpty);
      expect(appConfigs.builder, isNull);
      expect(appConfigs.initializing, isA<Widget>());
    });
  });

  group('ModuleCommon and ModularApp integration', () {
    testWidgets(
      'registers in core container, shows initializing, exposes SharedPreferences and app scope, and routes pages',
      (tester) async {
        SharedPreferences.setMockInitialValues({'greeting': 'hello'});

        final coreGate = Completer<void>();

        ModuleCommon.registerWith();
        final coreContainer = Module.getModuleContainer(kCoreContainerId);
        expect(coreContainer, isNotNull);
        expect(coreContainer!.hasModule('an_modules_common'), isTrue);
        expect(Module.app.hasModule('an_modules_common'), isFalse);

        // Registering twice in core should be rejected.
        expect(() => ModuleCommon.registerWith(), throwsStateError);

        // Add a gated core module so we can verify initializing UI before completion.
        Module.registerModule(
          containerId: kCoreContainerId,
          module: Module(
            name: 'test_core_gate',
            initializerExecutor: (_) => coreGate.future,
          ),
        );

        SharedPreferences? homeLifecyclePrefs;
        SharedPreferences? vmPrefs;
        LifecycleAppOwnerState? homeAppScope;
        LifecycleAppOwnerState? detailAppScope;
        String? greeting;

        Module.registerModule(
          module: Module(
            name: 'test_app_module',
            pages: {
              '/': (_) => Builder(
                    builder: (context) {
                      final lifecycle = Lifecycle.of(context, listen: false);
                      homeAppScope = lifecycle.findAppScope();
                      homeLifecyclePrefs = lifecycle.sharedPreferences;
                      expect(lifecycle.getAppExtData(),
                          same(homeAppScope!.extData));

                      final vm = lifecycle.viewModels(
                        factory: () => _TestViewModel(),
                      );
                      vmPrefs = vm.prefs;
                      greeting = homeLifecyclePrefs!.getString('greeting');

                      return Scaffold(
                        body: Column(
                          children: [
                            Text('home:$greeting'),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed('/detail');
                              },
                              child: const Text('go_detail'),
                            ),
                            TextButton(
                              onPressed: () {
                                Navigator.of(context).pushNamed('/missing');
                              },
                              child: const Text('go_missing'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
              '/detail': (_) => Builder(
                    builder: (context) {
                      final lifecycle = Lifecycle.of(context, listen: false);
                      detailAppScope = lifecycle.findAppScope();
                      final count = lifecycle.sharedPreferences.getInt('count');
                      return Scaffold(
                        body: Text('detail:$count'),
                      );
                    },
                  ),
            },
          ),
        );

        await tester.pumpWidget(
          const ModularApp(
            configs: AppConfigs(
              title: 'Test Modular App',
              initializing: Scaffold(body: Text('loading...')),
            ),
            debugConfigs: AppDebugConfigs(
              debugShowCheckedModeBanner: false,
            ),
            themeConfigs: AppThemeConfigs(),
            navigatorConfigs: AppNavigatorConfigs(
              initialRoute: '/',
            ),
            localizationConfigs: AppLocalizationConfigs(),
          ),
        );

        // Waiting for core initializer to finish.
        await tester.pump();
        expect(find.text('loading...'), findsOneWidget);
        expect(find.text('home:hello'), findsNothing);

        // Complete core gate and allow async initialization to finish.
        coreGate.complete();
        await tester.pumpAndSettle();

        expect(find.text('home:hello'), findsOneWidget);
        expect(homeAppScope, isNotNull);
        expect(homeAppScope!.lifecycle.parent, isNull);
        expect(homeLifecyclePrefs, isNotNull);
        expect(vmPrefs, same(homeLifecyclePrefs));

        // Verify persisted write is visible across routes.
        await homeLifecyclePrefs!.setInt('count', 42);
        await tester.tap(find.text('go_detail'));
        await tester.pumpAndSettle();

        expect(find.text('detail:42'), findsOneWidget);
        expect(detailAppScope, same(homeAppScope));

        // Navigate back and hit default onUnknownRoute page.
        Navigator.of(tester.element(find.text('detail:42'))).pop();
        await tester.pumpAndSettle();

        await tester.tap(find.text('go_missing'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Can not find route'), findsOneWidget);
      },
    );
  });
}
