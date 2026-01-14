import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/constants/assets.dart';
import '../../../shared/widgets/leader_card.dart';
import '../../../shared/widgets/custom_glass_tab_bar.dart';
import '../../../shared/widgets/glass_text_field.dart';
import '../../../shared/widgets/glass_container.dart';
import '../../../core/theme/app_gradients.dart';
import '../../shared/screens/chat_screen.dart';
import '../../shared/screens/chat_list_screen.dart';

import 'providers/leader_provider.dart';



class LeadersScreen extends ConsumerStatefulWidget {
  const LeadersScreen({super.key});

  @override
  ConsumerState<LeadersScreen> createState() => _LeadersScreenState();
}

class _LeadersScreenState extends ConsumerState<LeadersScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final List<String> _faithFilters = ['All', 'Christianity', 'Islam', 'Judaism', 'Sikhism', 'Other'];
  String _selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _toggleFollow(LeaderData leader) async {
    final isFollowing = leader.isFollowing;
    final action = isFollowing ? 'Unfollow' : 'Follow';
    
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          child: GlassContainer(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.help_outline, color: Colors.white, size: 48),
                const SizedBox(height: 16),
                Text(
                  'Are you sure you want to $action ${leader.name}?',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, false), // Cancel
                        child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isFollowing ? Colors.redAccent : AppColors.accent,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () => Navigator.pop(context, true), // Confirm
                        child: Text(action, style: const TextStyle(color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );

    if (confirmed == true) {
      ref.read(leadersProvider.notifier).toggleFollow(leader.id);
    }
  }

  void _showLeaderProfile(LeaderData leader) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Leader Profile',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) {
        return Center(
          child: Material(
            color: Colors.transparent,
            child: ScaleTransition(
              scale: CurvedAnimation(parent: anim1, curve: Curves.easeOutBack),
              child: Container(
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.85,
                  maxHeight: MediaQuery.of(context).size.height * 0.7,
                ),
                margin: const EdgeInsets.symmetric(horizontal: 24),
                child: GlassContainer(
                  padding: const EdgeInsets.all(0),
                  child: SingleChildScrollView( // Allow scrolling for smaller screens
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Header Image / Banner
                        Container(
                          height: 120,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.3),
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                            image: const DecorationImage(
                              image: NetworkImage(Assets.loginBackground),
                              fit: BoxFit.cover,
                              opacity: 0.6,
                            ),
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Positioned(
                                top: 10,
                                right: 10,
                                child: IconButton(
                                  icon: const Icon(Icons.close, color: Colors.white),
                                  onPressed: () => Navigator.pop(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Avatar overlap
                        Transform.translate(
                          offset: const Offset(0, -40),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: CircleAvatar(
                              radius: 45,
                              backgroundImage: NetworkImage(leader.avatarUrl),
                            ),
                          ),
                        ),
                        // Info
                        Transform.translate(
                          offset: const Offset(0, -30),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                Text(
                                  leader.name,
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.accent.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: AppColors.accent),
                                  ),
                                  child: Text(
                                    leader.faith,
                                    style: const TextStyle(
                                      color: AppColors.accent,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  leader.bio,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white70, height: 1.4),
                                ),
                                const SizedBox(height: 24),
                                // Stats Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: [
                                    _buildStat('Followers', '1.2k'),
                                    _buildStat('Posts', '45'),
                                  ],
                                ),
                                const SizedBox(height: 24),
                                // Buttons
                                Row(
                                  children: [
                                    Expanded(
                                      child: ElevatedButton(
                                        onPressed: () {
                                          _toggleFollow(leader);
                                          Navigator.pop(context);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: leader.isFollowing ? Colors.white10 : AppColors.primary,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(12),
                                            side: leader.isFollowing ? const BorderSide(color: Colors.white24) : BorderSide.none,
                                          ),
                                        ),
                                        child: Text(
                                          leader.isFollowing ? 'Unfollow' : 'Follow',
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                      Expanded(
                                        child: ElevatedButton(
                                          onPressed: () {
                                            if (!leader.isFollowing) return;
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(builder: (context) => ChatScreen(
                                                otherUserId: leader.id,
                                                otherUserName: leader.name,
                                                otherUserAvatar: leader.avatarUrl,
                                              )),
                                            );
                                          },
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor: leader.isFollowing ? AppColors.success : Colors.white24,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                          child: Text('Message', style: TextStyle(color: leader.isFollowing ? Colors.white : Colors.white38)),
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 12)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final leadersAsync = ref.watch(leadersProvider);

    return Scaffold(
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppGradients.mainBackground,
            ),
          ),

          // Content
          Column(
            children: [
              const SizedBox(height: 160), // Space for Header + Search
              Expanded(
                child: leadersAsync.when(
                  data: (leaders) => TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMyLeadersTab(leaders),
                      _buildExploreTab(leaders),
                    ],
                  ),
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primary)),
                  error: (err, stack) => Center(child: Text('Error: $err', style: const TextStyle(color: AppColors.error))),
                ),
              ),
            ],
          ),

          // Custom Fixed Header & Search
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                      // Top Row: Title + Connect Tabs
                    Row(
                      children: [
                         const Text(
                          'Connect',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const Spacer(),
                        IconButton(
                          icon: const Icon(Icons.mail_outline, color: Colors.white),
                          onPressed: () {
                             Navigator.push(
                               context,
                               MaterialPageRoute(builder: (context) => const ChatListScreen()),
                             );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    // Tabs below title
                    Row(
                      children: [
                        Expanded(
                          child: CustomGlassTabBar(
                            tabController: _tabController,
                            tabs: const ['My Leaders', 'Explore'],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    // Search Bar
                    GlassTextField(
                      controller: _searchController,
                      hintText: 'Search leaders, churches, mosques...',
                      prefixIcon: const Icon(Icons.search, color: Colors.white60),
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

  Widget _buildMyLeadersTab(List<LeaderData> allLeaders) {
    final myLeaders = allLeaders.where((l) => l.isFollowing).toList();
    
    if (myLeaders.isEmpty) {
      return const Center(child: Text("You haven't followed any leaders yet.", style: TextStyle(color: Colors.white70)));
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      itemCount: myLeaders.length,
      itemBuilder: (context, index) {
        final leader = myLeaders[index];
        return GestureDetector(
          onTap: () => _showLeaderProfile(leader),
          child: LeaderCard(
            name: leader.name,
            faith: leader.faith,
            avatarUrl: leader.avatarUrl,
            bio: leader.bio,
            isFollowing: true,
            onFollowTap: () => _toggleFollow(leader),
          ),
        );
      },
    );
  }

  Widget _buildExploreTab(List<LeaderData> allLeaders) {
    // Filter logic
    final exploreLeaders = allLeaders.where((l) {
      if (l.isFollowing) return false; // Only show non-followed in Explore
      if (_selectedFilter != 'All' && l.faith != _selectedFilter) return false;
      
      // Basic Search Filter
      final searchText = _searchController.text.toLowerCase();
      if (searchText.isNotEmpty) {
        if (!l.name.toLowerCase().contains(searchText) && 
            !l.bio.toLowerCase().contains(searchText)) {
          return false;
        }
      }
      return true;
    }).toList();

    return Column(
      children: [
        // Horizontal Filter List
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: _faithFilters.map((filter) {
              final isSelected = _selectedFilter == filter;
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: ChoiceChip(
                  label: Text(filter),
                  selected: isSelected,
                  onSelected: (bool selected) {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  backgroundColor: Colors.white.withOpacity(0.1),
                  selectedColor: AppColors.accent,
                  labelStyle: TextStyle(
                    color: isSelected ? Colors.white : Colors.white70,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  ),
                  side: BorderSide.none,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
              );
            }).toList(),
          ),
        ),
        
        // List of Leaders
        Expanded(
          child: exploreLeaders.isEmpty 
          ? const Center(child: Text('No real leaders found in Supabase.', style: TextStyle(color: Colors.white60)))
          : ListView.builder(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
            itemCount: exploreLeaders.length,
            itemBuilder: (context, index) {
              final leader = exploreLeaders[index];
              return GestureDetector(
                onTap: () => _showLeaderProfile(leader),
                child: LeaderCard(
                  name: leader.name,
                  faith: leader.faith,
                  avatarUrl: leader.avatarUrl,
                  bio: leader.bio,
                  isFollowing: false,
                  onFollowTap: () => _toggleFollow(leader),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
