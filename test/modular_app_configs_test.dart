import 'package:an_modules/an_modules.dart';
import 'package:an_modules_common/an_modules_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
      'ModularApp forwards navigator, theme, localization, and builder configs',
      (tester) async {
    final navigatorKey = GlobalKey<NavigatorState>();
    bool builderCalled = false;
    bool initialRouteGenerated = false;
    bool localeCallbackCalled = false;

    Module.registerModule(
      module: Module(
        name: 'config_test_module',
        pages: {
          '/start': (_) => Builder(
                builder: (context) {
                  return Scaffold(
                    body: Text(
                      'start:${Localizations.localeOf(context).toLanguageTag()}',
                    ),
                  );
                },
              ),
        },
      ),
    );

    await tester.pumpWidget(
      ModularApp(
        configs: AppConfigs(
          title: 'Configured App',
          builder: (context, child) {
            builderCalled = true;
            return MediaQuery(
              data: MediaQuery.of(context),
              child: child!,
            );
          },
          initializing: const SizedBox.shrink(),
        ),
        debugConfigs: const AppDebugConfigs(
          debugShowCheckedModeBanner: false,
        ),
        themeConfigs: AppThemeConfigs(
          themeMode: ThemeMode.dark,
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            useMaterial3: true,
          ),
        ),
        navigatorConfigs: AppNavigatorConfigs(
          navigatorKey: navigatorKey,
          onGenerateInitialRouteName: (_) {
            initialRouteGenerated = true;
            return '/start';
          },
          onUnknownRoute: (settings) => MaterialPageRoute(
            builder: (_) => Text('custom_unknown:${settings.name}'),
          ),
        ),
        localizationConfigs: AppLocalizationConfigs(
          locale: const Locale('en', 'US'),
          localeResolutionCallback: (locale, supportedLocales) {
            localeCallbackCalled = true;
            return supportedLocales.first;
          },
          supportedLocales: const [
            Locale('en', 'US'),
            Locale('en', 'GB'),
          ],
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(initialRouteGenerated, isTrue);
    expect(builderCalled, isTrue);
    expect(localeCallbackCalled, isTrue);
    expect(find.text('start:en-US'), findsOneWidget);

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.title, 'Configured App');
    expect(materialApp.debugShowCheckedModeBanner, isFalse);
    expect(materialApp.themeMode, ThemeMode.dark);
    expect(materialApp.navigatorKey, same(navigatorKey));

    final brightness =
        Theme.of(tester.element(find.text('start:en-US'))).brightness;
    expect(brightness, Brightness.dark);

    navigatorKey.currentState!.pushNamed('/does-not-exist');
    await tester.pumpAndSettle();
    expect(find.text('custom_unknown:/does-not-exist'), findsOneWidget);
  });
}
