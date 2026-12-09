import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class CommentModel {
  final String id;
  final String author;
  final String timeAgo;
  final String text;
  int upvotes;
  bool isUpvoted;
  final List<CommentModel> replies;
  bool isCollapsed;

  CommentModel({
    required this.id,
    required this.author,
    required this.timeAgo,
    required this.text,
    required this.upvotes,
    this.isUpvoted = false,
    List<CommentModel>? replies,
    this.isCollapsed = false,
  }) : replies = replies ?? [];
}

class PostCommentsView extends StatefulWidget {
  final String postId;
  final String communityName;
  final String author;
  final String timeAgo;
  final String title;
  final String? bodyText;
  final String? imageUrl;
  final int initialUpvotes;
  final int initialCommentsCount;
  final String currentUserHandle;
  final VoidCallback onBack;

  const PostCommentsView({
    super.key,
    required this.postId,
    required this.communityName,
    required this.author,
    required this.timeAgo,
    required this.title,
    this.bodyText,
    this.imageUrl,
    required this.initialUpvotes,
    required this.initialCommentsCount,
    this.currentUserHandle = 'spokes_and_coffee',
    required this.onBack,
  });

  @override
  State<PostCommentsView> createState() => _PostCommentsViewState();
}

class _PostCommentsViewState extends State<PostCommentsView> {
  late int _upvotesCount = widget.initialUpvotes;
  bool _isUpvoted = false;
  String _selectedSort = 'Best';

  final TextEditingController _commentController = TextEditingController();
  final FocusNode _commentFocusNode = FocusNode();
  CommentModel? _replyingToComment;

  late final List<CommentModel> _commentsList = [
    CommentModel(
      id: 'c1',
      author: 'gearhead_maria',
      timeAgo: '1d',
      text:
          '46×17 is the sweet spot for rolling hills. Dropped from 48×16 last season and my knees thank me.',
      upvotes: 24,
      replies: [
        CommentModel(
          id: 'c1_1',
          author: 'spokesmith_dan',
          timeAgo: '21h',
          text:
              'Seconding this. Keeps cadence up on climbs without spinning out on the way down.',
          upvotes: 8,
          replies: [
            CommentModel(
              id: 'c1_1_1',
              author: 'gearhead_maria',
              timeAgo: '20h',
              text: 'Skid patches wear more evenly too.',
              upvotes: 3,
            ),
          ],
          isCollapsed: true, // Collapsed by default -> shows "1 more reply"
        ),
      ],
    ),
    CommentModel(
      id: 'c2',
      author: 'velo_nina',
      timeAgo: '1d',
      text:
          'Short punchy climbs? Go 46×18. Long grinds? Even 44×17 works wonders. Don\'t sacrifice knee longevity for speed.',
      upvotes: 19,
      replies: [
        CommentModel(
          id: 'c2_1',
          author: widget.currentUserHandle,
          timeAgo: 'Just now',
          text: 'that depends on how you use it',
          upvotes: 1,
          isUpvoted: true,
        ),
      ],
    ),
    CommentModel(
      id: 'c3',
      author: 'tracklord_ben',
      timeAgo: '18h',
      text:
          'Always keep a spare cog in your gear bag if you do weekend hill rides outside the city.',
      upvotes: 11,
      replies: [
        CommentModel(
          id: 'c3_1',
          author: 'chain_reaction',
          timeAgo: '12h',
          text:
              'Good call! Switches on fixed setups take less than 10 mins at the trailhead.',
          upvotes: 5,
        ),
        CommentModel(
          id: 'c3_2',
          author: 'fixed_julian',
          timeAgo: '6h',
          text: '15mm wrench is my permanent jersey pocket companion.',
          upvotes: 4,
        ),
      ],
      isCollapsed: true, // Collapsed by default -> shows "2 more replies"
    ),
  ];

  int get _totalCommentsCount {
    int count = 0;
    void countRecursive(List<CommentModel> list) {
      for (var c in list) {
        count++;
        countRecursive(c.replies);
      }
    }

    countRecursive(_commentsList);
    return count;
  }

  void _togglePostUpvote() {
    setState(() {
      if (_isUpvoted) {
        _isUpvoted = false;
        _upvotesCount--;
      } else {
        _isUpvoted = true;
        _upvotesCount++;
      }
    });
  }

