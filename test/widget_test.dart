import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:aplikasi_pertama/main.dart';

void main() {
  testWidgets('App opens on dashboard', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MyApp());
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('Beranda'), findsWidgets);
    expect(find.text('Ringkasan operasional'), findsOneWidget);
  });
}
