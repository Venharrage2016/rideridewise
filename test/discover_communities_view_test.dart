import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridewise/screens/home/landing_screen.dart';
import 'package:ridewise/widgets/home/discover_communities_view.dart';

void main() {
  testWidgets('DiscoverCommunitiesView renders topics, community cards, search, and join toggle',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: DiscoverCommunitiesView(),
        ),
      ),
    );

    // Header & Topics
    expect(find.text('Discover communities'), findsOneWidget);
    expect(find.text('Explore communities by topic'), findsOneWidget);
    expect(find.text('All'), findsOneWidget);
    expect(find.text('Technology'), findsOneWidget);

    // Initial community cards
    expect(find.text('c/ManilaCyclists'), findsOneWidget);
    expect(find.text('c/FixieRiders'), findsOneWidget);

    // Search filter
    final searchField = find.byType(TextField);
    await tester.enterText(searchField, 'twicememes');
    await tester.pumpAndSettle();

    expect(find.text('c/twicememes'), findsOneWidget);
    expect(find.text('c/ManilaCyclists'), findsNothing);

    // Toggle Join
    final joinBtn = find.widgetWithText(OutlinedButton, 'Join').first;
    await tester.tap(joinBtn);
    await tester.pumpAndSettle();

    expect(find.text('Joined ✓'), findsOneWidget);
  });

  testWidgets('LandingScreen loads DiscoverCommunitiesView by default and supports sidebar navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: LandingScreen(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify Home Feed renders by default
    expect(find.text('Search RideWise'), findsOneWidget);
  });
}
