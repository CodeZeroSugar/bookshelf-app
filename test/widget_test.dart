import 'package:bookshelf/src/widgets/add_book_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AddedBook? result;

  Widget harness() => MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                onPressed: () async {
                  result = await AddBookSheet.show(context, 'Add to library');
                },
                child: const Text('open'),
              ),
            ),
          ),
        ),
      );

  testWidgets('AddBookSheet returns entered title and author', (tester) async {
    result = null;
    await tester.pumpWidget(harness());

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Title'), 'Swimmy');
    await tester.enterText(
        find.widgetWithText(TextField, 'Author (optional)'), 'Leo Lionni');
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(result, isNotNull);
    expect(result!.title, 'Swimmy');
    expect(result!.author, 'Leo Lionni');
  });

  testWidgets('AddBookSheet blocks empty title', (tester) async {
    result = null;
    await tester.pumpWidget(harness());

    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();

    expect(result, isNull);
    expect(find.text('Title is required'), findsOneWidget);
  });
}
