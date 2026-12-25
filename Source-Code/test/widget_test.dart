import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:grammora/main.dart';
import 'package:grammora/services/local_storage_service.dart';
import 'package:grammora/services/password_security.dart';
import 'package:grammora/state/grammora_controller.dart';

Future<GrammoraController> _createInitializedController({
  bool asGuest = false,
  LocalStorageService? storage,
  DateTime Function()? clock,
}) async {
  final svc = storage ?? LocalStorageService(InMemoryStorageBackend());
  final controller = GrammoraController(
    storage: svc,
    clock: clock ?? () => DateTime(2026, 12, 25, 21, 40),
  );
  await controller.initialize();
  if (asGuest) {
    controller.continueAsGuest();
  }
  return controller;
}

void main() {
  test('PasswordSecurity uses unique random salts and constant-time verify', () {
    final saltA = PasswordSecurity.generateRandomToken(byteLength: 16);
    final saltB = PasswordSecurity.generateRandomToken(byteLength: 16);
    expect(saltA, isNot(equals(saltB)));

    final digestA = PasswordSecurity.deriveKey(
      password: 'SecretPassword1!',
      salt: saltA,
      iterations: 500,
    );
    final digestB = PasswordSecurity.deriveKey(
      password: 'SecretPassword1!',
      salt: saltB,
      iterations: 500,
    );
    expect(digestA, isNot(equals(digestB)));

    expect(
      PasswordSecurity.verifyPassword(
        password: 'SecretPassword1!',
        salt: saltA,
        iterations: 500,
        expectedDigest: digestA,
      ),
      isTrue,
    );
    expect(
      PasswordSecurity.verifyPassword(
        password: 'WrongPassword1!',
        salt: saltA,
        iterations: 500,
        expectedDigest: digestA,
      ),
      isFalse,
    );
  });

  test('Login enforces lockout after 5 failures and resets after expiry', () async {
    var now = DateTime(2026, 12, 25, 21, 40, 0);
    final storage = LocalStorageService(InMemoryStorageBackend());
    final controller = await _createInitializedController(
      storage: storage,
      clock: () => now,
    );

    final reg = await controller.registerUser(
      name: 'Aarav Sharma',
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(reg.success, isTrue);
    await controller.signOut();
    expect(controller.activeSession, isNull);

    for (var attempt = 1; attempt <= 4; attempt++) {
      final fail = await controller.signIn(
        email: 'aarav@example.com',
        password: 'WrongPassword',
      );
      expect(fail.success, isFalse);
      expect(fail.isLockedOut, isFalse);
    }

    final locked = await controller.signIn(
      email: 'aarav@example.com',
      password: 'WrongPassword',
    );
    expect(locked.success, isFalse);
    expect(locked.isLockedOut, isTrue);

    // Even the correct password is blocked during lockout window.
    final blockedDuringLock = await controller.signIn(
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(blockedDuringLock.success, isFalse);
    expect(blockedDuringLock.isLockedOut, isTrue);

    // Advance past 30s lockout -> login succeeds with fresh session token.
    now = now.add(const Duration(seconds: 31));
    final recovered = await controller.signIn(
      email: 'aarav@example.com',
      password: 'StrongPassword9!',
    );
    expect(recovered.success, isTrue);
    expect(controller.isSignedIn, isTrue);
    expect(controller.activeSession?.token, isNotEmpty);
  });

  testWidgets('Registration -> Home -> Confirmed Logout -> Secure Re-Login',
      (tester) async {
    final controller = await _createInitializedController();

    await tester.pumpWidget(GrammoraApp(controller: controller));
    await tester.pumpAndSettle();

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

    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Continue Practice'), findsOneWidget);

    // Open account sheet and trigger confirmed logout.
    await tester.tap(find.text('AS'));
    await tester.pumpAndSettle();
    expect(find.text('Active session • Salted PBKDF2-SHA256'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('account-logout-btn')));
    await tester.pumpAndSettle();
    expect(find.text('Log out of Grammora?'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('confirm-logout-btn')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isFalse);
    expect(controller.activeSession, isNull);
    expect(find.text('You have been logged out securely.'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);

    // Log back in securely.
    await tester.enterText(
      find.byKey(const ValueKey('reg-email')),
      'aarav@example.com',
    );
    await tester.enterText(
      find.byKey(const ValueKey('reg-password')),
      'Grammora99!',
    );
    await tester.tap(find.byKey(const ValueKey('reg-submit')));
    await tester.pumpAndSettle();

    expect(controller.isSignedIn, isTrue);
    expect(find.text('Continue Practice'), findsOneWidget);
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
