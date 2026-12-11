import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:dio_traffic/features/monitor/presentation/pages/call_not_found_screen.dart';
import 'package:dio_traffic/features/monitor/presentation/pages/call_detail_page.dart';
import 'package:dio_traffic/features/monitor/presentation/pages/service_screen.dart';
import 'package:dio_traffic/dio_traffic.dart';

import 'helpers.dart';

/// Host-app style: plain MaterialApp with its own light theme, no providers.
class _HostHome extends StatelessWidget {
  const _HostHome();

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('Host app')),
        body: Center(
          child: ElevatedButton(
            onPressed: () => NetworkMonitor.open(context),
            child: const Text('Open monitor'),
          ),
        ),
      );
}

/// pumpAndSettle never settles while a pending spinner animates.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  late Dio dio;

  setUp(() {
    NetworkMonitor.clear();
    dio = Dio(BaseOptions(baseUrl: 'https://api.test'))
      ..httpClientAdapter = FakeAdapter.json({'id': 1, 'title': 'hello'})
      ..interceptors.add(NetworkMonitor.interceptor);
  });

  Future<void> pumpHost(WidgetTester tester) async {
    await tester.pumpWidget(MaterialApp(theme: ThemeData.light(), home: const _HostHome()));
  }

  testWidgets('shows the empty state when nothing was captured', (tester) async {
    await pumpHost(tester);
    await tester.tap(find.text('Open monitor'));
    await settle(tester);

    expect(find.text('No requests yet'), findsOneWidget);
    expect(find.text('No requests captured'), findsOneWidget);
  });

  testWidgets('captured call opens its detail, Back returns to the host', (tester) async {
    await tester.runAsync(() => dio.get('/posts/1'));
    await pumpHost(tester);

    await tester.tap(find.text('Open monitor'));
    await settle(tester);
    expect(find.text('1 request captured'), findsOneWidget);

    await tester.tap(find.text('/posts/1'));
    await settle(tester);
    expect(find.byType(ServiceScreen), findsOneWidget);
    expect(find.text('200'), findsWidgets);

    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    await tester.tap(find.byTooltip('Back'));
    await settle(tester);
    expect(find.text('Host app'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('titles use the monitor theme, not the host theme', (tester) async {
    await tester.runAsync(() => dio.get('/posts/1'));
    await pumpHost(tester);
    await tester.tap(find.text('Open monitor'));
    await settle(tester);

    Color? colorOf(Finder f) =>
        DefaultTextStyle.of(tester.element(f)).style.merge(tester.widget<Text>(f).style).color;

    // Light text on the dark app bar (the host's light theme would make it dark).
    expect(colorOf(find.text('Network Monitor')), const Color(0xFFE6E9F2));

    await tester.tap(find.text('/posts/1'));
    await settle(tester);
    final detailTitle = find.descendant(of: find.byType(AppBar).last, matching: find.text('/posts/1'));
    expect(colorOf(detailTitle), const Color(0xFFE6E9F2));
  });

  testWidgets('clear all empties the list and confirms', (tester) async {
    await tester.runAsync(() => dio.get('/posts/1'));
    await pumpHost(tester);
    await tester.tap(find.text('Open monitor'));
    await settle(tester);

    await tester.tap(find.byTooltip('Clear all requests'));
    await settle(tester);

    expect(find.text('No requests captured'), findsOneWidget);
    expect(find.text('Cleared captured requests'), findsOneWidget);
  });

  testWidgets('unknown call id shows "Call not found"', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: CallDetailPage(callId: 'missing')));
    await settle(tester);

    expect(find.byType(CallNotFoundScreen), findsOneWidget);
  });
}
