import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart' as fb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'dart:async';

import '../models/models.dart';
import '../models/sample_data.dart';

class AppProvider extends ChangeNotifier {
  AppProvider() {
    _authSub = fb.FirebaseAuth.instance.authStateChanges().listen((_) {
      syncUser();
    });
  }

  User? _currentUser;
  List<Pin> _homePins = [];
  List<Board> _boards = [];
  List<Conversation> _conversations = [];
  final Set<String> _savedPinIds = {};
  final Set<String> _followingAuthorIds = {};
  final Set<String> _hiddenPinIds = {};
  final Set<String> _reportedPinIds = {};
  final Map<String, int> _authorFollowersCount = {};
  final Map<String, List<Timer>> _pendingAutoReplies = {};
  bool _isLoading = false;
  StreamSubscription<fb.User?>? _authSub;

  User? get currentUser => _currentUser;
  List<Pin> get homePins => _homePins;
  List<Board> get boards => _boards;
  List<Conversation> get conversations => _conversations;
  bool get isLoading => _isLoading;
  Set<String> get followingAuthorIds => Set.unmodifiable(_followingAuthorIds);
  List<User> get followedCreators {
    final creatorsById = <String, User>{};
    for (final pin in _homePins) {
      if (_followingAuthorIds.contains(pin.authorId)) {
        creatorsById.putIfAbsent(
          pin.authorId,
          () => User(
            id: pin.authorId,
            name: pin.authorName,
            username: pin.authorName.toLowerCase().replaceAll(' ', '_'),
            email: '${pin.authorId}@creator.local',
            avatarUrl: pin.authorAvatar,
          ),
        );
      }
    }
    return creatorsById.values.toList();
  }

  bool get isLoggedIn => fb.FirebaseAuth.instance.currentUser != null;

  void syncUser() {
    final fbUser = fb.FirebaseAuth.instance.currentUser;

    if (fbUser != null) {
      _currentUser = User(
        id: fbUser.uid,
        name: fbUser.displayName ?? '',
        username: fbUser.email?.split('@').first ?? '',
        email: fbUser.email ?? '',
        avatarUrl: fbUser.photoURL,
        bio: '',
        interests: [],
        followersCount: 0,
        followingCount: 0,
      );

      _loadInitialData();
      _restorePersistedState();
      fetchHomePinsFromApi();
      notifyListeners();
    } else {
      _currentUser = null;
      _savedPinIds.clear();
      _followingAuthorIds.clear();
      _homePins = [];
      _boards = [];
      _conversations = [];
      notifyListeners();
    }
  }

  // ── Logout ─────────────────────────────────────────────
  Future<void> logout() async {
    _cancelAllPendingAutoReplies();
    await fb.FirebaseAuth.instance.signOut();
    _currentUser = null;
    _homePins = [];
    _boards = [];
    _conversations = [];
    notifyListeners();
  }

  // ── Interests ──────────────────────────────────────────
  void saveInterests(List<String> interests) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(interests: interests);

