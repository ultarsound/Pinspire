import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:timeago/timeago.dart' as timeago;
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'chat_screen.dart';

class InboxScreen extends StatelessWidget {
  const InboxScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final convos = provider.conversations;
    final followedCreators = provider.followedCreators;

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Inbox',
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w800,
                fontSize: 22,
                color: AppTheme.textPrimary)),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('Messages',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppTheme.textPrimary)),
          ),
          ...convos.map((c) => _ConvoTile(conversation: c)),
          if (followedCreators.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Text('People you follow',
                  style: GoogleFonts.dmSans(
                      fontWeight: FontWeight.w700,
                      fontSize: 16,
                      color: AppTheme.textPrimary)),
            ),
            ...followedCreators.map(
              (creator) => ListTile(
                onTap: () {
                  final conversation = context
                      .read<AppProvider>()
                      .getOrCreateConversationForAuthor(creator.id);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ChatScreen(conversation: conversation),
                    ),
                  );
                },
                leading: CircleAvatar(
                  radius: 24,
                  backgroundImage: creator.avatarUrl != null
                      ? CachedNetworkImageProvider(creator.avatarUrl!)
                      : null,
                  backgroundColor: AppTheme.surfaceLight,
                  child: (creator.avatarUrl ?? '').isEmpty
                      ? Text(
                          (creator.name.isNotEmpty ? creator.name[0] : 'C')
                              .toUpperCase(),
                          style: GoogleFonts.dmSans(
                              color: AppTheme.textPrimary,
                              fontWeight: FontWeight.w700),
                        )
                      : null,
                ),
                title: Text(creator.name,
                    style: GoogleFonts.dmSans(
                        color: AppTheme.textPrimary,
                        fontWeight: FontWeight.w600)),
                subtitle: Text('@${creator.username}',
                    style: GoogleFonts.dmSans(
                        color: AppTheme.textSecondary, fontSize: 12)),
                trailing: const Icon(Icons.chevron_right_rounded,
                    color: AppTheme.textSecondary),
              ),
            ),
          ] else
            ListTile(
              leading: Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceLight,
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.person_add_outlined,
                    color: AppTheme.textSecondary),
              ),
              title: Text('Follow creators to start chatting',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textPrimary,
                      fontWeight: FontWeight.w600)),
              subtitle: Text('Open any pin and press Follow',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textSecondary, fontSize: 12)),
            ),
          const Divider(color: AppTheme.divider, height: 32),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text('Updates',
                style: GoogleFonts.dmSans(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: AppTheme.textPrimary)),
          ),
          _UpdateTile(
              label: 'Ideas you\'ll love',
              time: '1h',
              imageUrl:
                  'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?w=100'),
          _UpdateTile(
              label: 'Relax and get inspired',
              time: '6h',
              imageUrl:
                  'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=100'),
          _UpdateTile(
              label: 'Ideas you\'ll love',
              time: '1d',
              imageUrl:
                  'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=100'),
          _UpdateTile(
              label: 'Fresh ideas for you',
              time: '1d',
              imageUrl:
                  'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=100'),
          _UpdateTile(
              label: 'Looks just like you',
              time: '1d',
              imageUrl:
                  'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=100'),
        ],
      ),
    );
  }
}

class _ConvoTile extends StatelessWidget {
  final Conversation conversation;

  const _ConvoTile({required this.conversation});

  @override
  Widget build(BuildContext context) {
    final last = conversation.lastMessage;
    return ListTile(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => ChatScreen(conversation: conversation)),
      ),
      leading: CircleAvatar(
        radius: 26,
        backgroundImage: conversation.otherUser.avatarUrl != null
            ? CachedNetworkImageProvider(conversation.otherUser.avatarUrl!)
            : null,
        backgroundColor: AppTheme.surfaceLight,
        child: conversation.otherUser.avatarUrl == null
            ? Text(
                (conversation.otherUser.name.isNotEmpty
                        ? conversation.otherUser.name[0]
                        : 'C')
                    .toUpperCase(),
                style: GoogleFonts.dmSans(
                    color: AppTheme.textPrimary,
                    fontWeight: FontWeight.w700,
                    fontSize: 18),
              )
            : null,
      ),
      title: Text(conversation.otherUser.name,
          style: GoogleFonts.dmSans(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 15)),
      subtitle: last != null
          ? Text(
              last.senderId == 'me' ? 'You: ${last.text}' : last.text,
              style: GoogleFonts.dmSans(
                  color: AppTheme.textSecondary, fontSize: 12),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            )
          : null,
      trailing: last != null
          ? Text(
              timeago.format(last.sentAt, allowFromNow: true),
              style: GoogleFonts.dmSans(
                  color: AppTheme.textSecondary, fontSize: 11),
            )
          : null,
    );
  }
}

class _UpdateTile extends StatelessWidget {
  final String label;
  final String time;
  final String imageUrl;

  const _UpdateTile(
      {required this.label, required this.time, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label,
          style: GoogleFonts.dmSans(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w500,
              fontSize: 14)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(time,
              style: GoogleFonts.dmSans(
                  color: AppTheme.textSecondary, fontSize: 11)),
          const SizedBox(width: 8),
          const Icon(Icons.more_horiz_rounded,
              color: AppTheme.textSecondary, size: 18),
        ],
      ),
      leading: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
            ),
          ),
          Positioned(
            top: 0,
            left: 0,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                color: AppTheme.pinterestRed,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
