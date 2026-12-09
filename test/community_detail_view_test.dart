import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridewise/widgets/home/community_detail_view.dart';
import 'package:ridewise/widgets/home/discover_communities_view.dart';

void main() {
  testWidgets('CommunityDetailView renders community details, posts feed, and notification sheet',
      (WidgetTester tester) async {
    bool backPressed = false;

    final community = CommunityModel(
      id: 'fixie_riders',
      name: 'c/FixieRiders',
      description:
          'A home for fixed-gear riders to swap builds, share routes, and plan weekend rides together.',
      category: 'Cycling & Fits',
      stats: '18.5k weekly visitors',
      avatarText: 'FR',
      avatarBgColor: const Color(0xFF2E6B52),
      isJoined: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommunityDetailView(
            community: community,
            onBack: () => backPressed = true,
          ),
        ),
      ),
    );

    // Title and tags
    expect(find.text('c/FixieRiders'), findsOneWidget);
    expect(find.text('Public'), findsOneWidget);
    expect(find.text('#Fixie'), findsOneWidget);
    expect(find.text('#FixedGear'), findsOneWidget);

    // Metrics cards
    expect(find.text('2.4k'), findsOneWidget);
    expect(find.text('Riders'), findsOneWidget);
    expect(find.text('126'), findsOneWidget);
    expect(find.text('Online now'), findsOneWidget);

    // Filter tabs
    expect(find.text('Hot'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
    expect(find.text('Top'), findsOneWidget);

    // Posts feed
    expect(find.text('Rebuilt my fixie with a flip-flop hub. Here is the result'), findsOneWidget);
    expect(find.text('Best gear ratio for city riding with a few hills?'), findsOneWidget);

    // Verify no floating new post button exists
    expect(find.text('+ New post'), findsNothing);

    // Notification bell icon & bottom sheet
    final bellFinder = find.byIcon(Icons.notifications_outlined);
    expect(bellFinder, findsOneWidget);

    await tester.tap(bellFinder);
    await tester.pumpAndSettle();

    // Verify notification sheet options
    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Mute'), findsOneWidget);
    expect(find.text('All new posts'), findsOneWidget);
    expect(find.text('Popular posts'), findsOneWidget);
    expect(find.text('Off'), findsOneWidget);
  });
}
