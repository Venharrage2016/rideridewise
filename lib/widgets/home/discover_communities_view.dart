import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'start_community_wizard.dart';

class CommunityModel {
  final String id;
  final String name;
  final String description;
  final String category;
  final String stats;
  final String avatarText;
  final Color avatarBgColor;
  final IconData? icon;
  bool isJoined;

  CommunityModel({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.stats,
    required this.avatarText,
    required this.avatarBgColor,
    this.icon,
    this.isJoined = false,
  });
}

class DiscoverCommunitiesView extends StatefulWidget {
  final List<CreatedCommunityData> userCommunities;
  final VoidCallback? onStartCommunity;
  final ValueChanged<CommunityModel>? onCommunityTap;
  final VoidCallback? onOpenDrawer;

  const DiscoverCommunitiesView({
    super.key,
    this.userCommunities = const [],
    this.onStartCommunity,
    this.onCommunityTap,
    this.onOpenDrawer,
  });

  @override
  State<DiscoverCommunitiesView> createState() =>
      _DiscoverCommunitiesViewState();
}

class _DiscoverCommunitiesViewState extends State<DiscoverCommunitiesView> {
  String _selectedTopic = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _topics = const [
    'All',
    'Cycling & Fits',
    'Sports',
    'Technology',
    'Places & Travel',
    'Internet Culture',
    'Pop Culture',
    'Q&As & Stories',
    'Games',
    'Movies & TV',
    'Business & Finance',
    'Education & Career',
    'Fashion & Beauty',
  ];

