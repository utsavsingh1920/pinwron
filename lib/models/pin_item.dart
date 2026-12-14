// A single catalogue is shared by Home, Explore, Search, Pin Details and Saved.
class PinItem {
  final String id, title, category, path;
  final String? description;
  final String? creator;
  const PinItem(
    this.id,
    this.title,
    this.category,
    this.path, {
    this.description,
    this.creator,
  });
}

final List<PinItem> catalogue = [
  ..._items('nature', 'Nature', 12),
  ..._items('travel', 'Travel', 12),
  ..._items(
    'architecture',
    'Architecture',
    11,
    indices: const [1, 2, 3, 4, 5, 6, 8, 9, 10, 11, 12],
  ),
  ..._items('food', 'Food', 12),
  ..._items('fashion', 'Fashion', 12),
  ..._items('art', 'Art & Illustration', 12),
  ..._items('photography', 'Photography', 14),
  ..._items('technology', 'Technology & Design', 14),
];

List<PinItem> _items(
  String folder,
  String category,
  int count, {
  List<int>? indices,
}) => List.generate(count, (i) {
  final fileIndex = indices == null ? i + 1 : indices[i];
  return PinItem(
    '${folder}_${fileIndex.toString().padLeft(2, '0')}',
    _title(folder, i),
    category,
    'assets/images/home/$folder/${folder}_${fileIndex.toString().padLeft(2, '0')}.jpg',
  );
});

String _title(String folder, int i) {
  const words = {
    'nature': [
      'Quiet mountain morning',
      'Into the green',
      'Nature in bloom',
      'Forest escape',
    ],
    'travel': [
      'A place to remember',
      'Wander more',
      'Coastal getaway',
      'Road to somewhere',
    ],
    'architecture': [
      'Modern living',
      'Beautiful spaces',
      'Minimal architecture',
      'Interior inspiration',
    ],
    'food': [
      'A little taste of joy',
      'Fresh and delicious',
      'Coffee moment',
      'Food inspiration',
    ],
    'fashion': [
      'Everyday style',
      'Modern outfit ideas',
      'Style inspiration',
      'Effortless look',
    ],
    'art': [
      'Creative expression',
      'Color and form',
      'Artistic mood',
      'A visual story',
    ],
    'photography': [
      'Captured moments',
      'Aesthetic frame',
      'Visual diary',
      'Light and shadow',
    ],
    'technology': [
      'Creative workspace',
      'Design your setup',
      'Future forward',
      'Digital inspiration',
    ],
  };
  final list = words[folder]!;
  return list[i % list.length];
}
