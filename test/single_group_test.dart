import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fastcat_ssh/ui/workspace.dart';
import 'workspace_test.dart' show MemoryStore;

void main() {
  testWidgets('opening a server group closes the previous group', (
    tester,
  ) async {
    final store = MemoryStore();
    store.data.groups.add('第二分组');
    await tester.pumpWidget(MaterialApp(home: Workspace(store: store)));
    await tester.pumpAndSettle();
    expect(find.byTooltip('折叠 个人设备'), findsOneWidget);
    expect(find.byTooltip('展开 第二分组'), findsOneWidget);
    await tester.tap(find.byTooltip('展开 第二分组'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('展开 个人设备'), findsOneWidget);
    expect(find.byTooltip('折叠 第二分组'), findsOneWidget);
    await tester.tap(find.byTooltip('折叠 第二分组'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('展开 第二分组'), findsOneWidget);
  });
}
