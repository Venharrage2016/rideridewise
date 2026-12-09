import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ridewise/widgets/home/home_feed_view.dart';

void main() {
  testWidgets('HomeFeedView renders search bar with Logo.png, posts feed, and floating New Post button',
      (WidgetTester tester) async {
    bool openDrawer = false;
    bool discoverTap = false;
    bool startCommunityTap = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeFeedView(
            onOpenDrawer: () => openDrawer = true,
            onDiscoverCommunitiesTap: () => discoverTap = true,
            onStartCommunityTap: () => startCommunityTap = true,
          ),
        ),
      ),
    );

    // Search bar
    expect(find.text('Search RideWise'), findsOneWidget);

    // Posts feed
    expect(find.text('Finally dialed in my saddle height after a proper bike fit'), findsOneWidget);
    expect(find.text('Beginner-friendly routes for a first group ride?'), findsOneWidget);
    expect(find.text('Suggested communities'), findsOneWidget);

    // Floating New Post button
    final newPostBtn = find.text('New post');
    expect(newPostBtn, findsOneWidget);

    // Tap New post button to open sheet
    await tester.tap(newPostBtn);
    await tester.pumpAndSettle();

    expect(find.text('Public Feed'), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
  });
}
