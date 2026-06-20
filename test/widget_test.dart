import 'package:flutter_test/flutter_test.dart';
import 'package:skytravelapp/main.dart' as app;

void main() {
  testWidgets('SkyTravel app starts', (WidgetTester tester) async {
    app.main();
    await tester.pumpAndSettle();
    expect(find.text('SkyTravel App'), findsWidgets);
  });
}
