import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_demo/build_info.dart';
import 'package:mobile_demo/main.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

import 'fake_url_launcher.dart';

const pipelineBuild = BuildInfo(number: 1790000000, commit: 'abcdef1234567');

void main() {
  testWidgets('a pipeline build shows where it came from', (tester) async {
    await tester.pumpWidget(const DemoApp(info: pipelineBuild));
    expect(find.text('1790000000'), findsOneWidget);
    expect(find.text('2026-09-21 14:13:20.000Z'), findsOneWidget);
    expect(find.text('abcdef1'), findsOneWidget);
    expect(find.text('Local build'), findsNothing);
  });

  testWidgets('a local build says so', (tester) async {
    await tester.pumpWidget(const DemoApp());
    expect(find.text('Local build'), findsOneWidget);
    expect(find.text('Build number'), findsNothing);
  });

  testWidgets('a build number that is not a timestamp has no build time', (
    tester,
  ) async {
    await tester.pumpWidget(
      const DemoApp(info: BuildInfo(number: 42, commit: 'abcdef1234567')),
    );
    expect(find.text('42'), findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Built at'), findsOneWidget);
    expect(find.text('Unknown'), findsOneWidget);
  });

  testWidgets('tapping the commit opens it on GitHub, in the browser', (
    tester,
  ) async {
    final launcher = FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
    await tester.pumpWidget(const DemoApp(info: pipelineBuild));

    await tester.tap(find.text('Commit'));
    await tester.pumpAndSettle();

    expect(launcher.openedUrls, [
      'https://github.com/clintmod/mobile-demo-flutter/commit/abcdef1234567',
    ]);
    expect(launcher.modes, [PreferredLaunchMode.externalApplication]);
    expect(find.text("Couldn't open GitHub"), findsNothing);
  });

  testWidgets('a build without a commit has nothing to open', (tester) async {
    final launcher = FakeUrlLauncher();
    UrlLauncherPlatform.instance = launcher;
    await tester.pumpWidget(
      const DemoApp(info: BuildInfo(number: 1790000000, commit: '')),
    );
    expect(find.text('Unknown'), findsOneWidget);

    await tester.tap(find.text('Commit'));
    await tester.pumpAndSettle();

    expect(launcher.openedUrls, isEmpty);
  });

  testWidgets('the user is told when the phone refuses the link', (
    tester,
  ) async {
    UrlLauncherPlatform.instance = FakeUrlLauncher(opens: false); // like iOS
    await tester.pumpWidget(const DemoApp(info: pipelineBuild));

    await tester.tap(find.text('Commit'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't open GitHub"), findsOneWidget);
  });

  testWidgets('the user is told when there is no browser', (tester) async {
    UrlLauncherPlatform.instance = FakeUrlLauncher(
      error: PlatformException(code: 'ACTIVITY_NOT_FOUND'), // like Android
    );
    await tester.pumpWidget(const DemoApp(info: pipelineBuild));

    await tester.tap(find.text('Commit'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't open GitHub"), findsOneWidget);
  });
}
