import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:save_your_bets/providers/bet_provider.dart';
import 'package:save_your_bets/screens/home_screen.dart';
import 'package:save_your_bets/theme/app_theme.dart';

void main() {
  testWidgets('App renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => BetProvider(),
        child: MaterialApp(
          theme: AppTheme.darkTheme,
          home: const HomeScreen(),
        ),
      ),
    );

    expect(find.text('SaveYourBets'), findsOneWidget);
    expect(find.text('Log a Bet'), findsOneWidget);
  });
}
