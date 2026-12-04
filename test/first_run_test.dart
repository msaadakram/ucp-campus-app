import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ucp/screens/first_run_screen.dart';
import 'package:ucp/theme/palette.dart';
import 'package:ucp/widgets/common.dart';

Widget wrap(Widget child) {
  final c = AppColors.of(AppPalette.skater, false);
  return AppScope(
    colors: c,
    palette: AppPalette.skater,
    child: MaterialApp(home: Scaffold(body: child)),
  );
}

void main() {
  testWidgets('first-run screen blocks submit until the form is valid',
      (tester) async {
    String? gotEmail;
    String? gotPassword;
    await tester.pumpWidget(wrap(FirstRunScreen(
      onSkip: () {},
      onSubmit: (email, password, otp) async {
        gotEmail = email;
        gotPassword = password;
      },
    )));
    await tester.pumpAndSettle();

    expect(find.text('FIRST-TIME SETUP'), findsOneWidget);
    expect(find.text('ENTER THE PORTAL PASSWORD'), findsOneWidget);
    expect(find.textContaining('Do NOT type'), findsNothing);
    await tester.enterText(find.byType(TextField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextField).at(1), 'short');
    await tester.enterText(find.byType(TextField).at(2), 'short');
    await tester.pump();
    await tester.ensureVisible(find.text('Create account & continue'));
    await tester.tap(find.text('Create account & continue'));
    await tester.pumpAndSettle();
    expect(gotEmail, isNull);

    await tester.enterText(find.byType(TextField).at(0), 'student@ucp.edu.pk');
    await tester.enterText(find.byType(TextField).at(1), 'long-enough-password');
    await tester.enterText(find.byType(TextField).at(2), 'long-enough-password');
    await tester.pump();
    await tester.ensureVisible(find.text('Create account & continue'));
    await tester.tap(find.text('Create account & continue'));
    await tester.pumpAndSettle();
    expect(gotEmail, 'student@ucp.edu.pk');
    expect(gotPassword, 'long-enough-password');
  });

  testWidgets('mismatched confirmation blocks submit', (tester) async {
    var called = false;
    await tester.pumpWidget(wrap(FirstRunScreen(
      onSkip: () {},
      onSubmit: (_, _, _) async {
        called = true;
      },
    )));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'student@ucp.edu.pk');
    await tester.enterText(find.byType(TextField).at(1), 'password-one');
    await tester.enterText(find.byType(TextField).at(2), 'password-two');
    await tester.pump();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    await tester.ensureVisible(find.text('Create account & continue'));
    await tester.tap(find.text('Create account & continue'));
    await tester.pumpAndSettle();
    expect(called, isFalse);
  });

  testWidgets('server error is shown inline and keeps the user on the screen',
      (tester) async {
    await tester.pumpWidget(wrap(FirstRunScreen(
      onSkip: () {},
      onSubmit: (_, _, _) async {
        throw Exception('Could not reach the server. Check your connection and try again.');
      },
    )));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'student@ucp.edu.pk');
    await tester.enterText(find.byType(TextField).at(1), 'password-one');
    await tester.enterText(find.byType(TextField).at(2), 'password-one');
    await tester.pump();
    await tester.ensureVisible(find.text('Create account & continue'));
    await tester.tap(find.text('Create account & continue'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Could not reach the server'), findsOneWidget);
    expect(find.text('Create account & continue'), findsOneWidget);
  });

  testWidgets('optional one-time password is forwarded on submit',
      (tester) async {
    String? gotOtp;
    await tester.pumpWidget(wrap(FirstRunScreen(
      onSkip: () {},
      onSubmit: (_, _, otp) async {
        gotOtp = otp;
      },
    )));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField).at(0), 'student@ucp.edu.pk');
    await tester.enterText(find.byType(TextField).at(1), 'portal-password-1');
    await tester.enterText(find.byType(TextField).at(2), 'portal-password-1');
    await tester.enterText(find.byType(TextField).at(3), '123456');
    await tester.pump();
    await tester.ensureVisible(find.text('Create account & continue'));
    await tester.tap(find.text('Create account & continue'));
    await tester.pumpAndSettle();
    expect(gotOtp, '123456');
  });

  testWidgets('Skip for now calls onSkip without submitting', (tester) async {
    var skipped = false;
    var submitted = false;
    await tester.pumpWidget(wrap(FirstRunScreen(
      onSkip: () => skipped = true,
      onSubmit: (_, _, _) async {
        submitted = true;
      },
    )));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Skip for now'));
    await tester.tap(find.text('Skip for now'));
    await tester.pumpAndSettle();
    expect(skipped, isTrue);
    expect(submitted, isFalse);
  });
}
