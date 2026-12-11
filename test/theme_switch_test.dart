import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fastcat_ssh/ui/app_theme.dart';

void main() {
  testWidgets(
    'system theme changes update text and open dialog fields',
    (tester) async {
      tester.binding.platformDispatcher.platformBrightnessTestValue =
          Brightness.dark;
      addTearDown(
        tester.binding.platformDispatcher.clearPlatformBrightnessTestValue,
      );
      await tester.pumpWidget(
        MaterialApp(
          theme: buildAppTheme('mint', Brightness.light),
          darkTheme: buildAppTheme('mint', Brightness.dark),
          themeMode: ThemeMode.system,
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showDialog<void>(
                  context: context,
                  builder: (_) => const AlertDialog(
                    title: Text('编辑服务器'),
                    content: TextField(
                      controller: null,
                      decoration: InputDecoration(labelText: '名称'),
                    ),
                  ),
                ),
                child: const Text('打开'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('打开'));
      await tester.pumpAndSettle();
      for (final brightness in [
        Brightness.dark,
        Brightness.light,
        Brightness.dark,
      ]) {
        tester.binding.platformDispatcher.platformBrightnessTestValue =
            brightness;
        await tester.pumpAndSettle();
        final context = tester.element(find.byType(TextField));
        final theme = Theme.of(context);
        expect(theme.brightness, brightness);
        expect(theme.textTheme.bodyLarge!.color, theme.colorScheme.onSurface);
        expect(theme.textTheme.titleLarge!.color, theme.colorScheme.onSurface);
        expect(theme.textTheme.bodyMedium!.color, theme.colorScheme.onSurface);
        expect(tester.takeException(), isNull);
      }
    },
    variant: TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.android,
    }),
  );
}
