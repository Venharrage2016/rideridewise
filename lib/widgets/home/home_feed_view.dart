import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'discover_communities_view.dart';
import 'start_community_wizard.dart';
import 'create_post_view.dart';
import 'post_comments_view.dart';

class HomeFeedPost {
  final String id;
  final String communityName;
  final String author;
  final String timeAgo;
  final String title;
  final String? bodyText;
  final bool hasImage;
  int upvotes;
  int commentsCount;
  bool isJoined;
  bool isUpvoted;

  HomeFeedPost({
    required this.id,
    required this.communityName,
    required this.author,
    required this.timeAgo,
    required this.title,
    this.bodyText,
    this.hasImage = false,
    required this.upvotes,
    required this.commentsCount,
    this.isJoined = true,
    this.isUpvoted = false,
  });
}

class HomeFeedView extends StatefulWidget {
  final List<CreatedCommunityData> userCommunities;
  final VoidCallback onOpenDrawer;
  final VoidCallback onDiscoverCommunitiesTap;
  final VoidCallback onStartCommunityTap;
  final ValueChanged<CommunityModel>? onCommunityTap;

  const HomeFeedView({
    super.key,
    this.userCommunities = const [],
    required this.onOpenDrawer,
    required this.onDiscoverCommunitiesTap,
    required this.onStartCommunityTap,
    this.onCommunityTap,
  });

  @override
  State<HomeFeedView> createState() => _HomeFeedViewState();
}

class _HomeFeedViewState extends State<HomeFeedView> {
  late final List<HomeFeedPost> _feedPosts = [
    HomeFeedPost(
      id: 'feed_1',
      communityName: 'c/FixieRiders',
      author: 'u/chain_reaction',
      timeAgo: '4d',
      title: 'Finally dialed in my saddle height after a proper bike fit',
      hasImage: true,
      upvotes: 2300,
      commentsCount: 113,
      isJoined: true,
    ),
    HomeFeedPost(
      id: 'feed_2',
      communityName: 'c/ManilaCyclists',
      author: 'u/spokes_and_coffee',
      timeAgo: '3h',
      title: 'Beginner-friendly routes for a first group ride?',
      bodyText:
          'Planning my first group ride this weekend. Looking for flat, low-traffic routes under 30 km. Any recommendations?',
      hasImage: false,
      upvotes: 184,
      commentsCount: 47,
      isJoined: true,
    ),
    HomeFeedPost(
      id: 'feed_3',
      communityName: 'c/BikeFitPro',
      author: 'u/gearhead_mia',
      timeAgo: '1d',
      title: 'Handlebar reach feels too long. What stem length should I try?',
      bodyText:
          'Currently on a 110mm stem and feeling stretched out on long rides. Thinking of trying 80mm or 90mm.',
      hasImage: true,
      upvotes: 92,
      commentsCount: 38,
      isJoined: true,
    ),
  ];

  late final List<CommunityModel> _suggestedCommunities = [
    CommunityModel(
      id: 'fixie_riders_sugg',
      name: 'c/FixieRiders',
      description: 'A home for fixed-gear riders.',
      category: 'Cycling & Fits',
      stats: '2.4k riders',
      avatarText: 'FR',
      avatarBgColor: const Color(0xFF184938),
      icon: Icons.pedal_bike_rounded,
    ),
    CommunityModel(
      id: 'bike_fit_help_sugg',
      name: 'c/BikeFitHelp',
      description: 'Get bike fitting advice and tips.',
      category: 'Cycling & Fits',
      stats: '1.8k riders',
      avatarText: 'BH',
      avatarBgColor: const Color(0xFF2E6B52),
      icon: Icons.tune_rounded,
    ),
    CommunityModel(
      id: 'manila_cyclists_sugg',
      name: 'c/ManilaCyclists',
      description: 'Metro Manila cycling group.',
      category: 'Cycling & Fits',
      stats: '231k riders',
      avatarText: 'MC',
      avatarBgColor: const Color(0xFF1E523F),
      icon: Icons.directions_bike_rounded,
    ),
  ];

  bool get _hasJoinedOrCreated =>
      widget.userCommunities.isNotEmpty ||
      _feedPosts.any((p) => p.isJoined);

