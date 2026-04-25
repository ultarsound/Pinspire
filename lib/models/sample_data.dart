import 'models.dart';

final List<Pin> samplePins = [
  Pin(
    id: '1',
    imageUrl:
        'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=400',
    title: 'Elegant makeup look',
    description: 'Beautiful and subtle everyday makeup',
    authorId: 'u2',
    authorName: 'Sara Lee',
    authorAvatar: 'https://i.pravatar.cc/150?img=5',
    tags: ['beauty', 'makeup', 'fashion'],
    saves: 342,
  ),
  Pin(
    id: '2',
    imageUrl:
        'https://images.unsplash.com/photo-1504674900247-0877df9cc836?w=400',
    title: 'Delicious toast recipe',
    description: 'Blueberry cream cheese toast',
    authorId: 'u3',
    authorName: 'Chef Marie',
    authorAvatar: 'https://i.pravatar.cc/150?img=9',
    tags: ['food', 'recipe', 'breakfast'],
    saves: 1200,
  ),
  Pin(
    id: '3',
    imageUrl: 'https://images.unsplash.com/photo-1558769132-cb1aea458c5e?w=400',
    title: 'Burgundy outfit ideas',
    description: 'Elegant blazer set for any occasion',
    authorId: 'u4',
    authorName: 'Fashion Hub',
    authorAvatar: 'https://i.pravatar.cc/150?img=12',
    tags: ['fashion', 'outfit', 'style'],
    saves: 876,
  ),
  Pin(
    id: '4',
    imageUrl:
        'https://images.unsplash.com/photo-1513364776144-60967b0f800f?w=400',
    title: 'Pencil portrait art',
    description: 'Realistic pencil drawing technique',
    authorId: 'u5',
    authorName: 'ArtByNour',
    authorAvatar: 'https://i.pravatar.cc/150?img=15',
    tags: ['drawing', 'art', 'portrait'],
    saves: 654,
  ),
  Pin(
    id: '5',
    imageUrl:
        'https://images.unsplash.com/photo-1441974231531-c6227db76b6e?w=400',
    title: 'Forest walk at dawn',
    description: 'Morning light through the trees',
    authorId: 'u6',
    authorName: 'Nature Lens',
    authorAvatar: 'https://i.pravatar.cc/150?img=18',
    tags: ['nature', 'travel', 'photography'],
    saves: 2300,
  ),
  Pin(
    id: '6',
    imageUrl:
        'https://images.unsplash.com/photo-1522335789203-aabd1fc54bc9?w=400',
    title: 'Skincare routine 2024',
    description: 'Morning & night skincare steps',
    authorId: 'u7',
    authorName: 'GlowUp',
    authorAvatar: 'https://i.pravatar.cc/150?img=20',
    tags: ['beauty', 'skincare'],
    saves: 430,
  ),
  Pin(
    id: '7',
    imageUrl:
        'https://images.unsplash.com/photo-1488085061387-422e29b40080?w=400',
    title: 'Santorini vibes',
    description: 'White and blue buildings over the sea',
    authorId: 'u8',
    authorName: 'WanderLust',
    authorAvatar: 'https://i.pravatar.cc/150?img=22',
    tags: ['travel', 'greece', 'summer'],
    saves: 5400,
  ),
  Pin(
    id: '8',
    imageUrl: 'https://images.unsplash.com/photo-1555041469-a586c61ea9bc?w=400',
    title: 'Cozy living room',
    description: 'Minimalist home decor inspo',
    authorId: 'u9',
    authorName: 'HomeVibes',
    authorAvatar: 'https://i.pravatar.cc/150?img=25',
    tags: ['home', 'decor', 'minimalist'],
    saves: 1890,
  ),
  Pin(
    id: '9',
    imageUrl:
        'https://images.unsplash.com/photo-1571019613454-1cb2f99b2d8b?w=400',
    title: 'Morning workout routine',
    description: '30-minute full body burn',
    authorId: 'u10',
    authorName: 'FitLife',
    authorAvatar: 'https://i.pravatar.cc/150?img=28',
    tags: ['fitness', 'workout', 'health'],
    saves: 3200,
  ),
  Pin(
    id: '10',
    imageUrl:
        'https://images.unsplash.com/photo-1474511320723-9a56873867b5?w=400',
    title: 'Baby fox in the wild',
    description: 'Captured in the misty morning',
    authorId: 'u11',
    authorName: 'WildClick',
    authorAvatar: 'https://i.pravatar.cc/150?img=30',
    tags: ['animals', 'nature', 'photography'],
    saves: 7800,
  ),
  Pin(
    id: '11',
    imageUrl:
        'https://images.unsplash.com/photo-1567620905732-2d1ec7ab7445?w=400',
    title: 'Pasta night',
    description: 'Creamy mushroom pasta recipe',
    authorId: 'u3',
    authorName: 'Chef Marie',
    authorAvatar: 'https://i.pravatar.cc/150?img=9',
    tags: ['food', 'pasta', 'dinner'],
    saves: 940,
  ),
  Pin(
    id: '12',
    imageUrl:
        'https://images.unsplash.com/photo-1511379938547-c1f69419868d?w=400',
    title: 'Aesthetic music setup',
    description: 'Vintage vinyl collection',
    authorId: 'u12',
    authorName: 'SoundBoard',
    authorAvatar: 'https://i.pravatar.cc/150?img=33',
    tags: ['music', 'aesthetic', 'vintage'],
    saves: 560,
  ),
];

List<Pin> getPinsForInterests(List<String> interests) {
  if (interests.isEmpty) {
    return List.from(samplePins);
  }

  final filtered = samplePins.where((p) {
    return p.tags.any((tag) => interests.contains(tag));
  }).toList();

  if (filtered.length < 6) {
    filtered.addAll(samplePins.take(6 - filtered.length));
  }

  return filtered;
}
