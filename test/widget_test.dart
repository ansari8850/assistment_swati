import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import 'package:assestment_swati/main.dart';

void main() {
  testWidgets('App renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(MyApp(httpClient: http.Client()));
    expect(find.text('FuelWatch'), findsOneWidget);
  });
}
