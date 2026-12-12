import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ordo/design_system/design_system.dart';

void main() {
  testWidgets('длинная группа строит только видимые строки', (tester) async {
    var built = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView.builder(
            itemCount: 10000,
            itemBuilder: (context, i) {
              built++;
              return OrdoGroupItem(
                index: i,
                count: 10000,
                child: OrdoRow(title: 'Товар $i'),
              );
            },
          ),
        ),
      ),
    );
    expect(find.text('Товар 0'), findsOneWidget);
    expect(built, lessThan(60));
  });
}
