import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import 'board_detail_screen.dart';
import 'auth/login_screen.dart';
import '../widgets/pin_card.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabCtrl;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _tabCtrl = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final picked = await _picker.pickImage(
        source: source,
        imageQuality: 85,
        maxWidth: 1440,
      );

      if (!mounted || picked == null) return;

      context.read<AppProvider>().updateAvatar(picked.path);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open camera/gallery')),
      );
    }
  }

  void _showAvatarOptions() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(
                'Choose from gallery',
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: Text(
                'Take a photo',
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  ImageProvider<Object>? _avatarProvider(String? avatarUrl) {
    final avatar = (avatarUrl ?? '').trim();
    if (avatar.isEmpty) return null;
    if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
      return CachedNetworkImageProvider(avatar);
    }
    return FileImage(File(avatar));
  }

  void _showSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your account',
                style: GoogleFonts.dmSans(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            ...[
              'Account management',
              'Profile visibility',
              'Refine your recommendations',
              'Claimed external accounts',
              'Social permissions',
              'Notifications',
              'Privacy and data',
              'Reports and violations center',
              'Labs',
            ].map((item) => ListTile(
                  title: Text(item,
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textPrimary, fontSize: 15)),
                  trailing: const Icon(Icons.chevron_right_rounded,
                      color: AppTheme.textSecondary),
                  onTap: () {},
                )),
            const Divider(color: AppTheme.divider),
            ListTile(
              title: Text('Log out',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.pinterestRed,
                      fontSize: 15,
                      fontWeight: FontWeight.w600)),
              onTap: () {
                context.read<AppProvider>().logout();
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (_) => false,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final user = provider.currentUser;
    if (user == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(
            color: AppTheme.pinterestRed,
          ),
        ),
      );
    }

    final avatarImage = _avatarProvider(user.avatarUrl);
    final hasAvatar = avatarImage != null;
    final displayName =
        user.name.trim().isNotEmpty ? user.name.trim() : 'Christine'; //<==
    final displayUsername =
        user.username.trim().isNotEmpty ? user.username.trim() : 'user';
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, _) => [
          SliverAppBar(
            pinned: true,
            backgroundColor: AppTheme.background,
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => _showSettings(context),
              ),
            ],
            expandedHeight: 330,
            flexibleSpace: FlexibleSpaceBar(
              background: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 28, 16, 24),
                  child: Column(
                    children: [
                      // Avatar
                      GestureDetector(
                        onTap: _showAvatarOptions,
                        child: Stack(
                          children: [
                            CircleAvatar(
                              radius: 48,
                              backgroundImage: avatarImage,
                              backgroundColor: AppTheme.surfaceLight,
                              child: !hasAvatar
                                  ? const Icon(
                                      Icons.person_rounded,
                                      size: 48,
                                      color: AppTheme.textSecondary,
                                    )
                                  : null,
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                width: 28,
                                height: 28,
                                decoration: const BoxDecoration(
                                  color: AppTheme.surfaceLight,
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.camera_alt_outlined,
                                    size: 14, color: AppTheme.textPrimary),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(displayName,
                          style: GoogleFonts.dmSans(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700,
                              fontSize: 20)),
                      Text('@$displayUsername',
                          style: GoogleFonts.dmSans(
                              color: AppTheme.textSecondary, fontSize: 13)),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _stat('${user.followersCount}', 'followers'),
                          const SizedBox(width: 24),
                          _stat('${user.followingCount}', 'following'),
                        ],
                      ),
                      const Spacer(),
                    ],
                  ),
                ),
              ),
            ),
            bottom: TabBar(
              controller: _tabCtrl,
              labelColor: AppTheme.textPrimary,
              unselectedLabelColor: AppTheme.textSecondary,
              indicatorColor: AppTheme.textPrimary,
              indicatorWeight: 2,
              labelStyle:
                  GoogleFonts.dmSans(fontWeight: FontWeight.w600, fontSize: 14),
              tabs: const [
                Tab(text: 'Pins'),
                Tab(text: 'Boards'),
                Tab(text: 'Collages'),
              ],
            ),
          ),
        ],
        body: TabBarView(
          controller: _tabCtrl,
          children: [
            // Pins tab
            provider.savedPins.isEmpty
                ? Center(
                    child: Text('No saved pins yet',
                        style:
                            GoogleFonts.dmSans(color: AppTheme.textSecondary)))
                : MasonryGridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    padding: const EdgeInsets.all(8),
                    itemCount: provider.savedPins.length,
                    itemBuilder: (_, i) => PinCard(pin: provider.savedPins[i]),
                  ),
            // Boards tab (reuse BoardsScreen body)
            const _BoardsTab(),
            // Collages tab
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.collections_outlined,
                      color: AppTheme.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text('No collages yet',
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 16)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stat(String value, String label) {
    return Column(
      children: [
        Text(value,
            style: GoogleFonts.dmSans(
                color: AppTheme.textPrimary,
                fontWeight: FontWeight.w700,
                fontSize: 16)),
        Text(label,
            style: GoogleFonts.dmSans(
                color: AppTheme.textSecondary, fontSize: 12)),
      ],
    );
  }
}

class _BoardsTab extends StatelessWidget {
  const _BoardsTab();

  @override
  Widget build(BuildContext context) {
    final boards = context.watch<AppProvider>().boards;
    if (boards.isEmpty) {
      return Center(
        child: Text('No boards yet',
            style: GoogleFonts.dmSans(
                color: AppTheme.textSecondary, fontSize: 16)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 0.88,
      ),
      itemCount: boards.length,
      itemBuilder: (_, i) {
        final board = boards[i];
        return GestureDetector(
          onTap: () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => BoardDetailScreen(board: board)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: board.coverUrl != null
                      ? CachedNetworkImage(
                          imageUrl: board.coverUrl!,
                          fit: BoxFit.cover,
                          width: double.infinity,
                        )
                      : Container(
                          color: AppTheme.surfaceLight,
                          child: const Icon(Icons.dashboard,
                              color: AppTheme.textSecondary)),
                ),
              ),
              const SizedBox(height: 6),
              Text(board.name,
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600,
                      fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
              Text('${board.pins.length} Pins',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textSecondary, fontSize: 11)),
            ],
          ),
        );
      },
    );
  }
}
