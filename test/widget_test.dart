import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:rad_project_app/screens/loading_page.dart';

void main() {
  testWidgets('Loading page shows Spendly loading state',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoadingPage()));

    expect(find.text('Loading'), findsOneWidget);
    expect(find.textContaining('Please wait'), findsOneWidget);
  });
}
