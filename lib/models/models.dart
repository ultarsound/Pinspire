import 'package:uuid/uuid.dart';

const _uuid = Uuid();

// ─── User ───────────────────────────────────────────────────────────────────
class User {
  final String id;
  final String name;
  final String username;
  final String email;
  final String? avatarUrl;
  final String? bio;
  final List<String> interests;
  final int followersCount;
  final int followingCount;

  User({
    String? id,
    required this.name,
    required this.username,
    required this.email,
    this.avatarUrl,
    this.bio,
    this.interests = const [],
    this.followersCount = 0,
    this.followingCount = 0,
  }) : id = id ?? _uuid.v4();

  User copyWith({
    String? name,
    String? username,
    String? avatarUrl,
    String? bio,
    List<String>? interests,
    int? followersCount,
    int? followingCount,
  }) {
    return User(
      id: id,
      name: name ?? this.name,
      username: username ?? this.username,
      email: email,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      bio: bio ?? this.bio,
      interests: interests ?? this.interests,
      followersCount: followersCount ?? this.followersCount,
      followingCount: followingCount ?? this.followingCount,
    );
  }
}

// ─── Pin ────────────────────────────────────────────────────────────────────
class Pin {
  final String id;
  final String imageUrl;
  final String title;
  final String? description;
  final String authorId;
  final String authorName;
  final String? authorAvatar;
  final List<String> tags;
  final int saves;
  final int comments;
  final DateTime createdAt;
  bool isSaved;

  Pin({
    String? id,
    required this.imageUrl,
    required this.title,
    this.description,
    required this.authorId,
    required this.authorName,
    this.authorAvatar,
    this.tags = const [],
    this.saves = 0,
    this.comments = 0,
    DateTime? createdAt,
    this.isSaved = false,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();
}

// ─── Board ──────────────────────────────────────────────────────────────────
class Board {
  final String id;
  final String name;
  final String ownerId;
  final List<Pin> pins;
  final bool isSecret;
  final DateTime createdAt;

  Board({
    String? id,
    required this.name,
    required this.ownerId,
    this.pins = const [],
    this.isSecret = false,
    DateTime? createdAt,
  })  : id = id ?? _uuid.v4(),
        createdAt = createdAt ?? DateTime.now();

  Board copyWith({String? name, List<Pin>? pins, bool? isSecret}) {
    return Board(
      id: id,
      name: name ?? this.name,
      ownerId: ownerId,
      pins: pins ?? this.pins,
      isSecret: isSecret ?? this.isSecret,
      createdAt: createdAt,
    );
  }

  String? get coverUrl =>
      pins.isNotEmpty ? pins.first.imageUrl : null;

  String? get cover2 =>
      pins.length > 1 ? pins[1].imageUrl : null;

  String? get cover3 =>
      pins.length > 2 ? pins[2].imageUrl : null;
}

// ─── Message ─────────────────────────────────────────────────────────────────
class Message {
  final String id;
  final String senderId;
  final String text;
  final DateTime sentAt;

  Message({
    String? id,
    required this.senderId,
    required this.text,
    DateTime? sentAt,
  })  : id = id ?? _uuid.v4(),
        sentAt = sentAt ?? DateTime.now();
}

class Conversation {
  final String id;
  final User otherUser;
  final List<Message> messages;

  Conversation({
    String? id,
    required this.otherUser,
    this.messages = const [],
  }) : id = id ?? _uuid.v4();

  Message? get lastMessage =>
      messages.isNotEmpty ? messages.last : null;
}

// ─── Interest ─────────────────────────────────────────────────────────────────
class Interest {
  final String id;
  final String name;
  final String emoji;
  final String imageUrl;

  const Interest({
    required this.id,
    required this.name,
    required this.emoji,
    required this.imageUrl,
  });
}

const List<Interest> allInterests = [
  Interest(
    id: 'art',
    name: 'Art',
    emoji: '🎨',
    imageUrl: 'https://images.unsplash.com/photo-1541367777708-7905fe3296c4?w=300',
  ),
  Interest(
    id: 'food',
    name: 'Food & Drink',
    emoji: '🍕',
    imageUrl: 'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=300',
  ),
  Interest(
    id: 'fashion',
    name: 'Fashion',
    emoji: '👗',
    imageUrl: 'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?w=300',
  ),
  Interest(
    id: 'travel',
    name: 'Travel',
    emoji: '✈️',
    imageUrl: 'https://images.unsplash.com/photo-1488085061387-422e29b40080?w=300',
  ),
  Interest(
    id: 'fitness',
    name: 'Fitness',
    emoji: '💪',
    imageUrl: 'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=300',
  ),
  Interest(
    id: 'home',
    name: 'Home Decor',
    emoji: '🏠',
    imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=300',
  ),
  Interest(
    id: 'drawing',
    name: 'Drawing',
    emoji: '✏️',
    imageUrl: 'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=300',
  ),
  Interest(
    id: 'nature',
    name: 'Nature',
    emoji: '🌿',
    imageUrl: 'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=300',
  ),
  Interest(
    id: 'photography',
    name: 'Photography',
    emoji: '📷',
    imageUrl: 'https://images.unsplash.com/photo-1502982720700-bfff97f2ecac?w=300',
  ),
  Interest(
    id: 'diy',
    name: 'DIY & Crafts',
    emoji: '🔨',
    imageUrl: 'https://images.unsplash.com/photo-1459411552884-841db9b3cc2a?w=300',
  ),
  Interest(
    id: 'beauty',
    name: 'Beauty',
    emoji: '💄',
    imageUrl: 'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=300',
  ),
  Interest(
    id: 'tech',
    name: 'Technology',
    emoji: '💻',
    imageUrl: 'https://images.unsplash.com/photo-1518770660439-4636190af475?w=300',
  ),
  Interest(
    id: 'quotes',
    name: 'Quotes',
    emoji: '💬',
    imageUrl: 'https://images.unsplash.com/photo-1455390582262-044cdead277a?w=300',
  ),
  Interest(
    id: 'animals',
    name: 'Animals',
    emoji: '🐾',
    imageUrl: 'https://images.unsplash.com/photo-1474511320723-9a56873867b5?w=300',
  ),
  Interest(
    id: 'music',
    name: 'Music',
    emoji: '🎵',
    imageUrl: 'https://images.unsplash.com/photo-1511379938547-c1f69419868d?w=300',
  ),
  Interest(
    id: 'books',
    name: 'Books',
    emoji: '📚',
    imageUrl: 'https://images.unsplash.com/photo-1544716278-ca5e3f4abd8c?w=300',
  ),
];
