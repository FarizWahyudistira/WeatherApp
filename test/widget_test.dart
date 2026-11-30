import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sistem_prediksi_cuaca/main.dart';

void main() {
  testWidgets('App menampilkan bottom navigation 4 tab', (tester) async {
    await tester.pumpWidget(const WeatherApp());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Forecast'), findsOneWidget);
    expect(find.text('Favorit'), findsOneWidget);
  });
}
