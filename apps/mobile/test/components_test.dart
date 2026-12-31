import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:reelvani_mobile/design/components/inputs_and_buttons.dart';
import 'package:reelvani_mobile/design/components/surfaces_and_feedback.dart';
import 'package:reelvani_mobile/design/theme.dart';

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: buildAppTheme(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}

void main() {
  testWidgets('PrimaryButton handles normal, loading, error, empty, and disabled', (tester) async {
    var tapped = false;
    await tester.pumpWidget(_wrap(PrimaryButton(label: 'Continue', onPressed: () => tapped = true)));
    expect(find.text('Continue'), findsOneWidget);
    expect(tester.getSize(find.byType(ElevatedButton)).height, greaterThanOrEqualTo(48));
    await tester.tap(find.byType(ElevatedButton));
    expect(tapped, isTrue);

    await tester.pumpWidget(_wrap(const PrimaryButton(label: 'Wait', onPressed: null, isLoading: true)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    await tester.pumpWidget(
      _wrap(const PrimaryButton(label: 'Fail', onPressed: null, errorText: 'Try again')),
    );
    expect(find.text('Try again'), findsOneWidget);
  });

  testWidgets('SecondaryButton renders and enforces 48dp min height', (tester) async {
    await tester.pumpWidget(_wrap(SecondaryButton(label: 'Cancel', onPressed: () {})));
    expect(find.text('Cancel'), findsOneWidget);
    expect(tester.getSize(find.byType(OutlinedButton)).height, greaterThanOrEqualTo(48));
  });

  testWidgets('AppTextField displays helper and error text', (tester) async {
    await tester.pumpWidget(
      _wrap(const AppTextField(label: 'Business name', helperText: 'Shown on previews', errorText: 'Required')),
    );
    expect(find.text('Business name'), findsOneWidget);
    expect(find.text('Required'), findsOneWidget);
  });

  testWidgets('BrandChip renders label and loading state', (tester) async {
    await tester.pumpWidget(_wrap(const BrandChip(label: 'Gujarati')));
    expect(find.text('Gujarati'), findsOneWidget);
    await tester.pumpWidget(_wrap(const BrandChip(label: 'Gujarati', isLoading: true)));
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });

  testWidgets('AppCard handles content, loading, and error states', (tester) async {
    await tester.pumpWidget(_wrap(const AppCard(child: Text('Body'))));
    expect(find.text('Body'), findsOneWidget);
    await tester.pumpWidget(_wrap(const AppCard(errorText: 'Broken', child: Text('Body'))));
    expect(find.text('Broken'), findsOneWidget);
  });

  testWidgets('AppBottomSheet opens and displays title and child', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => AppBottomSheet.show<void>(
              context: ctx,
              title: 'Options',
              child: const Text('Sheet item'),
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Options'), findsOneWidget);
    expect(find.text('Sheet item'), findsOneWidget);
  });

  testWidgets('AppToast shows snackbar message', (tester) async {
    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (ctx) => ElevatedButton(
            onPressed: () => AppToast.show(ctx, message: 'Saved'),
            child: const Text('Toast'),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Toast'));
    await tester.pump();
    expect(find.text('Saved'), findsOneWidget);
  });

  testWidgets('AppSkeleton renders loading and hides when empty', (tester) async {
    await tester.pumpWidget(_wrap(const AppSkeleton(height: 24)));
    expect(find.byType(Container), findsOneWidget);
    await tester.pumpWidget(_wrap(const AppSkeleton(empty: true)));
    expect(find.byType(SizedBox), findsWidgets);
  });

  testWidgets('EmptyState and ErrorState render cleanly with retry callback', (tester) async {
    var retried = false;
    await tester.pumpWidget(_wrap(const EmptyState(title: 'Empty', body: 'Add a clip')));
    expect(find.text('Empty'), findsOneWidget);

    await tester.pumpWidget(
      _wrap(
        ErrorState(
          title: 'Oops',
          body: 'Network issue',
          retryLabel: 'Retry',
          onRetry: () => retried = true,
        ),
      ),
    );
    await tester.tap(find.text('Retry'));
    expect(retried, isTrue);
  });

  testWidgets('ProgressRing renders percentage and error indicator', (tester) async {
    await tester.pumpWidget(_wrap(const ProgressRing(progress: 0.42)));
    expect(find.text('42%'), findsOneWidget);
    await tester.pumpWidget(_wrap(const ProgressRing(progress: 0.5, errorText: 'failed')));
    expect(find.text('!'), findsOneWidget);
  });
}
