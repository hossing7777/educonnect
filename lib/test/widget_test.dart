import 'package:flutter_test/flutter_test.dart';
import 'package:educonnect/main.dart';

void main() {
  testWidgets('login screen renders', (tester) async {
    await tester.pumpWidget(const EduConnectApp());
    expect(find.text('EduConnect'), findsOneWidget);
  });
}
