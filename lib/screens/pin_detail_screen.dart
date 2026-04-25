import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';

class PinDetailScreen extends StatefulWidget {
  final Pin pin;

  const PinDetailScreen({super.key, required this.pin});

  @override
  State<PinDetailScreen> createState() => _PinDetailScreenState();
}

class _PinDetailScreenState extends State<PinDetailScreen> {
  Future<void> _launchShareUrl(String url, Pin pin) async {
    final uri = Uri.parse(url);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched) {
      await _sharePin(pin);
    }
  }

  Future<void> _sharePin(Pin pin) async {
    await Share.share('${pin.title}\n${pin.imageUrl}', subject: pin.title);
  }

  void _showShareOptions(Pin pin) {
    final text = Uri.encodeComponent('${pin.title}\n${pin.imageUrl}');
    final linkOnly = Uri.encodeComponent(pin.imageUrl);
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
              leading: const Icon(Icons.mail_outline_rounded),
              title: Text('Share to Gmail',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _launchShareUrl(
                  'mailto:?subject=${Uri.encodeComponent(pin.title)}&body=$text',
                  pin,
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.facebook_rounded),
              title: Text('Share to Facebook',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _launchShareUrl('fb://facewebmodal/f?href=$linkOnly', pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.chat_rounded),
              title: Text('Share to WhatsApp',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _launchShareUrl('https://wa.me/?text=$text', pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.send_rounded),
              title: Text('Share to Telegram',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _launchShareUrl(
                    'https://t.me/share/url?url=$linkOnly&text=$text', pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text('More apps',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _sharePin(pin);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  Future<void> _copyLink(Pin pin) async {
    await Clipboard.setData(ClipboardData(text: pin.imageUrl));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pin link copied')),
    );
  }

  Future<void> _downloadImage(Pin pin) async {
    try {
      final response = await http.get(Uri.parse(pin.imageUrl));
      if (response.statusCode != 200) {
        throw Exception('Download failed');
      }
      final dir = await getApplicationDocumentsDirectory();
      final safeTitle =
          pin.title.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_');
      final file = File('${dir.path}/$safeTitle-${pin.id}.jpg');
      await file.writeAsBytes(response.bodyBytes);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Image downloaded: ${file.path}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not download image')),
      );
    }
  }

  void _toggleFollow(Pin pin) {
    final provider = context.read<AppProvider>();
    final wasFollowing = provider.isFollowingAuthor(pin.authorId);
    provider.toggleFollowAuthor(pin.authorId);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasFollowing
              ? 'Unfollowed ${pin.authorName}'
              : 'Following ${pin.authorName}',
        ),
      ),
    );
  }

  void _hidePin(Pin pin) {
    context.read<AppProvider>().hidePin(pin.id);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pin hidden from your home feed')),
    );
  }

  void _reportPin(Pin pin) {
    context.read<AppProvider>().reportPin(pin.id);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pin reported. Thanks for your feedback.')),
    );
  }

  void _showPinOptions(Pin pin) {
    final provider = context.read<AppProvider>();
    final isFollowing = provider.isFollowingAuthor(pin.authorId);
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
              leading: Icon(isFollowing
                  ? Icons.person_remove_outlined
                  : Icons.person_add_alt_1_outlined),
              title: Text(
                isFollowing
                    ? 'Unfollow ${pin.authorName}'
                    : 'Follow ${pin.authorName}',
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                _toggleFollow(pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.share_outlined),
              title: Text('Share this pin',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _sharePin(pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.link_rounded),
              title: Text('Copy link',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _copyLink(pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.download_rounded),
              title: Text('Download image',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _downloadImage(pin);
              },
            ),
            ListTile(
              leading: const Icon(Icons.visibility_off_outlined),
              title: Text('Hide pin',
                  style: GoogleFonts.dmSans(color: AppTheme.textPrimary)),
              onTap: () {
                Navigator.pop(context);
                _hidePin(pin);
              },
            ),
            ListTile(
              leading:
                  const Icon(Icons.flag_outlined, color: AppTheme.pinterestRed),
              title: Text('Report pin',
                  style: GoogleFonts.dmSans(color: AppTheme.pinterestRed)),
              onTap: () {
                Navigator.pop(context);
                _reportPin(pin);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _showSaveToBoard(BuildContext context) {
    final provider = context.read<AppProvider>();
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Save to board',
                style: GoogleFonts.dmSans(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textPrimary)),
            const SizedBox(height: 16),
            ...provider.boards.map((board) => ListTile(
                  leading: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: board.coverUrl != null
                        ? CachedNetworkImage(
                            imageUrl: board.coverUrl!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          )
                        : Container(
                            width: 48,
                            height: 48,
                            color: AppTheme.surfaceLight,
                            child: const Icon(Icons.dashboard,
                                color: AppTheme.textSecondary),
                          ),
                  ),
                  title: Text(board.name,
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textPrimary,
                          fontWeight: FontWeight.w600)),
                  subtitle: Text('${board.pins.length} Pins',
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 12)),
                  onTap: () {
                    provider.savePinToBoard(board.id, widget.pin);
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Saved to ${board.name}'),
                        backgroundColor: AppTheme.pinterestRed,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                )),
            ListTile(
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.add, color: AppTheme.pinterestRed),
              ),
              title: Text('Create new board',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.pinterestRed,
                      fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(context);
                _createBoard(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _createBoard(BuildContext context) {
    final ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text('New board',
            style: GoogleFonts.dmSans(
                color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
        content: TextField(
          controller: ctrl,
          autofocus: true,
          style: const TextStyle(color: AppTheme.textPrimary),
          decoration: const InputDecoration(hintText: 'Board name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel',
                style: TextStyle(color: AppTheme.textSecondary)),
          ),
          TextButton(
            onPressed: () {
              if (ctrl.text.isNotEmpty) {
                context.read<AppProvider>().createBoard(ctrl.text);
                Navigator.pop(context);
              }
            },
            child: const Text('Create',
                style: TextStyle(color: AppTheme.pinterestRed)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pin = widget.pin;
    final provider = context.watch<AppProvider>();
    final isFollowing = provider.isFollowingAuthor(pin.authorId);
    final creatorFollowers = provider.followersForAuthor(pin.authorId);
    return Scaffold(
      backgroundColor: AppTheme.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: MediaQuery.of(context).size.height * 0.55,
            floating: false,
            pinned: true,
            backgroundColor: AppTheme.background,
            leading: GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                margin: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  color: AppTheme.surface,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.arrow_back_ios_new_rounded,
                    size: 16, color: AppTheme.textPrimary),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.ios_share_rounded),
                onPressed: () => _showShareOptions(pin),
              ),
              IconButton(
                icon: const Icon(Icons.more_horiz_rounded),
                onPressed: () => _showPinOptions(pin),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: CachedNetworkImage(
                imageUrl: pin.imageUrl,
                fit: BoxFit.cover,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Save button
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => _showSaveToBoard(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.pinterestRed,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          child: Text(
                            pin.isSaved ? '✓ Saved' : 'Save',
                            style: GoogleFonts.dmSans(
                                fontSize: 16, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      GestureDetector(
                        onTap: () => _showPinOptions(pin),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            color: AppTheme.surfaceLight,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.more_horiz_rounded,
                              color: AppTheme.textPrimary),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Title
                  Text(
                    pin.title,
                    style: GoogleFonts.dmSans(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.textPrimary,
                    ),
                  ),
                  if (pin.description != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      pin.description!,
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 14),
                    ),
                  ],
                  const SizedBox(height: 16),
                  // Stats
                  Row(
                    children: [
                      const Icon(Icons.bookmark_border_rounded,
                          size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text('${pin.saves} saves',
                          style: GoogleFonts.dmSans(
                              color: AppTheme.textSecondary, fontSize: 12)),
                      const SizedBox(width: 16),
                      const Icon(Icons.chat_bubble_outline_rounded,
                          size: 16, color: AppTheme.textSecondary),
                      const SizedBox(width: 4),
                      Text('${pin.comments} comments',
                          style: GoogleFonts.dmSans(
                              color: AppTheme.textSecondary, fontSize: 12)),
                    ],
                  ),
                  const SizedBox(height: 20),
                  const Divider(color: AppTheme.divider),
                  const SizedBox(height: 16),
                  // Author
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundImage: pin.authorAvatar != null
                            ? CachedNetworkImageProvider(pin.authorAvatar!)
                            : null,
                        backgroundColor: AppTheme.surfaceLight,
                        child: pin.authorAvatar == null
                            ? const Icon(Icons.person,
                                color: AppTheme.textSecondary)
                            : null,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(pin.authorName,
                                style: GoogleFonts.dmSans(
                                    color: AppTheme.textPrimary,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15)),
                            Text('$creatorFollowers followers',
                                style: GoogleFonts.dmSans(
                                    color: AppTheme.textSecondary,
                                    fontSize: 12)),
                          ],
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => _toggleFollow(pin),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isFollowing
                              ? AppTheme.pinterestRed
                              : AppTheme.textPrimary,
                          side: BorderSide(
                            color: isFollowing
                                ? AppTheme.pinterestRed
                                : AppTheme.divider,
                          ),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20)),
                        ),
                        child: Text(isFollowing ? 'Following' : 'Follow'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  // Tags
                  if (pin.tags.isNotEmpty) ...[
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: pin.tags
                          .map((tag) => Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 14, vertical: 6),
                                decoration: BoxDecoration(
                                  color: AppTheme.surfaceLight,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text('#$tag',
                                    style: GoogleFonts.dmSans(
                                        color: AppTheme.textPrimary,
                                        fontSize: 12)),
                              ))
                          .toList(),
                    ),
                    const SizedBox(height: 40),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
