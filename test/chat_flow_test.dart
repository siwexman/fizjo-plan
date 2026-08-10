import 'package:fizjoapp/core/router.dart';
import 'package:fizjoapp/core/theme.dart';
import 'package:fizjoapp/data/mock_data.dart';
import 'package:fizjoapp/providers/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester) async {
  final container = ProviderContainer(
    overrides: [deviceIdProvider.overrideWithValue('test-device')],
  );
  addTearDown(container.dispose);
  container.read(sessionProvider.notifier).login(MockData.patient);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: container.read(goRouterProvider),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

void main() {
  testWidgets('chat tab lists every conversation with its last message', (
    tester,
  ) async {
    await pumpApp(tester);

    await tester.tap(find.text('Wiadomosci').last);
    await tester.pumpAndSettle();

    expect(find.text(MockData.physio.fullName), findsOneWidget);
    expect(find.text(MockData.physio2.fullName), findsOneWidget);
    // Last message of each conversation is previewed, own messages prefixed.
    expect(find.text('Prosze o zdjecie kolana, jesli jest opuchlizna.'),
        findsOneWidget);
    expect(find.text('Ty: Dziekuje, zaczynam od poniedzialku.'), findsOneWidget);
  });

  testWidgets('tapping a conversation opens it and marks it read', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    await tester.tap(find.text('Wiadomosci').last);
    await tester.pumpAndSettle();

    expect(container.read(messagesProvider).where((m) => !m.read), isNotEmpty);

    await tester.tap(find.text(MockData.physio.fullName));
    await tester.pumpAndSettle();

    // Full history of the tapped conversation, and nothing from the other one.
    expect(find.text('Dzien dobry, troche boli po wczorajszym treningu.'),
        findsOneWidget);
    expect(find.text('Dzien dobry, przesylam plan na najblizszy tydzien.'),
        findsNothing);
    expect(find.byType(TextField), findsOneWidget);
    expect(container.read(messagesProvider).where((m) => !m.read), isEmpty);
  });

  testWidgets('sending a message lands in the opened conversation only', (
    tester,
  ) async {
    final container = await pumpApp(tester);

    await tester.tap(find.text('Wiadomosci').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(MockData.physio2.fullName));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Do zobaczenia');
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(
      container.read(physioMessagesProvider('phys-2')).last.content,
      'Do zobaczenia',
    );
    expect(
      container.read(physioMessagesProvider('phys-1')).last.content,
      isNot('Do zobaczenia'),
    );

    // Back to the list: the conversation just used is now on top.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(
      container.read(chatSummariesProvider).first.physio.id,
      'phys-2',
    );
    expect(find.text('Ty: Do zobaczenia'), findsOneWidget);
  });
}
