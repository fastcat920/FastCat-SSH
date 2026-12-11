import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fastcat_ssh/core/models.dart';
import 'package:fastcat_ssh/ui/connection_status_bar.dart';

void main() {
  testWidgets('server details wrap on phone and copy address with feedback', (
    tester,
  ) async {
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      (call) async {
        if (call.method == 'Clipboard.setData') {
          copied = (call.arguments as Map)['text'] as String;
        }
        return null;
      },
    );
    addTearDown(
      () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        null,
      ),
    );
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ConnectionStatusBar(
            host: Host(
              id: 'test',
              name: '当前服务器名称较长',
              group: '服务器分组',
              address: '2001:db8:abcd:1234::1234',
              username: 'root',
            ),
            status: '已连接',
          ),
        ),
      ),
    );
    expect(find.text('服务器分组|当前服务器名称较长'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byTooltip('复制服务器地址'));
    await tester.pumpAndSettle();
    expect(copied, '2001:db8:abcd:1234::1234');
    expect(find.text('服务器地址已复制'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
