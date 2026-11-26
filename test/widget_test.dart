import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:wedding_hall_project/main.dart';
import 'package:wedding_hall_project/core/theme/theme_provider.dart';

void main() {
  testWidgets('App renders smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => ThemeProvider(),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(MyApp), findsOneWidget);
  });
}
