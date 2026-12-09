import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'discover_communities_view.dart';
import 'create_post_view.dart';
import 'post_comments_view.dart';

class CommunityPost {
  final String id;
  final String author;
  final String timeAgo;
  final String title;
  final String? bodyText;
  final bool hasImage;
  int upvotes;
  int commentsCount;
  bool isUpvoted;

  CommunityPost({
    required this.id,
    required this.author,
    required this.timeAgo,
    required this.title,
    this.bodyText,
    this.hasImage = false,
    required this.upvotes,
    required this.commentsCount,
    this.isUpvoted = false,
  });
}

class CommunityDetailView extends StatefulWidget {
  final CommunityModel community;
  final VoidCallback onBack;

  const CommunityDetailView({
    super.key,
    required this.community,
    required this.onBack,
  });

  @override
  State<CommunityDetailView> createState() => _CommunityDetailViewState();
}

class _CommunityDetailViewState extends State<CommunityDetailView> {
  late bool _isJoined;
  String _selectedTab = 'Hot'; // 'Hot', 'New', 'Top'
  String _notificationSetting = 'Popular posts'; // 'Mute', 'All new posts', 'Popular posts', 'Off'
  bool _isMuted = false;

  late final List<CommunityPost> _posts = [
    CommunityPost(
      id: 'post_1',
      author: 'u/chain_reaction',
      timeAgo: '5h',
      title: 'Rebuilt my fixie with a flip-flop hub. Here is the result',
      hasImage: true,
      upvotes: 412,
      commentsCount: 58,
    ),
    CommunityPost(
      id: 'post_2',
      author: 'u/brakeless_ben',
      timeAgo: '1d',
      title: 'Best gear ratio for city riding with a few hills?',
      bodyText:
          'Currently on 48×16 and struggling on slight climbs. Thinking of switching to 46×17. Thoughts?',
      hasImage: false,
      upvotes: 97,
      commentsCount: 41,
    ),
    CommunityPost(
      id: 'post_3',
      author: 'u/velo_ninja',
      timeAgo: '2d',
      title: 'Weekend night ride route across BGC and Makati bike lanes',
      bodyText:
          'Smooth pavement, clear night air, and great coffee stops. Drop your favorite night ride spots below!',
      hasImage: false,
      upvotes: 184,
      commentsCount: 29,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _isJoined = widget.community.isJoined;
  }

  void _toggleJoin() {
    setState(() {
      _isJoined = !_isJoined;
      widget.community.isJoined = _isJoined;
    });

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _isJoined
              ? 'Joined ${widget.community.name}'
              : 'Left ${widget.community.name}',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor:
            _isJoined ? const Color(0xFF184938) : const Color(0xFF5E7065),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  IconData get _notificationBellIcon {
    if (_isMuted || _notificationSetting == 'Off') {
      return Icons.notifications_off_outlined;
    }
    if (_notificationSetting == 'All new posts') {
      return Icons.notifications_active_outlined;
    }
    return Icons.notifications_outlined;
  }

  void _showNotificationSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20.0)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 20.0,
                vertical: 16.0,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Drag indicator
                  Center(
                    child: Container(
                      width: 36,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFE4ECE5),
                        borderRadius: BorderRadius.circular(2.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Header
                  Text(
                    'Notifications',
                    style: GoogleFonts.manrope(
                      fontSize: 18.0,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF152C22),
                    ),
                  ),
                  const SizedBox(height: 2.0),
                  Text(
                    widget.community.name,
                    style: GoogleFonts.inter(
                      fontSize: 12.0,
                      color: const Color(0xFF75877C),
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Mute toggle option
                  Container(
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFAFCFA),
                      borderRadius: BorderRadius.circular(14.0),
                      border: Border.all(color: const Color(0xFFE5EBE6)),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.volume_off_outlined,
                          color: Color(0xFF152C22),
                          size: 22,
                        ),
                        const SizedBox(width: 14.0),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Mute',
                                style: GoogleFonts.manrope(
                                  fontSize: 14.0,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF152C22),
                                ),
                              ),
                              const SizedBox(height: 1.0),
                              Text(
                                'Hide everything from this community',
                                style: GoogleFonts.inter(
                                  fontSize: 11.0,
                                  color: const Color(0xFF75877C),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _isMuted,
                          activeColor: const Color(0xFF184938),
                          onChanged: (val) {
                            setSheetState(() {
                              _isMuted = val;
                              if (val) {
                                _notificationSetting = 'Off';
                              } else {
                                _notificationSetting = 'Popular posts';
                              }
                            });
                            setState(() {});
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16.0),

                  // Notification Choices
                  _buildNotificationChoice(
                    title: 'All new posts',
                    subtitle: 'Get notified whenever someone posts',
                    icon: Icons.notifications_outlined,
                    keyName: 'All new posts',
                    setSheetState: setSheetState,
                  ),
                  _buildNotificationChoice(
                    title: 'Popular posts',
                    subtitle: 'Only the highlights from this community',
                    icon: Icons.notifications_active_outlined,
                    keyName: 'Popular posts',
                    setSheetState: setSheetState,
                  ),
                  _buildNotificationChoice(
                    title: 'Off',
                    subtitle: 'No notifications from this community',
                    icon: Icons.notifications_off_outlined,
                    keyName: 'Off',
                    setSheetState: setSheetState,
                  ),
                  const SizedBox(height: 12.0),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNotificationChoice({
    required String title,
    required String subtitle,
    required IconData icon,
    required String keyName,
    required StateSetter setSheetState,
  }) {
    final bool isSelected = _notificationSetting == keyName;

    return ListTile(
      onTap: () {
        setSheetState(() {
          _notificationSetting = keyName;
          if (keyName == 'Off') {
            _isMuted = true;
          } else {
            _isMuted = false;
          }
        });
        setState(() {});
        Navigator.pop(context);
      },
      contentPadding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
      leading: Icon(
        icon,
        color: isSelected ? const Color(0xFF184938) : const Color(0xFF5E7065),
        size: 22,
      ),
      title: Text(
        title,
        style: GoogleFonts.manrope(
          fontSize: 14.0,
          fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
          color: const Color(0xFF152C22),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: GoogleFonts.inter(
          fontSize: 11.0,
          color: const Color(0xFF75877C),
        ),
      ),
      trailing: isSelected
          ? const Icon(
              Icons.check_rounded,
              color: Color(0xFF184938),
              size: 20,
            )
          : null,
    );
  }

  void _toggleUpvote(CommunityPost post) {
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

  void _openPostComments(CommunityPost post) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PostCommentsView(
          postId: post.id,
          communityName: widget.community.name,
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

  void _showCreatePostSheet() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CreatePostView(
          initialCommunity: widget.community,
          onClose: () => Navigator.of(context).pop(),
          onPostCreated: (postData) {
            Navigator.of(context).pop();

            setState(() {
              _posts.insert(
                0,
                CommunityPost(
                  id: 'new_community_post_${DateTime.now().millisecondsSinceEpoch}',
                  author: 'u/you',
                  timeAgo: 'Just now',
                  title: postData['title'],
                  bodyText: postData['bodyText'],
                  hasImage: postData['hasPhoto'] == true ||
                      postData['hasVideo'] == true,
                  upvotes: 1,
                  commentsCount: 0,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F6),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Banner with Action Controls Overlay
            Stack(
              clipBehavior: Clip.none,
              children: [
                // Banner Image / Background
                Container(
                  height: 150.0,
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: Color(0xFF184938),
                  ),
                  child: Image.asset(
                    'assets/banner/Banner.png',
                    width: double.infinity,
                    height: 150.0,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF184938), Color(0xFF2E6B52)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.directions_bike_rounded,
                            size: 60,
                            color: Color(0x33FFFFFF),
                          ),
                        ),
                      );
                    },
                  ),
                ),

                // Top Floating Action Buttons (Back, Search, Options)
                Positioned(
                  top: MediaQuery.of(context).padding.top + 8.0,
                  left: 16.0,
                  right: 16.0,
                  child: Row(
                    children: [
                      _buildHeaderCircleButton(
                        icon: Icons.arrow_back_rounded,
                        onTap: widget.onBack,
                      ),
                      const Spacer(),
                      _buildHeaderCircleButton(
                        icon: Icons.search_rounded,
                        onTap: () {},
                      ),
                      const SizedBox(width: 8.0),
                      _buildHeaderCircleButton(
                        icon: Icons.more_vert_rounded,
                        onTap: () {},
                      ),
                    ],
                  ),
                ),

                // Overlapping Community Avatar Badge
                Positioned(
                  left: 20.0,
                  bottom: -28.0,
                  child: Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: widget.community.avatarBgColor,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3.5),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x14000000),
                          blurRadius: 8,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: widget.community.icon != null
                        ? Icon(
                            widget.community.icon,
                            color: Colors.white,
                            size: 28,
                          )
                        : Text(
                            widget.community.avatarText,
                            style: GoogleFonts.manrope(
                              fontSize: 20.0,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                  ),
                ),
              ],
            ),

            // Main Info Header Section below Banner
            Padding(
              padding: const EdgeInsets.fromLTRB(20.0, 36.0, 20.0, 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Join / Notification Action Row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.community.name,
                          style: GoogleFonts.manrope(
                            fontSize: 22.0,
                            fontWeight: FontWeight.w800,
                            color: const Color(0xFF152C22),
                            letterSpacing: -0.3,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 12.0),

                      // Joined / Join Button
                      OutlinedButton.icon(
                        onPressed: _toggleJoin,
                        icon: Icon(
                          _isJoined ? Icons.check_rounded : Icons.add_rounded,
                          size: 16,
                        ),
                        label: Text(
                          _isJoined ? 'Joined' : 'Join',
                          style: GoogleFonts.inter(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          backgroundColor: _isJoined
                              ? const Color(0xFFEEF5EF)
                              : const Color(0xFF184938),
                          foregroundColor: _isJoined
                              ? const Color(0xFF184938)
                              : Colors.white,
                          side: BorderSide(
                            color: _isJoined
                                ? const Color(0xFFD4E5D7)
                                : const Color(0xFF184938),
                          ),
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16.0,
                            vertical: 8.0,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20.0),
                          ),
                        ),
                      ),

                      // Notification Bell Button (when joined)
                      if (_isJoined) ...[
                        const SizedBox(width: 8.0),
                        GestureDetector(
                          onTap: _showNotificationSheet,
                          child: Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFAFCFA),
                              shape: BoxShape.circle,
                              border: Border.all(color: const Color(0xFFE5EBE6)),
                            ),
                            child: Icon(
                              _notificationBellIcon,
                              size: 18,
                              color: const Color(0xFF152C22),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10.0),

                  // Tag Badges Row
                  Wrap(
                    spacing: 6.0,
                    runSpacing: 6.0,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF5EF),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.language_rounded,
                              size: 12,
                              color: Color(0xFF184938),
                            ),
                            const SizedBox(width: 4.0),
                            Text(
                              'Public',
                              style: GoogleFonts.inter(
                                fontSize: 11.0,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFF184938),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF5EF),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          '#Fixie',
                          style: GoogleFonts.inter(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF184938),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8.0,
                          vertical: 3.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF5EF),
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        child: Text(
                          '#FixedGear',
                          style: GoogleFonts.inter(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF184938),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12.0),

                  // Description Text
                  Text(
                    widget.community.description,
                    style: GoogleFonts.inter(
                      fontSize: 13.0,
                      color: const Color(0xFF5E7065),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 18.0),

                  // Stats Metric Cards Grid (Riders / Online now)
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFCFA),
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(color: const Color(0xFFE5EBE6)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '2.4k',
                                style: GoogleFonts.manrope(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF152C22),
                                ),
                              ),
                              const SizedBox(height: 1.0),
                              Text(
                                'Riders',
                                style: GoogleFonts.inter(
                                  fontSize: 11.0,
                                  color: const Color(0xFF75877C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12.0),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(14.0),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFCFA),
                            borderRadius: BorderRadius.circular(14.0),
                            border: Border.all(color: const Color(0xFFE5EBE6)),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '126',
                                style: GoogleFonts.manrope(
                                  fontSize: 18.0,
                                  fontWeight: FontWeight.w800,
                                  color: const Color(0xFF152C22),
                                ),
                              ),
                              const SizedBox(height: 1.0),
                              Text(
                                'Online now',
                                style: GoogleFonts.inter(
                                  fontSize: 11.0,
                                  color: const Color(0xFF75877C),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20.0),

                  // Feed Sorting Filter Tabs Bar (Hot, New, Top)
                  Row(
                    children: ['Hot', 'New', 'Top'].map((tab) {
                      final bool isSelected = _selectedTab == tab;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedTab = tab),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 150),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16.0,
                              vertical: 8.0,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? const Color(0xFF184938)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20.0),
                              border: Border.all(
                                color: isSelected
                                    ? const Color(0xFF184938)
                                    : const Color(0xFFE5EBE6),
                              ),
                            ),
                            child: Text(
                              tab,
                              style: GoogleFonts.inter(
                                fontSize: 12.0,
                                fontWeight:
                                    isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected
                                    ? Colors.white
                                    : const Color(0xFF5E7065),
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            ),

            // Posts List Feed
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              itemCount: _posts.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16.0),
              itemBuilder: (context, index) {
                final post = _posts[index];
                return _buildPostCard(post);
              },
            ),

            const SizedBox(height: 80.0),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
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
    );
  }

  Widget _buildHeaderCircleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 36,
        height: 36,
        decoration: const BoxDecoration(
          color: Color(0x66000000),
          shape: BoxShape.circle,
        ),
        child: Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildPostCard(CommunityPost post) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.0),
        border: Border.all(color: const Color(0xFFE5EBE6)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06000000),
            blurRadius: 6,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Author Header Row
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: const BoxDecoration(
                  color: Color(0xFFEEF5EF),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  size: 16,
                  color: Color(0xFF152C22),
                ),
              ),
              const SizedBox(width: 8.0),
              Text(
                post.author,
                style: GoogleFonts.inter(
                  fontSize: 12.0,
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF152C22),
                ),
              ),
              const SizedBox(width: 6.0),
              Text(
                '· ${post.timeAgo}',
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

          // Post Title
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

          // Upvote & Comments Action Row
          Row(
            children: [
              // Upvote Button Pill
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

              // Comment Count Pill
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
