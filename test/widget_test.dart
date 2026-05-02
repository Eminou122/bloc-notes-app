import 'package:flutter_test/flutter_test.dart';
import 'package:bloc_notes_app/main.dart';
import 'package:provider/provider.dart';
import 'package:bloc_notes_app/services/note_service.dart';

void main() {
  testWidgets('App loads correctly smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (context) => NoteService(),
        child: const BlocNotesApp(),
      ),
    );

    // Verify that the title is present
    expect(find.text('Bloc-Notes'), findsOneWidget);
  });
}
