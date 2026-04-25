import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/pin_card.dart';
import 'profile_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _scrollCtrl = ScrollController();
  String _activeTab = 'For you';
  final _tabs = ['For you', 'Today', 'Following'];

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }

  ImageProvider<Object>? _avatarProvider(String? avatarUrl) {
    final avatar = (avatarUrl ?? '').trim();
    if (avatar.isEmpty) return null;
    if (avatar.startsWith('http://') || avatar.startsWith('https://')) {
      return CachedNetworkImageProvider(avatar);
    }
    return FileImage(File(avatar));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final pins = provider.pinsForTab(_activeTab);
    final avatarImage = _avatarProvider(provider.currentUser?.avatarUrl);

    return Scaffold(
      backgroundColor: AppTheme.background,
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            backgroundColor: AppTheme.background,
            elevation: 0,
            centerTitle: false,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: const BoxDecoration(
                    color: AppTheme.pinterestRed,
                    shape: BoxShape.circle,
                  ),
                  child:
                      const Icon(Icons.push_pin, color: Colors.white, size: 16),
                ),
                const Spacer(),

                // 🔍 Search
                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SearchScreen()),
                  ),
                  child: Container(
                    width: 40,
                    height: 40,
                    decoration: const BoxDecoration(
                      color: AppTheme.surfaceLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.search_rounded,
                      color: AppTheme.textPrimary,
                      size: 20,
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ProfileScreen()),
                  ),
                  child: CircleAvatar(
                    radius: 18,
                    backgroundImage: avatarImage,
                    backgroundColor: AppTheme.surfaceLight,
                    child: avatarImage == null
                        ? const Icon(
                            Icons.person,
                            size: 18,
                            color: AppTheme.textSecondary,
                          )
                        : null,
                  ),
                ),
              ],
            ),
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(44),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: _tabs.map((tab) {
                    final active = tab == _activeTab;
                    return GestureDetector(
                      onTap: () => setState(() => _activeTab = tab),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        margin: const EdgeInsets.only(right: 8, bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: active
                              ? AppTheme.textPrimary
                              : AppTheme.surfaceLight,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          tab,
                          style: GoogleFonts.dmSans(
                            color: active
                                ? AppTheme.background
                                : AppTheme.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
        ],
        body: RefreshIndicator(
          color: AppTheme.pinterestRed,
          onRefresh: () => context.read<AppProvider>().fetchHomePinsFromApi(),
          child: pins.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 240),
                    Center(
                      child: Text(
                        'No pins yet. Follow creators or pull to refresh.',
                        style: TextStyle(color: AppTheme.textSecondary),
                      ),
                    ),
                  ],
                )
              : MasonryGridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  padding: const EdgeInsets.all(8),
                  itemCount: pins.length,
                  itemBuilder: (context, i) {
                    final pin = pins[i];
                    return PinCard(
                      pin: pin,
                      onSave: () =>
                          context.read<AppProvider>().toggleSavePin(pin),
                    );
                  },
                ),
        ),
      ),
    );
  }
}
