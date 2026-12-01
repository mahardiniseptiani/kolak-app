import 'package:flutter_test/flutter_test.dart';

import 'package:kolak_app/main.dart';

void main() {
  testWidgets('Halaman login tampil', (WidgetTester tester) async {
    await tester.pumpWidget(const KolakApp());

    expect(find.text('KOLAK'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
  });
}