  void _toggleCommentUpvote(CommentModel comment) {
    setState(() {
      if (comment.isUpvoted) {
        comment.isUpvoted = false;
        comment.upvotes--;
      } else {
        comment.isUpvoted = true;
        comment.upvotes++;
      }
    });
  }

  void _submitComment() {
    final text = _commentController.text.trim();
    if (text.isEmpty) return;

    final newComment = CommentModel(
      id: 'comment_${DateTime.now().millisecondsSinceEpoch}',
      author: widget.currentUserHandle,
      timeAgo: 'Just now',
      text: text,
      upvotes: 1,
      isUpvoted: true,
    );

    setState(() {
      if (_replyingToComment != null) {
        _replyingToComment!.replies.add(newComment);
        _replyingToComment!.isCollapsed = false; // Expand thread to reveal reply
        _replyingToComment = null;
      } else {
        _commentsList.insert(0, newComment);
      }
      _commentController.clear();
    });

    FocusScope.of(context).unfocus();

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Comment posted!',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        backgroundColor: const Color(0xFF184938),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void _startReplyTo(CommentModel comment) {
    setState(() {
      _replyingToComment = comment;
      comment.isCollapsed = false; // Ensure target comment is uncollapsed
    });
    _commentFocusNode.requestFocus();
  }

