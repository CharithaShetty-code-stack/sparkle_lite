import 'package:flutter_test/flutter_test.dart';
import 'package:sparkle_lite/app/app.dart';

void main() {
  testWidgets('welcome screen renders its primary content', (tester) async {
    await tester.pumpWidget(const SparkleLiteApp());

    expect(find.text('Sparkle Lite'), findsOneWidget);
    expect(find.text('Get Started'), findsOneWidget);
    expect(
      find.text('Your health information deserves privacy and care.'),
      findsOneWidget,
    );
  });
}
