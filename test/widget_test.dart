import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:service_app/screens/home_screen.dart';

void main() {
  testWidgets('HomeScreen renders app title and navigation buttons',
          (WidgetTester tester) async {
        await tester.pumpWidget(
          MaterialApp(
            theme: ThemeData(useMaterial3: true),
            home: const HomeScreen(),
          ),
        );

        expect(find.text('ServiceHub'), findsOneWidget);
        expect(find.text('New User Account'), findsOneWidget);
        expect(find.text('Login'), findsOneWidget);
      });
}