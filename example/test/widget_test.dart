import 'package:dynamic_single_text_field/dynamic_single_text_field.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sample_project/main.dart';

void main() {
  // The example app opens and shows its three DynamicSingleTextField examples.
  testWidgets('shows the three examples', (tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(DynamicSingleTextField), findsNWidgets(3));
  });
}