      _homePins = getPinsForInterests(interests);
      _applySavedFlagsToPins(_homePins);
      _seedAuthorStatsFromPins(_homePins);
      fetchHomePinsFromApi();
      notifyListeners();
    }
  }

  // ── Data ───────────────────────────────────────────────
  void _loadInitialData() {
    final interests = _currentUser?.interests ?? [];

    _homePins = List.from(getPinsForInterests(interests));
    _applySavedFlagsToPins(_homePins);
    _seedAuthorStatsFromPins(_homePins);
    _boards = [];

    _conversations = [];
  }

  // ── Pins ───────────────────────────────────────────────
  void toggleSavePin(Pin pin) {
    final idx = _homePins.indexWhere((p) => p.id == pin.id);
    if (idx != -1) {
      _homePins[idx].isSaved = !_homePins[idx].isSaved;
      if (_homePins[idx].isSaved) {
        _savedPinIds.add(_homePins[idx].id);
      } else {
        _savedPinIds.remove(_homePins[idx].id);
      }
      _persistSavedPins();
      notifyListeners();
    }
  }

  List<Pin> searchPins(String query) {
    if (query.isEmpty) return samplePins;

    final q = query.toLowerCase();

    return samplePins.where((p) {
      return p.title.toLowerCase().contains(q) ||
          (p.description?.toLowerCase().contains(q) ?? false) ||
          p.tags.any((t) => t.contains(q));
    }).toList();
  }

  Future<void> fetchHomePinsFromApi() async {
    if (_isLoading) return;
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('https://picsum.photos/v2/list?page=2&limit=40'),
      );

      if (response.statusCode == 200) {
        final raw = jsonDecode(response.body) as List<dynamic>;
        final fetchedPins = raw.whereType<Map<String, dynamic>>().map((item) {
          final id = (item['id'] ?? '').toString();
          final author = (item['author'] ?? 'Creator').toString();
          final imageUrl = 'https://picsum.photos/seed/$id/700/1000';
          final avatarIndex =
              (author.codeUnits.fold<int>(0, (a, b) => a + b) % 60) + 1;
          final title = 'Inspiration by $author';
          final tags = _buildTagsFromAuthor(author);
          return Pin(
            id: 'api_$id',
            imageUrl: imageUrl,
            title: title,
            description: 'Fresh ideas from $author',
            authorId: 'api_author_$author',
            authorName: author,
            authorAvatar: 'https://i.pravatar.cc/150?img=$avatarIndex',
            tags: tags,
            saves: 100 + id.length * 13,
            isSaved: _savedPinIds.contains('api_$id'),
          );
        }).toList();

        final merged = <Pin>[
          ...fetchedPins,
          ..._homePins.where((p) => !p.id.startsWith('api_')),
        ];

        _homePins = _removeDuplicatePins(merged)
            .where((p) => !_hiddenPinIds.contains(p.id))
            .toList();
        _applySavedFlagsToPins(_homePins);
        _seedAuthorStatsFromPins(_homePins);
      }
    } catch (_) {
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ── Boards ──────────────────────────────────────────────
  void createBoard(String name, {bool isSecret = false}) {
    _boards.insert(
      0,
      Board(name: name, ownerId: 'me', isSecret: isSecret),
    );
    _persistBoards();
    notifyListeners();
  }

  void renameBoard(String boardId, String newName) {
    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx == -1) return;
    final name = newName.trim();
    if (name.isEmpty) return;
    _boards[idx] = _boards[idx].copyWith(name: name);
    _persistBoards();
    notifyListeners();
  }

  void deleteBoard(String boardId) {
    _boards.removeWhere((b) => b.id == boardId);
    _persistBoards();
    notifyListeners();
  }

  void savePinToBoard(String boardId, Pin pin) {
    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx != -1) {
      final updated = List<Pin>.from(_boards[idx].pins);

      if (!updated.any((p) => p.id == pin.id)) {
        updated.insert(0, pin);
        _boards[idx] = _boards[idx].copyWith(pins: updated);
        final homeIdx = _homePins.indexWhere((p) => p.id == pin.id);
        if (homeIdx != -1) {
          _homePins[homeIdx].isSaved = true;
        }
        _savedPinIds.add(pin.id);
        _persistSavedPins();
        _persistBoards();
        notifyListeners();
      }
    }
  }

  void removePinFromBoard(String boardId, String pinId) {
    final idx = _boards.indexWhere((b) => b.id == boardId);
    if (idx == -1) return;
    final updatedPins = _boards[idx].pins.where((p) => p.id != pinId).toList();
    _boards[idx] = _boards[idx].copyWith(pins: updatedPins);
    _persistBoards();
    notifyListeners();
  }

  // ── Messages ───────────────────────────────────────────
  void sendMessage(String conversationId, String text) {
    final idx = _conversations.indexWhere((c) => c.id == conversationId);

    if (idx != -1) {
      final msgs = List<Message>.from(_conversations[idx].messages);

      msgs.add(Message(senderId: 'me', text: text));

      _conversations[idx] = Conversation(
        id: _conversations[idx].id,
        otherUser: _conversations[idx].otherUser,
        messages: msgs,
      );

      // Move active conversation to top like real inbox behavior.
      final updatedConversation = _conversations.removeAt(idx);
      _conversations.insert(0, updatedConversation);
      _scheduleAutoReply(updatedConversation.id);

      notifyListeners();
    }
  }

  Conversation getOrCreateConversationForAuthor(String authorId) {
    final existing = _conversations.where((c) => c.otherUser.id == authorId);
    if (existing.isNotEmpty) {
      final convo = existing.first;
      _conversations.removeWhere((c) => c.id == convo.id);
      _conversations.insert(0, convo);
      notifyListeners();
      return convo;
    }

    final user = followedCreators.cast<User?>().firstWhere(
              (u) => u?.id == authorId,
              orElse: () => null,
            ) ??
        User(
          id: authorId,
          name: 'Creator',
          username: 'creator',
          email: '$authorId@creator.local',
        );

    final conversation = Conversation(
      otherUser: user,
      messages: [
        Message(
          senderId: user.id,
          text: 'Hey! Thanks for following my content 👋',
        ),
      ],
    );
    _conversations.insert(0, conversation);
    notifyListeners();
    return conversation;
  }

  void _scheduleAutoReply(String conversationId) {
    final timer = Timer(const Duration(minutes: 4), () {
      final idx = _conversations.indexWhere((c) => c.id == conversationId);
      if (idx == -1) return;

      final convo = _conversations[idx];
      final msgs = List<Message>.from(convo.messages);
      msgs.add(
        Message(
          senderId: convo.otherUser.id,
          text: _autoReplyText(convo.otherUser.name),
        ),
      );

      _conversations[idx] = Conversation(
        id: convo.id,
        otherUser: convo.otherUser,
        messages: msgs,
      );

      final moved = _conversations.removeAt(idx);
      _conversations.insert(0, moved);
      notifyListeners();
    });

    _pendingAutoReplies.putIfAbsent(conversationId, () => <Timer>[]).add(timer);
  }

  String _autoReplyText(String name) {
    final replies = <String>[
      'Thanks for your message!',
      'Great taste 🙂',
      'I will share more ideas soon.',
      'Appreciate your support!',
      'Nice! Let me know what style you like.',
    ];
    final index = DateTime.now().millisecond % replies.length;
    return replies[index];
  }

  void _cancelAllPendingAutoReplies() {
    for (final timers in _pendingAutoReplies.values) {
      for (final timer in timers) {
        timer.cancel();
      }
    }
    _pendingAutoReplies.clear();
  }

  // ── Profile ────────────────────────────────────────────
  void updateProfile({String? name, String? bio}) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(name: name, bio: bio);
      notifyListeners();
    }
  }

  void updateAvatar(String? avatarPath) {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(avatarUrl: avatarPath);
      _persistAvatar();
      notifyListeners();
    }
  }

  bool isFollowingAuthor(String authorId) =>
      _followingAuthorIds.contains(authorId);

  int followersForAuthor(String authorId) {
    return _authorFollowersCount[authorId] ?? 0;
  }

  void toggleFollowAuthor(String authorId) {
    final currentlyFollowing = _followingAuthorIds.contains(authorId);
    if (currentlyFollowing) {
      _followingAuthorIds.remove(authorId);
      _authorFollowersCount[authorId] =
          (_authorFollowersCount[authorId] ?? 1) > 0
              ? (_authorFollowersCount[authorId]! - 1)
              : 0;
      if (_currentUser != null && _currentUser!.followingCount > 0) {
        _currentUser = _currentUser!.copyWith(
          followingCount: _currentUser!.followingCount - 1,
        );
      }
    } else {
      _followingAuthorIds.add(authorId);
      _authorFollowersCount[authorId] =
          (_authorFollowersCount[authorId] ?? 0) + 1;
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(
          followingCount: _currentUser!.followingCount + 1,
        );
      }
    }
    _persistFollowingAuthors();
    notifyListeners();
  }

  void hidePin(String pinId) {
    _hiddenPinIds.add(pinId);
    _homePins = _homePins.where((p) => p.id != pinId).toList();
    notifyListeners();
  }

  void reportPin(String pinId) {
    _reportedPinIds.add(pinId);
    notifyListeners();
  }

  bool isPinReported(String pinId) => _reportedPinIds.contains(pinId);

  List<Pin> pinsForTab(String tab) {
    if (tab == 'Following') {
      return _homePins
          .where((pin) => _followingAuthorIds.contains(pin.authorId))
          .toList();
    }
    return List<Pin>.from(_homePins);
  }

  void _seedAuthorStatsFromPins(List<Pin> pins) {
    for (final pin in pins) {
      _authorFollowersCount.putIfAbsent(
          pin.authorId, () => 100 + pin.saves ~/ 5);
    }
  }

  List<String> _buildTagsFromAuthor(String author) {
    final lower = author.toLowerCase();
    if (lower.contains('photo') || lower.contains('lens')) {
      return ['photography', 'travel', 'inspo'];
    }
    if (lower.contains('art')) {
      return ['art', 'drawing', 'creative'];
    }
    if (lower.contains('fashion') || lower.contains('style')) {
      return ['fashion', 'style', 'outfit'];
    }
    return ['inspo', 'ideas', 'trending'];
  }

  List<Pin> _removeDuplicatePins(List<Pin> pins) {
    final seen = <String>{};
    final result = <Pin>[];
    for (final pin in pins) {
      if (seen.add(pin.id)) result.add(pin);
    }
    return result;
  }

  String _savedPinsKey() => 'saved_pins_${_currentUser?.id ?? 'guest'}';
  String _followingAuthorsKey() =>
      'following_authors_${_currentUser?.id ?? 'guest'}';
  String _avatarKey() => 'avatar_${_currentUser?.id ?? 'guest'}';
  String _boardsKey() => 'boards_${_currentUser?.id ?? 'guest'}';

  String? _effectiveUserId() =>
      _currentUser?.id ?? fb.FirebaseAuth.instance.currentUser?.uid;

  Future<void> _restorePersistedState() async {
    final userId = _effectiveUserId();
    if (userId == null) return;

    final prefs = await SharedPreferences.getInstance();
    _savedPinIds
      ..clear()
      ..addAll(prefs.getStringList(_savedPinsKey()) ?? const []);
    _followingAuthorIds
      ..clear()
      ..addAll(prefs.getStringList(_followingAuthorsKey()) ?? const []);

    final avatar = prefs.getString(_avatarKey());
    if (avatar != null && avatar.trim().isNotEmpty) {
      _currentUser = _currentUser!.copyWith(avatarUrl: avatar.trim());
    }

    final rawBoards = prefs.getString(_boardsKey());
    if (rawBoards != null && rawBoards.trim().isNotEmpty) {
      final parsed = jsonDecode(rawBoards) as List<dynamic>;
      _boards =
          parsed.whereType<Map<String, dynamic>>().map(_boardFromMap).toList();
    }

    _applySavedFlagsToPins(_homePins);
    notifyListeners();
  }

  void _applySavedFlagsToPins(List<Pin> pins) {
    for (final pin in pins) {
      pin.isSaved = _savedPinIds.contains(pin.id);
    }
  }

  Future<void> _persistSavedPins() async {
    if (_effectiveUserId() == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_savedPinsKey(), _savedPinIds.toList());
  }

  Future<void> _persistFollowingAuthors() async {
    if (_effectiveUserId() == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _followingAuthorsKey(),
      _followingAuthorIds.toList(),
    );
  }

  Future<void> _persistAvatar() async {
    if (_effectiveUserId() == null || _currentUser == null) return;
    final prefs = await SharedPreferences.getInstance();
    final avatar = _currentUser!.avatarUrl ?? '';
    await prefs.setString(_avatarKey(), avatar);
  }

  Future<void> _persistBoards() async {
    if (_effectiveUserId() == null) return;
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_boards.map(_boardToMap).toList());
    await prefs.setString(_boardsKey(), encoded);
  }

  Map<String, dynamic> _boardToMap(Board board) {
    return {
      'id': board.id,
      'name': board.name,
      'ownerId': board.ownerId,
      'isSecret': board.isSecret,
      'createdAt': board.createdAt.toIso8601String(),
      'pins': board.pins.map(_pinToMap).toList(),
    };
  }

  Board _boardFromMap(Map<String, dynamic> map) {
    final rawPins = (map['pins'] as List<dynamic>? ?? const <dynamic>[]);
    return Board(
      id: (map['id'] ?? '').toString(),
      name: (map['name'] ?? '').toString(),
      ownerId: (map['ownerId'] ?? 'me').toString(),
      isSecret: map['isSecret'] == true,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()),
      pins: rawPins.whereType<Map<String, dynamic>>().map(_pinFromMap).toList(),
    );
  }

  Map<String, dynamic> _pinToMap(Pin pin) {
    return {
      'id': pin.id,
      'imageUrl': pin.imageUrl,
      'title': pin.title,
      'description': pin.description,
      'authorId': pin.authorId,
      'authorName': pin.authorName,
      'authorAvatar': pin.authorAvatar,
      'tags': pin.tags,
      'saves': pin.saves,
      'comments': pin.comments,
      'createdAt': pin.createdAt.toIso8601String(),
      'isSaved': pin.isSaved,
    };
  }

  Pin _pinFromMap(Map<String, dynamic> map) {
    final rawTags = (map['tags'] as List<dynamic>? ?? const <dynamic>[]);
    return Pin(
      id: (map['id'] ?? '').toString(),
      imageUrl: (map['imageUrl'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      description: map['description']?.toString(),
      authorId: (map['authorId'] ?? '').toString(),
      authorName: (map['authorName'] ?? 'Creator').toString(),
      authorAvatar: map['authorAvatar']?.toString(),
      tags: rawTags.map((e) => e.toString()).toList(),
      saves: int.tryParse((map['saves'] ?? '0').toString()) ?? 0,
      comments: int.tryParse((map['comments'] ?? '0').toString()) ?? 0,
      createdAt: DateTime.tryParse((map['createdAt'] ?? '').toString()),
      isSaved: map['isSaved'] == true,
    );
  }

  List<Pin> get savedPins => _homePins.where((p) => p.isSaved).toList();

  @override
  void dispose() {
    _cancelAllPendingAutoReplies();
    _authSub?.cancel();
    super.dispose();
  }
}
