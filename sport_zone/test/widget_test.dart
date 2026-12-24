import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sport_zone/main.dart';

void main() {
  testWidgets('Menampilkan halaman awal Sport Zone Store', (WidgetTester tester) async {
    await tester.pumpWidget(const SportZoneStoreApp());
    await tester.pump();

    expect(find.text('SPORT ZONE STORE'), findsOneWidget);
    expect(find.byIcon(Icons.home), findsOneWidget);
  });
}