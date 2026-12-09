import 'package:campus_ping/app/settings/theme_mode_provider.dart';
import 'package:campus_ping/core/di/core_providers.dart';
import 'package:campus_ping/features/notices/di/providers.dart';
import 'package:campus_ping/features/notices/domain/entities/notice.dart';
import 'package:campus_ping/features/notices/presentation/screens/notices_screen.dart';
import 'package:campus_ping/features/notices/presentation/widgets/notice_skeleton.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../support/test_app.dart';
import '../../../support/test_notices.dart';

Future<void> pumpNotices(
  WidgetTester tester,
  FakeNoticeRepository repository, {
  Locale locale = const Locale('en'),
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final preferences = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    buildTestApp(
      home: const NoticesScreen(),
      locale: locale,
      overrides: <Object>[
        sharedPreferencesProvider.overrideWithValue(preferences),
        noticeRepositoryProvider.overrideWithValue(repository),
      ],
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('renders header, filters and notice cards', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());

    expect(find.text('Notices'), findsOneWidget);
    expect(find.text('Mark all read'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Unread (2)'), findsOneWidget);
    expect(find.text('Class rescheduled'), findsOneWidget);
    expect(find.text('Holiday notice'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(2));
  });

  testWidgets('opening an unread notice expands it and marks it read', (
    tester,
  ) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(
      find.text("Tomorrow's Math class moves from 4 PM to 5 PM."),
      findsOneWidget,
    );
    expect(find.text('Unread (1)'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
  });

  testWidgets('failed save rolls back and offers a localized Retry', (
    tester,
  ) async {
    final repository = FakeNoticeRepository()..failSaveIds.add('n_001');
    await pumpNotices(tester, repository);

    await tester.tap(find.text('Class rescheduled'));
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as read"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(2));

    repository.failSaveIds.clear();
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(find.text('Unread (1)'), findsOneWidget);
    expect(find.text('NEW'), findsOneWidget);
  });

  testWidgets('swiping right marks read and Undo reverts it', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.drag(
      find.byKey(const ValueKey<String>('swipe_n_001')),
      const Offset(600, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Marked as read'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);
    expect(find.text('Unread (1)'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('Unread (2)'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(2));
  });

  testWidgets('swiping left marks a notice unread', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.drag(
      find.byKey(const ValueKey<String>('swipe_n_002')),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text('Marked as unread'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);
    expect(find.text('Unread (3)'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(3));
  });

  testWidgets('failed unread save rolls back and Retry applies it', (
    tester,
  ) async {
    final repository = FakeNoticeRepository()..failUnreadSaveIds.add('n_002');
    await pumpNotices(tester, repository);

    await tester.drag(
      find.byKey(const ValueKey<String>('swipe_n_002')),
      const Offset(-600, 0),
    );
    await tester.pumpAndSettle();

    expect(find.text("Couldn't mark as unread"), findsOneWidget);
    expect(find.text('RETRY'), findsOneWidget);
    expect(find.text('Unread (2)'), findsOneWidget);

    repository.failUnreadSaveIds.clear();
    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();

    expect(find.text('Unread (3)'), findsOneWidget);
    expect(find.text('NEW'), findsNWidgets(3));
  });

  testWidgets('mark all read clears every badge and hides the action', (
    tester,
  ) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();

    expect(find.text('NEW'), findsNothing);
    expect(find.text('Mark all read'), findsNothing);
    expect(find.text('Unread'), findsOneWidget);
  });

  testWidgets('switching to Unread shows the caught-up state', (tester) async {
    final repository = FakeNoticeRepository(
      seed: [buildNotice(id: 'n_001', isRead: true)],
    );
    await pumpNotices(tester, repository);

    await tester.tap(find.text('Unread'));
    await tester.pumpAndSettle();

    expect(find.text("You're all caught up"), findsOneWidget);
    expect(find.text("You've read all the latest notices."), findsOneWidget);
    expect(find.text('No notices yet'), findsNothing);
  });

  testWidgets('empty dataset shows the general empty state', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository(seed: []));

    expect(find.text('No notices yet'), findsOneWidget);
    expect(
      find.text('New notices from your school show up here'),
      findsOneWidget,
    );
  });

  testWidgets('empty state supports pull to refresh', (tester) async {
    final repository = FakeNoticeRepository(seed: []);
    await pumpNotices(tester, repository);
    expect(find.text('No notices yet'), findsOneWidget);

    repository.seed = [buildNotice(id: 'n_001')];
    await tester.fling(
      find.byType(CustomScrollView),
      const Offset(0, 400),
      1200,
    );
    await tester.pumpAndSettle();

    expect(repository.refreshCalls, 1);
    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('load error shows the error state and Retry recovers', (
    tester,
  ) async {
    final repository = FakeNoticeRepository()..failLoad = true;
    await pumpNotices(tester, repository);

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    repository.failLoad = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Class rescheduled'), findsOneWidget);
  });

  testWidgets('pull to refresh triggers a refresh', (tester) async {
    final repository = FakeNoticeRepository();
    await pumpNotices(tester, repository);

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1200);
    await tester.pumpAndSettle();

    expect(repository.refreshCalls, 1);
  });

  testWidgets('pull to refresh shows the skeleton while loading', (
    tester,
  ) async {
    final repository = FakeNoticeRepository();
    await pumpNotices(tester, repository);

    repository
      ..refreshDelay = const Duration(seconds: 2)
      ..seed = <Notice>[buildNotice(id: 'n_009', titleEn: 'Fresh notice')];

    await tester.fling(find.byType(ListView), const Offset(0, 400), 1200);
    for (var i = 0; i < 20; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      if (find.byType(NoticeSkeleton).evaluate().isNotEmpty) break;
    }

    expect(find.byType(NoticeSkeleton), findsOneWidget);
    expect(find.text('Class rescheduled'), findsNothing);

    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.byType(NoticeSkeleton), findsNothing);
    expect(find.text('Fresh notice'), findsOneWidget);
  });

  testWidgets('filter pills keep their intrinsic width and wrap on a phone', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpNotices(tester, FakeNoticeRepository());

    Finder pillFor(String label) => find
        .ancestor(of: find.text(label), matching: find.byType(Material))
        .first;

    // Regression: a Container with `alignment` stretched every pill to the
    // full row width.
    expect(tester.getSize(pillFor('All')).width, lessThan(150));
    expect(tester.getSize(pillFor('Unread (2)')).width, lessThan(220));

    // Five pills cannot fit on one 390 px row, so General wraps below All.
    expect(
      tester.getTopLeft(pillFor('General')).dy,
      greaterThan(tester.getTopLeft(pillFor('All')).dy),
    );
  });

  testWidgets('header fits title, mark all read and menu at 320 dp', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await pumpNotices(
      tester,
      FakeNoticeRepository(),
      locale: const Locale('bn'),
    );

    expect(tester.takeException(), isNull);
    expect(find.byTooltip('সেটিংস'), findsOneWidget);
    expect(find.text('সবটি পড়া হয়েছে'), findsOneWidget);
  });

  testWidgets('settings menu changes the theme override', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());
    final container = ProviderScope.containerOf(
      tester.element(find.byType(NoticesScreen)),
    );

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();

    expect(find.text('Theme'), findsOneWidget);
    expect(find.text('System'), findsOneWidget);
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(container.read(themeModeControllerProvider), ThemeMode.dark);
  });

  testWidgets('settings menu switches language in place', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(find.text('সবটি পড়া হয়েছে'), findsOneWidget);
    expect(find.text('সব'), findsOneWidget);
    expect(find.text('অপঠিত (2)'), findsOneWidget);
    expect(find.text('ক্লাস'), findsOneWidget);
    expect(find.text('Notices'), findsNothing);
  });

  testWidgets('Bangla locale renders localized content', (tester) async {
    await pumpNotices(
      tester,
      FakeNoticeRepository(),
      locale: const Locale('bn'),
    );

    expect(find.text('বিজ্ঞপ্তি'), findsOneWidget);
    expect(find.text('সব'), findsOneWidget);
    expect(find.text('অপঠিত (2)'), findsOneWidget);
    expect(find.text('ক্লাসের সময় পরিবর্তন'), findsOneWidget);
    expect(find.text('সবটি পড়া হয়েছে'), findsOneWidget);
  });

  testWidgets('selecting a category filter narrows the list', (tester) async {
    await pumpNotices(tester, FakeNoticeRepository());

    await tester.tap(find.text('Exams'));
    await tester.pumpAndSettle();

    expect(find.text('Exam reminder'), findsOneWidget);
    expect(find.text('Class rescheduled'), findsNothing);
    expect(find.text('Holiday notice'), findsNothing);
  });
}
