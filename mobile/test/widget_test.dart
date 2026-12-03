import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('Bloomy app dapat ditampilkan', (WidgetTester tester) async {
    await tester.pumpWidget(const BloomyApp());

    expect(find.byType(BloomyApp), findsOneWidget);
    expect(find.text('Bloomy'), findsWidgets);
  });
}
