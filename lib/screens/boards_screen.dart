import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../models/models.dart';
import 'board_detail_screen.dart';

class BoardsScreen extends StatelessWidget {
  const BoardsScreen({super.key});

  void _createBoard(BuildContext context) {
    final ctrl = TextEditingController();
    bool secret = false;
    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppTheme.surface,
          title: Text('Create board',
              style: GoogleFonts.dmSans(
                  color: AppTheme.textPrimary, fontWeight: FontWeight.w700)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                autofocus: true,
                style: const TextStyle(color: AppTheme.textPrimary),
                decoration: const InputDecoration(hintText: 'Board name'),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Text('Secret board',
                      style: GoogleFonts.dmSans(color: AppTheme.textSecondary)),
                  const Spacer(),
                  Switch(
                    value: secret,
                    onChanged: (v) => setState(() => secret = v),
                    activeColor: AppTheme.pinterestRed,
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel',
                  style: TextStyle(color: AppTheme.textSecondary)),
            ),
            TextButton(
              onPressed: () {
                if (ctrl.text.isNotEmpty) {
                  context
                      .read<AppProvider>()
                      .createBoard(ctrl.text, isSecret: secret);
                  Navigator.pop(ctx);
                }
              },
              child: const Text('Create',
                  style: TextStyle(color: AppTheme.pinterestRed)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final boards = context.watch<AppProvider>().boards;
    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        title: Text('Boards',
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w700,
                fontSize: 20,
                color: AppTheme.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => _createBoard(context),
          ),
        ],
      ),
      body: boards.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.dashboard_outlined,
                      color: AppTheme.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text('No boards yet',
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 16)),
                  const SizedBox(height: 8),
                  ElevatedButton(
                    onPressed: () => _createBoard(context),
                    child: const Text('Create board'),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 0.88,
              ),
              itemCount: boards.length,
              itemBuilder: (_, i) => _BoardCard(board: boards[i]),
            ),
    );
  }
}

class _BoardCard extends StatelessWidget {
  final Board board;

  const _BoardCard({required this.board});

  void _showBoardOptions(BuildContext context) {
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
              leading: const Icon(Icons.edit_outlined),
              title: Text(
                'Rename board',
                style: GoogleFonts.dmSans(color: AppTheme.textPrimary),
              ),
              onTap: () {
                Navigator.pop(context);
                _renameBoard(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppTheme.pinterestRed),
              title: Text(
                'Delete board',
                style: GoogleFonts.dmSans(color: AppTheme.pinterestRed),
              ),
              onTap: () {
                Navigator.pop(context);
                context.read<AppProvider>().deleteBoard(board.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _renameBoard(BuildContext context) {
    final ctrl = TextEditingController(text: board.name);
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppTheme.surface,
        title: Text(
          'Rename board',
          style: GoogleFonts.dmSans(
            color: AppTheme.textPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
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
              context.read<AppProvider>().renameBoard(board.id, ctrl.text);
              Navigator.pop(context);
            },
            child: const Text('Save',
                style: TextStyle(color: AppTheme.pinterestRed)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => _showBoardOptions(context),
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => BoardDetailScreen(board: board))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: board.coverUrl != null
                  ? Stack(
                      fit: StackFit.expand,
                      children: [
                        CachedNetworkImage(
                          imageUrl: board.coverUrl!,
                          fit: BoxFit.cover,
                        ),
                        // Grid of other images
                        if (board.cover2 != null)
                          Positioned(
                            right: 0,
                            bottom: 0,
                            width: 60,
                            height: 80,
                            child: CachedNetworkImage(
                              imageUrl: board.cover2!,
                              fit: BoxFit.cover,
                            ),
                          ),
                      ],
                    )
                  : Container(
                      color: AppTheme.surfaceLight,
                      child: const Icon(Icons.dashboard,
                          color: AppTheme.textSecondary, size: 40),
                    ),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            board.name,
            style: GoogleFonts.dmSans(
              color: AppTheme.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            children: [
              Text('${board.pins.length} Pins',
                  style: GoogleFonts.dmSans(
                      color: AppTheme.textSecondary, fontSize: 12)),
              if (board.isSecret) ...[
                const SizedBox(width: 6),
                const Icon(Icons.lock_outline_rounded,
                    size: 12, color: AppTheme.textSecondary),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
