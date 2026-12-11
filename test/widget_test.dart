import 'package:flutter_test/flutter_test.dart';
import 'package:network_monitor/main.dart';

void main() {
  testWidgets('App starts and shows the home screen', (tester) async {
    await tester.pumpWidget(const NetworkMonitorApp());

    expect(find.text('Network Monitor'), findsOneWidget);
  });
}
