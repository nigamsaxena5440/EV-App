import 'package:flutter_test/flutter_test.dart';
import 'package:ocpp_flutter_test/main.dart';

void main() {
  testWidgets('OCPP app starts', (WidgetTester tester) async {
    await tester.pumpWidget(const OcppTestApp());

    expect(find.text('EV Charging Stations'), findsOneWidget);
  });
}