  void _showCreatePostSheet() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePostView(
          userCommunities: widget.userCommunities,
          onClose: () => Navigator.of(context).pop(),
          onPostCreated: (postData) {
            Navigator.of(context).pop();

            setState(() {
              _feedPosts.insert(
                0,
                HomeFeedPost(
                  id: 'new_post_${DateTime.now().millisecondsSinceEpoch}',
                  communityName: postData['communityName'] ?? 'Public Feed',
                  author: 'u/you',
                  timeAgo: 'Just now',
                  title: postData['title'],
                  bodyText: postData['bodyText'],
                  hasImage: postData['hasPhoto'] == true ||
                      postData['hasVideo'] == true,
                  upvotes: 1,
                  commentsCount: 0,
                  isJoined: true,
                ),
              );
            });

            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  'Post published to ${postData['communityName']}!',
                  style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                ),
                backgroundColor: const Color(0xFF184938),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openPostComments(HomeFeedPost post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PostCommentsView(
          postId: post.id,
          communityName: post.communityName,
          author: post.author,
          timeAgo: post.timeAgo,
          title: post.title,
          bodyText: post.bodyText,
          imageUrl: post.hasImage ? 'assets/Post/Post image.png' : null,
          initialUpvotes: post.upvotes,
          initialCommentsCount: post.commentsCount,
          onBack: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _toggleUpvote(HomeFeedPost post) {
    setState(() {
      if (post.isUpvoted) {
        post.isUpvoted = false;
        post.upvotes--;
      } else {
        post.isUpvoted = true;
        post.upvotes++;
      }
    });
  }

  void _toggleJoinSuggested(CommunityModel community) {
    setState(() {
      community.isJoined = !community.isJoined;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          community.isJoined
              ? 'Joined ${community.name}'
              : 'Left ${community.name}',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: community.isJoined
            ? const Color(0xFF184938)
            : const Color(0xFF5E7065),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Column(
          children: [
            // Top Search Bar (with Hamburger Menu, Logo.png, Search RideWise & 🔍 icon)
            _buildRideWiseSearchBar(),

            // Main Feed Content
            Expanded(
              child: SingleChildScrollView(
                child: _hasJoinedOrCreated
                    ? _buildPopulatedFeed()
                    : _buildEmptyFeed(),
              ),
            ),
          ],
        ),

        // Floating New Post Button
        Positioned(
          right: 20.0,
          bottom: 20.0,
          child: FloatingActionButton.extended(
            onPressed: _showCreatePostSheet,
            backgroundColor: const Color(0xFF184938),
            foregroundColor: Colors.white,
            elevation: 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24.0),
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              'New post',
              style: GoogleFonts.manrope(
                fontSize: 14.0,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRideWiseSearchBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      color: const Color(0xFFF7F9F6),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(
              Icons.menu_rounded,
              color: Color(0xFF152C22),
              size: 24,
            ),
            onPressed: widget.onOpenDrawer,
            tooltip: 'Open Menu',
          ),
          const SizedBox(width: 8.0),
          Expanded(
            child: Container(
              padding:
                  const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24.0),
                border: Border.all(color: const Color(0xFFE4ECE5)),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x06000000),
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12.0),
                    child: Image.asset(
                      'assets/icon/Logo.png',
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
                        width: 22,
                        height: 22,
                        decoration: const BoxDecoration(
                          color: Color(0xFF184938),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.directions_bike_rounded,
                          size: 14,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10.0),
                  Expanded(
                    child: Text(
                      'Search RideWise',
                      style: GoogleFonts.inter(
                        fontSize: 13.0,
                        color: const Color(0xFF75877C),
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.search_rounded,
                    color: Color(0xFF8A998E),
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyFeed() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
      child: Column(
        children: [
          const SizedBox(height: 12.0),

          // Empty state circular bicycle badge
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: Color(0xFFEEF5EF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.directions_bike_rounded,
              size: 40,
              color: Color(0xFF184938),
            ),
          ),
          const SizedBox(height: 20.0),

          Text(
            'Your feed is empty',
            style: GoogleFonts.manrope(
              fontSize: 20.0,
              fontWeight: FontWeight.w800,
              color: const Color(0xFF152C22),
            ),
          ),
          const SizedBox(height: 8.0),

          Text(
            'Join a community to see posts from riders who share your interests.',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 13.0,
              color: const Color(0xFF5E7065),
              height: 1.4,
            ),
          ),
          const SizedBox(height: 24.0),

          // Action Buttons
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onDiscoverCommunitiesTap,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF184938),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 14.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.0),
                ),
              ),
              child: Text(
                'Discover communities',
                style: GoogleFonts.manrope(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12.0),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: widget.onStartCommunityTap,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: Text(
                'Start a community',
                style: GoogleFonts.manrope(
                  fontSize: 14.0,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF184938),
                side: const BorderSide(color: Color(0xFFE5EBE6)),
                padding: const EdgeInsets.symmetric(vertical: 14.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14.0),
                ),
              ),
            ),
          ),
          const SizedBox(height: 36.0),

          // Suggested Communities Horizontal Carousel
          _buildSuggestedCommunitiesSection(),
        ],
      ),
    );
  }

