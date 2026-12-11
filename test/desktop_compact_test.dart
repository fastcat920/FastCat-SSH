import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fastcat_ssh/ui/app_theme.dart';
import 'package:fastcat_ssh/ui/workspace.dart';
import 'workspace_test.dart' show MemoryStore;

void main() {
  testWidgets(
    'desktop fits minimum content size with compact theme',
    (tester) async {
      tester.view.physicalSize = const Size(1000, 700);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final theme = buildAppTheme('mint', Brightness.dark);
      expect(theme.visualDensity, VisualDensity.compact);
      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Workspace(store: MemoryStore()),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Linux Test'), findsOneWidget);
      expect(find.text('文件目录'), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('命令库'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    },
    variant: TargetPlatformVariant({
      TargetPlatform.macOS,
      TargetPlatform.windows,
    }),
  );
}