  late final List<CommunityModel> _defaultCommunities = [
    CommunityModel(
      id: 'manila_cyclists',
      name: 'c/ManilaCyclists',
      description:
          'The main community for cyclists in Metro Manila and nearby provinces. Share ride logs, group rides, and route alerts!',
      category: 'Cycling & Fits',
      stats: '231k weekly visitors',
      avatarText: 'MC',
      avatarBgColor: const Color(0xFF184938),
      icon: Icons.directions_bike_rounded,
    ),
    CommunityModel(
      id: 'fixie_riders',
      name: 'c/FixieRiders',
      description:
          'A friendly crew for track bike and fixie riders: share builds, trick tracks, steep climbs, and weekend night rides.',
      category: 'Cycling & Fits',
      stats: '18.5k weekly visitors',
      avatarText: 'FR',
      avatarBgColor: const Color(0xFF2E6B52),
      icon: Icons.pedal_bike_rounded,
    ),
    CommunityModel(
      id: 'bike_fit_pro',
      name: 'c/BikeFitPro',
      description:
          'Ask certified bicycle fitters about saddle pressure, knee pain, reach adjustments, and cleat alignment.',
      category: 'Cycling & Fits',
      stats: '42.8k weekly visitors',
      avatarText: 'BF',
      avatarBgColor: const Color(0xFF1E523F),
      icon: Icons.tune_rounded,
    ),
    CommunityModel(
      id: 'tech_philippines',
      name: 'c/Tech_Philippines',
      description:
          'A place where you can find the latest tech news, bike computer recommendations, power meters, and smart trainers.',
      category: 'Technology',
      stats: '231k weekly visitors',
      avatarText: 'TP',
      avatarBgColor: const Color(0xFF2C3E50),
      icon: Icons.memory_rounded,
    ),
    CommunityModel(
      id: 'twicememes',
      name: 'c/twicememes',
      description:
          'Share your favorite TWICE memes and fun pop culture banter on this sub-community dedicated to the K-pop girl group!',
      category: 'Pop Culture',
      stats: '6.9k weekly visitors',
      avatarText: 'TW',
      avatarBgColor: const Color(0xFFE91E63),
    ),
    CommunityModel(
      id: 'gravel_pinoys',
      name: 'c/GravelPinoys',
      description:
          'All about gravel bikes, bikepacking gear, unpaved trail routes, and long weekend adventures across the Philippines.',
      category: 'Sports',
      stats: '12.4k weekly visitors',
      avatarText: 'GP',
      avatarBgColor: const Color(0xFF8D6E63),
      icon: Icons.terrain_rounded,
    ),
    CommunityModel(
      id: 'urban_commuters',
      name: 'c/UrbanCommutersPH',
      description:
          'Bicycle commuting tips, bike lane condition reports, rainy day gear guides, and everyday city cycling advice.',
      category: 'Places & Travel',
      stats: '35.2k weekly visitors',
      avatarText: 'UC',
      avatarBgColor: const Color(0xFF37474F),
      icon: Icons.location_city_rounded,
    ),
    CommunityModel(
      id: 'mechanic_qna',
      name: 'c/BikeMechanicQnA',
      description:
          'Community Q&A for chain wax vs lube, hydraulic disc brake bleeding, indexing gears, and wheel truing.',
      category: 'Q&As & Stories',
      stats: '51.3k weekly visitors',
      avatarText: 'MQ',
      avatarBgColor: const Color(0xFF455A64),
      icon: Icons.build_rounded,
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CommunityModel> get _allCommunities {
    final list = <CommunityModel>[];

    // Add user created communities
    for (var i = 0; i < widget.userCommunities.length; i++) {
      final c = widget.userCommunities[i];
      list.add(
        CommunityModel(
          id: 'user_c_${c.name}',
          name: 'c/${c.name}',
          description: c.description.isNotEmpty
              ? c.description
              : 'Community created by you. Topics: ${c.topics.map((t) => '#$t').join(', ')}',
          category: 'Cycling & Fits',
          stats: '${c.type}${c.isMature ? ' · 18+' : ''} · Just created',
          avatarText: c.name.isNotEmpty ? c.name.substring(0, 1).toUpperCase() : 'C',
          avatarBgColor: const Color(0xFF184938),
          icon: Icons.groups_rounded,
          isJoined: true,
        ),
      );
    }

    list.addAll(_defaultCommunities);
    return list;
  }

  List<CommunityModel> get _filteredCommunities {
    return _allCommunities.where((community) {
      // Filter by Topic
      if (_selectedTopic != 'All') {
        if (_selectedTopic == 'Cycling & Fits') {
          if (community.category != 'Cycling & Fits' &&
              community.category != 'Sports') {
            return false;
          }
        } else if (community.category != _selectedTopic) {
          return false;
        }
      }

      // Filter by Search Query
      if (_searchQuery.trim().isNotEmpty) {
        final query = _searchQuery.toLowerCase().trim();
        final matchName = community.name.toLowerCase().contains(query);
        final matchDesc = community.description.toLowerCase().contains(query);
        final matchCat = community.category.toLowerCase().contains(query);
        return matchName || matchDesc || matchCat;
      }

      return true;
    }).toList();
  }

  void _toggleJoin(CommunityModel community) {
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
    final filteredList = _filteredCommunities;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Row(
            children: [
              IconButton(
                icon: const Icon(
                  Icons.menu_rounded,
                  color: Color(0xFF152C22),
                  size: 24,
                ),
                onPressed: widget.onOpenDrawer ??
                    () => Scaffold.of(context).openDrawer(),
                tooltip: 'Open Menu',
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  'Discover communities',
                  style: GoogleFonts.manrope(
                    fontSize: 24.0,
                    fontWeight: FontWeight.w800,
                    color: const Color(0xFF152C22),
                    letterSpacing: -0.4,
                  ),
                ),
              ),
              if (widget.onStartCommunity != null) ...[
                const SizedBox(width: 12.0),
                ElevatedButton.icon(
                  onPressed: widget.onStartCommunity,
                  icon: const Icon(Icons.add_rounded, size: 16),
                  label: Text(
                    'Create',
                    style: GoogleFonts.manrope(
                      fontSize: 12.0,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF184938),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14.0,
                      vertical: 10.0,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 20.0),

          // Search Input Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14.0, vertical: 2.0),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14.0),
              border: Border.all(color: const Color(0xFFE5EBE6)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x06000000),
                  blurRadius: 6,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.search_rounded,
                  color: Color(0xFF8A998E),
                  size: 20,
                ),
                const SizedBox(width: 10.0),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      setState(() {
                        _searchQuery = val;
                      });
                    },
                    style: GoogleFonts.inter(
                      fontSize: 13.0,
                      color: const Color(0xFF152C22),
                    ),
                    decoration: InputDecoration(
                      hintText: 'Search communities, topics, or keywords...',
                      hintStyle: GoogleFonts.inter(
                        fontSize: 13.0,
                        color: const Color(0xFF8A998E),
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 12.0),
                    ),
                  ),
                ),
                if (_searchQuery.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _searchController.clear();
                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    child: const Icon(
                      Icons.close_rounded,
                      color: Color(0xFF8A998E),
                      size: 18,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 24.0),

          // Explore communities by topic
          Text(
            'Explore communities by topic',
            style: GoogleFonts.manrope(
              fontSize: 15.0,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF152C22),
            ),
          ),
          const SizedBox(height: 12.0),

          // Horizontal Topic Chips List
          SizedBox(
            height: 38,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _topics.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8.0),
              itemBuilder: (context, index) {
                final topic = _topics[index];
                final isSelected = _selectedTopic == topic;

                return GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedTopic = topic;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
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
                      topic,
                      style: GoogleFonts.inter(
                        fontSize: 12.0,
                        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                        color: isSelected ? Colors.white : const Color(0xFF3B4D42),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 28.0),

          // Recommended for you Section
          Text(
            'Recommended for you',
            style: GoogleFonts.manrope(
              fontSize: 16.0,
              fontWeight: FontWeight.w700,
              color: const Color(0xFF152C22),
            ),
          ),
          const SizedBox(height: 14.0),

          if (filteredList.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16.0),
                border: Border.all(color: const Color(0xFFE5EBE6)),
              ),
              child: Column(
                children: [
                  const Icon(
                    Icons.search_off_rounded,
                    size: 40,
                    color: Color(0xFF8A998E),
                  ),
                  const SizedBox(height: 12.0),
                  Text(
                    'No communities found',
                    style: GoogleFonts.manrope(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFF152C22),
                    ),
                  ),
                  const SizedBox(height: 4.0),
                  Text(
                    'Try searching with a different term or select another topic.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: 12.0,
                      color: const Color(0xFF75877C),
                    ),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredList.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12.0),
              itemBuilder: (context, index) {
                final community = filteredList[index];
                return _buildCommunityCard(community);
              },
            ),

          const SizedBox(height: 32.0),
        ],
      ),
    );
  }

  Widget _buildCommunityCard(CommunityModel community) {
    return GestureDetector(
      onTap: () => widget.onCommunityTap?.call(community),
      child: Container(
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
          Row(
            children: [
              // Avatar Badge
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: community.avatarBgColor,
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: community.icon != null
                    ? Icon(
                        community.icon,
                        color: Colors.white,
                        size: 20,
                      )
                    : Text(
                        community.avatarText,
                        style: GoogleFonts.manrope(
                          fontSize: 15.0,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
              ),
              const SizedBox(width: 14.0),

              // Title and Visitors Stats
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      community.name,
                      style: GoogleFonts.manrope(
                        fontSize: 15.0,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF152C22),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2.0),
                    Text(
                      community.stats,
                      style: GoogleFonts.inter(
                        fontSize: 11.0,
                        color: const Color(0xFF75877C),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10.0),

              // Join / Joined Button
              OutlinedButton(
                onPressed: () => _toggleJoin(community),
                style: OutlinedButton.styleFrom(
                  backgroundColor: community.isJoined
                      ? const Color(0xFFEEF5EF)
                      : const Color(0xFF184938),
                  foregroundColor: community.isJoined
                      ? const Color(0xFF184938)
                      : Colors.white,
                  side: BorderSide(
                    color: community.isJoined
                        ? const Color(0xFF86CE90)
                        : const Color(0xFF184938),
                  ),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18.0,
                    vertical: 8.0,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                ),
                child: Text(
                  community.isJoined ? 'Joined ✓' : 'Join',
                  style: GoogleFonts.inter(
                    fontSize: 12.0,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10.0),

          // Short Description
          Text(
            community.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 12.0,
              color: const Color(0xFF5E7065),
              height: 1.35,
            ),
          ),
        ],
      ),
    ),
  );
}
}