  Color _getAvatarColor(String name) {
    final colors = [
      const Color(0xFF184938),
      const Color(0xFF2E6B52),
      const Color(0xFF1E523F),
      const Color(0xFF3B725A),
      const Color(0xFF4C856C),
    ];
    return colors[name.hashCode.abs() % colors.length];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        leadingWidth: 54,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: Center(
            child: GestureDetector(
              onTap: widget.onBack,
              child: Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFE5EBE6)),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  size: 18,
                  color: Color(0xFF152C22),
                ),
              ),
            ),
          ),
        ),
        title: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 6.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.0),
              border: Border.all(color: const Color(0xFFE5EBE6)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 20,
                  decoration: const BoxDecoration(
                    color: Color(0xFF184938),
                    shape: BoxShape.circle,
                  ),
                  child: Center(
                    child: Text(
                      widget.communityName.isNotEmpty
                          ? widget.communityName.replaceAll('c/', '')[0].toUpperCase()
                          : 'C',
                      style: GoogleFonts.manrope(
                        fontSize: 10.0,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8.0),
                Text(
                  widget.communityName,
                  style: GoogleFonts.manrope(
                    fontSize: 13.0,
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF152C22),
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16.0),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                border: Border.all(color: const Color(0xFFE5EBE6)),
              ),
              child: const Icon(
                Icons.more_horiz_rounded,
                size: 20,
                color: Color(0xFF152C22),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Scrollable Comments Body
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Author & Time
                  Text(
                    '${widget.author} · ${widget.timeAgo}',
                    style: GoogleFonts.inter(
                      fontSize: 12.0,
                      color: const Color(0xFF75877C),
                    ),
                  ),
                  const SizedBox(height: 8.0),

                  // Post Title
                  Text(
                    widget.title,
                    style: GoogleFonts.manrope(
                      fontSize: 20.0,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF152C22),
                      height: 1.3,
                    ),
                  ),
                  const SizedBox(height: 10.0),

                  // Body Text if present
                  if (widget.bodyText != null) ...[
                    Text(
                      widget.bodyText!,
                      style: GoogleFonts.inter(
                        fontSize: 14.0,
                        color: const Color(0xFF5E7065),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 14.0),
                  ],

                  // Image preview if present
                  if (widget.imageUrl != null || widget.title.contains('fixie')) ...[
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color(0xFF184938),
                        borderRadius: BorderRadius.circular(16.0),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16.0),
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
                    const SizedBox(height: 14.0),
                  ],

                  // Post Action Badges Row (Upvote, Comments Count, Share)
                  Row(
                    children: [
                      // Upvote Badge
                      GestureDetector(
                        onTap: _togglePostUpvote,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14.0,
                            vertical: 8.0,
                          ),
                          decoration: BoxDecoration(
                            color: _isUpvoted
                                ? const Color(0xFFEEF5EF)
                                : const Color(0xFFFAFCFA),
                            borderRadius: BorderRadius.circular(20.0),
                            border: Border.all(
                              color: _isUpvoted
                                  ? const Color(0xFF86CE90)
                                  : const Color(0xFFE5EBE6),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.arrow_drop_up_rounded,
                                size: 20,
                                color: _isUpvoted
                                    ? const Color(0xFF184938)
                                    : const Color(0xFF152C22),
                              ),
                              const SizedBox(width: 4.0),
                              Text(
                                '$_upvotesCount',
                                style: GoogleFonts.inter(
                                  fontSize: 13.0,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF152C22),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),

                      // Dynamic Comment Counter Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFCFA),
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: const Color(0xFFE5EBE6)),
                        ),
                        child: Text(
                          '$_totalCommentsCount comments',
                          style: GoogleFonts.inter(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF152C22),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8.0),

                      // Share Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14.0,
                          vertical: 8.0,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFAFCFA),
                          borderRadius: BorderRadius.circular(20.0),
                          border: Border.all(color: const Color(0xFFE5EBE6)),
                        ),
                        child: Text(
                          'Share',
                          style: GoogleFonts.inter(
                            fontSize: 13.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF152C22),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20.0),
                  const Divider(color: Color(0xFFE5EBE6), height: 1.0),
                  const SizedBox(height: 16.0),

                  // Comments Header & Sort Dropdown
                  Row(
                    children: [
                      Text(
                        'Comments',
                        style: GoogleFonts.manrope(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF152C22),
                        ),
                      ),
                      const Spacer(),
                      PopupMenuButton<String>(
                        initialValue: _selectedSort,
                        onSelected: (val) {
                          setState(() {
                            _selectedSort = val;
                          });
                        },
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        itemBuilder: (context) => [
                          PopupMenuItem(
                            value: 'Best',
                            child: Text(
                              'Best',
                              style: GoogleFonts.inter(
                                fontSize: 13.0,
                                fontWeight: _selectedSort == 'Best'
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'Top',
                            child: Text(
                              'Top',
                              style: GoogleFonts.inter(
                                fontSize: 13.0,
                                fontWeight: _selectedSort == 'Top'
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'New',
                            child: Text(
                              'New',
                              style: GoogleFonts.inter(
                                fontSize: 13.0,
                                fontWeight: _selectedSort == 'New'
                                    ? FontWeight.w700
                                    : FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        child: Row(
                          children: [
                            Text(
                              _selectedSort,
                              style: GoogleFonts.manrope(
                                fontSize: 13.0,
                                fontWeight: FontWeight.w700,
                                color: const Color(0xFF184938),
                              ),
                            ),
                            const SizedBox(width: 2.0),
                            const Icon(
                              Icons.arrow_drop_down_rounded,
                              color: Color(0xFF184938),
                              size: 18,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16.0),

                  // Comments Thread Tree
                  ..._commentsList.map((comment) => _buildCommentTree(comment, depth: 0)),

                  const SizedBox(height: 40.0),
                ],
              ),
            ),
          ),

          // Replying to Indicator Banner if active
          if (_replyingToComment != null) ...[
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
              color: const Color(0xFFEEF5EF),
              child: Row(
                children: [
                  Text(
                    'Replying to @${_replyingToComment!.author}',
                    style: GoogleFonts.inter(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                      color: const Color(0xFF184938),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _replyingToComment = null;
                      });
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      size: 16,
                      color: Color(0xFF184938),
                    ),
                  ),
                ],
              ),
            ),
          ],

          // Sticky Bottom Input Bar ("+ Join the conversation")
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(
                top: BorderSide(color: Color(0xFFE5EBE6), width: 1.0),
              ),
            ),
            child: SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 4.0),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAFCFA),
                  borderRadius: BorderRadius.circular(24.0),
                  border: Border.all(color: const Color(0xFFE5EBE6)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.add_rounded,
                      color: Color(0xFF184938),
                      size: 20,
                    ),
                    const SizedBox(width: 8.0),
                    Expanded(
                      child: TextField(
                        controller: _commentController,
                        focusNode: _commentFocusNode,
                        style: GoogleFonts.inter(
                          fontSize: 13.0,
                          color: const Color(0xFF152C22),
                        ),
                        decoration: InputDecoration(
                          hintText: _replyingToComment != null
                              ? 'Replying to @${_replyingToComment!.author}...'
                              : 'Join the conversation',
                          hintStyle: GoogleFonts.inter(
                            fontSize: 13.0,
                            color: const Color(0xFF75877C),
                          ),
                          border: InputBorder.none,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10.0),
                        ),
                        onSubmitted: (_) => _submitComment(),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.send_rounded,
                        color: Color(0xFF184938),
                        size: 18,
                      ),
                      onPressed: _submitComment,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCommentTree(CommentModel comment, {required int depth}) {
    final double leftIndent = depth * 16.0;

    return Padding(
      padding: EdgeInsets.only(left: leftIndent, top: 8.0, bottom: 8.0),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          // Vertical Thread Indentation Line for nested replies
          if (depth > 0)
            Positioned(
              left: -12,
              top: 0,
              bottom: 0,
              child: Container(
                width: 2,
                decoration: BoxDecoration(
                  color: const Color(0xFFE5EBE6),
                  borderRadius: BorderRadius.circular(1.0),
                ),
              ),
            ),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Author Header Row
              Row(
                children: [
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      color: _getAvatarColor(comment.author),
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: Text(
                        comment.author.isNotEmpty
                            ? comment.author[0].toUpperCase()
                            : 'U',
                        style: GoogleFonts.manrope(
                          fontSize: 11.0,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  Text(
                    comment.author,
                    style: GoogleFonts.manrope(
                      fontSize: 13.0,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF152C22),
                    ),
                  ),
                  Text(
                    ' · ${comment.timeAgo}',
                    style: GoogleFonts.inter(
                      fontSize: 11.0,
                      color: const Color(0xFF75877C),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6.0),

              // Comment Body Text
              Text(
                comment.text,
                style: GoogleFonts.inter(
                  fontSize: 13.0,
                  color: const Color(0xFF152C22),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 8.0),

              // Action Bar (More, Reply, Upvotes)
              Row(
                children: [
                  const Icon(
                    Icons.more_horiz_rounded,
                    size: 16,
                    color: Color(0xFF8A998E),
                  ),
                  const SizedBox(width: 12.0),
                  GestureDetector(
                    onTap: () => _startReplyTo(comment),
                    child: Text(
                      'Reply',
                      style: GoogleFonts.manrope(
                        fontSize: 12.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF75877C),
                      ),
                    ),
                  ),
                  const Spacer(),

                  // Comment Upvote Button
                  GestureDetector(
                    onTap: () => _toggleCommentUpvote(comment),
                    child: Row(
                      children: [
                        Icon(
                          Icons.arrow_drop_up_rounded,
                          size: 18,
                          color: comment.isUpvoted
                              ? const Color(0xFF184938)
                              : const Color(0xFF75877C),
                        ),
                        const SizedBox(width: 2.0),
                        Text(
                          '${comment.upvotes}',
                          style: GoogleFonts.inter(
                            fontSize: 12.0,
                            fontWeight: FontWeight.w700,
                            color: comment.isUpvoted
                                ? const Color(0xFF184938)
                                : const Color(0xFF5E7065),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              // Nested Replies List or Compressed "X More Replies"
              if (comment.replies.isNotEmpty) ...[
                const SizedBox(height: 6.0),
                if (comment.isCollapsed) ...[
                  Padding(
                    padding: const EdgeInsets.only(left: 8.0, top: 4.0, bottom: 4.0),
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          comment.isCollapsed = false;
                        });
                      },
                      child: Text(
                        '${comment.replies.length} more ${comment.replies.length == 1 ? 'reply' : 'replies'}',
                        style: GoogleFonts.manrope(
                          fontSize: 12.0,
                          fontWeight: FontWeight.w800,
                          color: const Color(0xFF184938),
                        ),
                      ),
                    ),
                  ),
                ] else ...[
                  ...comment.replies.map(
                    (reply) => _buildCommentTree(reply, depth: depth + 1),
                  ),
                  if (depth >= 1) ...[
                    Padding(
                      padding: const EdgeInsets.only(left: 8.0, top: 2.0),
                      child: GestureDetector(
                        onTap: () {
                          setState(() {
                            comment.isCollapsed = true;
                          });
                        },
                        child: Text(
                          'Collapse thread',
                          style: GoogleFonts.inter(
                            fontSize: 11.0,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF75877C),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ],
      ),
    );
  }
}