  Widget _buildPopulatedFeed() {
    return Column(
      children: [
        // Post 1
        _buildFeedPostCard(_feedPosts[0]),
        const SizedBox(height: 12.0),

        // Post 2
        _buildFeedPostCard(_feedPosts[1]),
        const SizedBox(height: 16.0),

        // Suggested Communities Carousel inserted between posts
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: _buildSuggestedCommunitiesSection(),
        ),
        const SizedBox(height: 16.0),

        // Post 3
        if (_feedPosts.length > 2) _buildFeedPostCard(_feedPosts[2]),
        const SizedBox(height: 80.0),
      ],
    );
  }

  Widget _buildSuggestedCommunitiesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Suggested communities',
          style: GoogleFonts.manrope(
            fontSize: 15.0,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF152C22),
          ),
        ),
        const SizedBox(height: 12.0),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _suggestedCommunities.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12.0),
            itemBuilder: (context, index) {
              final c = _suggestedCommunities[index];
              return _buildSuggestedCommunityCard(c);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSuggestedCommunityCard(CommunityModel c) {
    return GestureDetector(
      onTap: () => widget.onCommunityTap?.call(c),
      child: Container(
        width: 150,
        padding: const EdgeInsets.all(14.0),
        decoration: BoxDecoration(
          color: const Color(0xFFFAFCFA),
          borderRadius: BorderRadius.circular(16.0),
          border: Border.all(color: const Color(0xFFE5EBE6)),
        ),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: c.avatarBgColor,
                shape: BoxShape.circle,
              ),
              child: Icon(
                c.icon ?? Icons.groups_rounded,
                color: Colors.white,
                size: 22,
              ),
            ),
            const SizedBox(height: 8.0),
            Text(
              c.name,
              style: GoogleFonts.manrope(
                fontSize: 13.0,
                fontWeight: FontWeight.w700,
                color: const Color(0xFF152C22),
              ),
              overflow: TextOverflow.ellipsis,
            ),
            Text(
              c.stats,
              style: GoogleFonts.inter(
                fontSize: 10.0,
                color: const Color(0xFF75877C),
              ),
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 30,
              child: ElevatedButton(
                onPressed: () => _toggleJoinSuggested(c),
                style: ElevatedButton.styleFrom(
                  backgroundColor: c.isJoined
                      ? const Color(0xFFEEF5EF)
                      : const Color(0xFF184938),
                  foregroundColor: c.isJoined
                      ? const Color(0xFF184938)
                      : Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                ),
                child: Text(
                  c.isJoined ? 'Joined' : 'Join',
                  style: GoogleFonts.inter(
                    fontSize: 11.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedPostCard(HomeFeedPost post) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: Color(0xFFE5EBE6), width: 1.0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Post Header
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFF184938),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.directions_bike_rounded,
                  size: 16,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                post.communityName,
                style: GoogleFonts.manrope(
                  fontSize: 13.0,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF152C22),
                ),
              ),
              Text(
                ' · ${post.timeAgo}',
                style: GoogleFonts.inter(
                  fontSize: 11.0,
                  color: const Color(0xFF75877C),
                ),
              ),
              const Spacer(),
              const Icon(
                Icons.more_vert_rounded,
                size: 18,
                color: Color(0xFF8A998E),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          // Title
          Text(
            post.title,
            style: GoogleFonts.manrope(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF152C22),
              height: 1.35,
            ),
          ),

          if (post.bodyText != null) ...[
            const SizedBox(height: 6.0),
            Text(
              post.bodyText!,
              style: GoogleFonts.inter(
                fontSize: 13.0,
                color: const Color(0xFF5E7065),
                height: 1.4,
              ),
            ),
          ],

          if (post.hasImage) ...[
            const SizedBox(height: 12.0),
            Container(
              height: 180.0,
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF184938),
                borderRadius: BorderRadius.circular(14.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(14.0),
                child: Image.asset(
                  'assets/Post/Post image.png',
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Center(
                    child: Icon(
                      Icons.pedal_bike_rounded,
                      size: 48,
                      color: Color(0xFF86CE90),
                    ),
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 14.0),

          // Upvote & Comment Actions
          Row(
            children: [
              GestureDetector(
                onTap: () => _toggleUpvote(post),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: post.isUpvoted
                        ? const Color(0xFFEEF5EF)
                        : const Color(0xFFFAFCFA),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(
                      color: post.isUpvoted
                          ? const Color(0xFF86CE90)
                          : const Color(0xFFE5EBE6),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.arrow_upward_rounded,
                        size: 14,
                        color: post.isUpvoted
                            ? const Color(0xFF184938)
                            : const Color(0xFF5E7065),
                      ),
                      const SizedBox(width: 4.0),
                      Text(
                        '${post.upvotes}',
                        style: GoogleFonts.inter(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: post.isUpvoted
                              ? const Color(0xFF184938)
                              : const Color(0xFF152C22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10.0),

              GestureDetector(
                onTap: () => _openPostComments(post),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12.0,
                    vertical: 6.0,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFAFCFA),
                    borderRadius: BorderRadius.circular(20.0),
                    border: Border.all(color: const Color(0xFFE5EBE6)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.chat_bubble_outline_rounded,
                        size: 14,
                        color: Color(0xFF5E7065),
                      ),
                      const SizedBox(width: 4.0),
                      Text(
                        '${post.commentsCount}',
                        style: GoogleFonts.inter(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF152C22),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
