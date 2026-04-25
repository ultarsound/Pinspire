import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../providers/app_provider.dart';
import '../theme/app_theme.dart';
import '../widgets/pin_card.dart';

class BoardDetailScreen extends StatelessWidget {
  final Board board;

  const BoardDetailScreen({super.key, required this.board});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final currentBoard = provider.boards.cast<Board?>().firstWhere(
          (b) => b?.id == board.id,
          orElse: () => null,
        );
    if (currentBoard == null) {
      return Scaffold(
        backgroundColor: AppTheme.background,
        appBar: AppBar(),
        body: Center(
          child: Text(
            'This board no longer exists.',
            style: GoogleFonts.dmSans(color: AppTheme.textSecondary),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppTheme.background,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(currentBoard.name,
            style: GoogleFonts.dmSans(
                fontWeight: FontWeight.w700,
                fontSize: 18,
                color: AppTheme.textPrimary)),
        actions: [
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded),
            onPressed: () => _showBoardOptions(context, currentBoard),
          ),
        ],
      ),
      body: currentBoard.pins.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.push_pin_outlined,
                      color: AppTheme.textSecondary, size: 48),
                  const SizedBox(height: 12),
                  Text('No pins in this board yet',
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 16)),
                ],
              ),
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('${currentBoard.pins.length} Pins',
                      style: GoogleFonts.dmSans(
                          color: AppTheme.textSecondary, fontSize: 13)),
                ),
                Expanded(
                  child: MasonryGridView.count(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    padding: const EdgeInsets.all(8),
                    itemCount: currentBoard.pins.length,
                    itemBuilder: (_, i) {
                      final pin = currentBoard.pins[i];
                      return Stack(
                        children: [
                          PinCard(pin: pin),
                          Positioned(
                            top: 8,
                            left: 8,
                            child: GestureDetector(
                              onTap: () => context
                                  .read<AppProvider>()
                                  .removePinFromBoard(currentBoard.id, pin.id),
                              child: Container(
                                width: 30,
                                height: 30,
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.65),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close_rounded,
                                  size: 18,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  void _showBoardOptions(BuildContext context, Board board) {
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
                _renameBoard(context, board);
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
                Navigator.pop(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _renameBoard(BuildContext context, Board board) {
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
            child: const Text(
              'Cancel',
              style: TextStyle(color: AppTheme.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              context.read<AppProvider>().renameBoard(board.id, ctrl.text);
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(color: AppTheme.pinterestRed),
            ),
          ),
        ],
      ),
    );
  }
}
