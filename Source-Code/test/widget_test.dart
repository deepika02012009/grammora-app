import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grammora/main.dart';
import 'package:grammora/services/local_storage_service.dart';
import 'package:grammora/state/grammora_controller.dart';

Future<GrammoraController> _createInitializedController({
  bool asGuest = false,
}) async {
  final storage = LocalStorageService(InMemoryStorageBackend());
  final controller = GrammoraController(
    storage: storage,
    clock: () => DateTime(2026, 12, 25, 21, 30),
  );
  await controller.initialize();
  if (asGuest) {
    controller.continueAsGuest();
  }
  return controller;
}

void main() {
  testWidgets('Registration validates inputs and creates account',
      (tester) async {
    final controller = await _createInitializedController();

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();
    expect(
      find.text('Enter at least 2 characters for your name.'),
      findsOneWidget,
    );

    await tester.enterText(
      find.byKey(const ValueKey('reg-name')),
      'Aarav Sharma',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-email')),
      'aarav@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-password')),
      'Grammora99!',
    );
    await tester.pumpAndSettle();

    expect(find.text('Strong password'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(controller.currentUser?.name, 'Aarav Sharma');
    expect(controller.currentUser?.email, 'aarav@example.com');
    expect(find.text('Continue Practice'), findsOneWidget);
    expect(find.textContaining('Aarav'), findsAtLeastNWidgets(1));
  });

  testWidgets('Home screen renders core Grammora sections', (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('Grammora'), findsOneWidget);
    expect(find.text('Continue Practice'), findsOneWidget);
    expect(find.text('Choose Your Focus'), findsOneWidget);
    expect(find.text('Grammar Mastery'), findsOneWidget);
    expect(find.text('Communication Lab'), findsOneWidget);
    expect(find.text('Quick Informed Choice'), findsOneWidget);
    expect(find.text('Skill Progress'), findsOneWidget);
    expect(find.text('Recent Learning Decisions'), findsOneWidget);
  });

  testWidgets('Answering Quick Informed Choice logs decision and updates UI',
      (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(find.text('0/5'), findsOneWidget);

    await tester.tap(find.text('meeting'));
    await tester.pumpAndSettle();

    expect(find.text('Great decision — saved to your Journal'), findsOneWidget);
    expect(find.text('1/5'), findsOneWidget);
    expect(controller.decisions.length, 1);
    expect(controller.decisions.first.isCorrect, isTrue);
  });

  testWidgets('Theme toggle and bottom navigation tabs work', (tester) async {
    final controller = await _createInitializedController(asGuest: true);

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

    expect(controller.themeMode, ThemeMode.light);
    await tester.tap(find.byTooltip('Switch to dark mode'));
    await tester.pumpAndSettle();
    expect(controller.themeMode, ThemeMode.dark);

    await tester.tap(find.text('Speak'));
    await tester.pumpAndSettle();
    expect(find.text('Communication Lab'), findsAtLeastNWidgets(1));

    await tester.tap(find.text('Journal'));
    await tester.pumpAndSettle();
    expect(find.text('Learning Journal'), findsOneWidget);
  });
}
