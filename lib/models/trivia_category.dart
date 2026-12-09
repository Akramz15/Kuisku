class TriviaCategory {
  const TriviaCategory({
    required this.id,
    required this.name,
    required this.iconName,
    required this.fallbackSlug,
  });

  final int id;
  final String name;
  final String iconName;
  final String fallbackSlug;

  static const Map<int, String> _indonesianNamesById = {
    9: 'Pengetahuan Umum',
    10: 'Buku & Sastra',
    11: 'Film',
    12: 'Musik',
    13: 'Teater & Musikal',
    14: 'Televisi',
    15: 'Gim Video',
    16: 'Permainan Papan',
    17: 'Sains & Alam',
    18: 'Komputer',
    19: 'Matematika',
    20: 'Mitologi',
    21: 'Olahraga',
    22: 'Geografi',
    23: 'Sejarah',
    24: 'Politik',
    25: 'Seni',
    26: 'Selebritas',
    27: 'Hewan',
    28: 'Kendaraan',
    29: 'Komik',
    30: 'Gawai',
    31: 'Anime & Manga',
    32: 'Kartun & Animasi',
  };

  String get shortName {
    return name
        .replaceFirst('Entertainment: ', '')
        .replaceFirst('Science: ', '');
  }

  String get indonesianName => _indonesianNamesById[id] ?? shortName;

  String displayName({required bool indonesian}) =>
      indonesian ? indonesianName : shortName;

  static String localizeRawCategory(String rawCategory) {
    final cleaned = rawCategory
        .replaceFirst('Entertainment: ', '')
        .replaceFirst('Science: ', '')
        .trim();
    final lower = cleaned.toLowerCase();
    const map = <String, String>{
      'general knowledge': 'Pengetahuan Umum',
      'books': 'Buku & Sastra',
      'film': 'Film',
      'film and tv': 'Film & TV',
      'music': 'Musik',
      'musicals & theatres': 'Teater & Musikal',
      'television': 'Televisi',
      'video games': 'Gim Video',
      'board games': 'Permainan Papan',
      'science & nature': 'Sains & Alam',
      'science': 'Sains',
      'computers': 'Komputer',
      'mathematics': 'Matematika',
      'mythology': 'Mitologi',
      'sports': 'Olahraga',
      'sport and leisure': 'Olahraga & Hiburan',
      'geography': 'Geografi',
      'history': 'Sejarah',
      'politics': 'Politik',
      'art': 'Seni',
      'arts and literature': 'Seni & Sastra',
      'celebrities': 'Selebritas',
      'animals': 'Hewan',
      'vehicles': 'Kendaraan',
      'comics': 'Komik',
      'gadgets': 'Gawai',
      'japanese anime & manga': 'Anime & Manga',
      'cartoon & animations': 'Kartun & Animasi',
    };
    return map[lower] ?? cleaned;
  }

  factory TriviaCategory.fromJson(Map<String, dynamic> json) {
    final id = (json['id'] as num?)?.toInt() ?? 9;
    final name = (json['name'] as String?) ?? 'General Knowledge';
    return TriviaCategory(
      id: id,
      name: name,
      iconName: _iconForCategory(id, name),
      fallbackSlug: _fallbackSlugForCategory(id, name),
    );
  }

  factory TriviaCategory.fromSqlite(Map<String, dynamic> map) {
    final id = (map['id'] as num).toInt();
    final name = map['name'] as String;
    return TriviaCategory(
      id: id,
      name: name,
      iconName: _iconForCategory(id, name),
      fallbackSlug: _fallbackSlugForCategory(id, name),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'cached_at': DateTime.now().toIso8601String(),
    };
  }

  static String _iconForCategory(int id, String name) {
    final lower = name.toLowerCase();
    if (id == 18 || lower.contains('computer') || lower.contains('gadget')) {
      return 'code';
    }
    if (id == 17 || lower.contains('science') || lower.contains('nature')) {
      return 'science';
    }
    if (id == 19 || lower.contains('math')) {
      return 'math';
    }
    if (id == 23 ||
        id == 22 ||
        lower.contains('history') ||
        lower.contains('geo')) {
      return 'history';
    }
    if (lower.contains('book') ||
        lower.contains('art') ||
        lower.contains('myth')) {
      return 'book';
    }
    if (lower.contains('general')) {
      return 'psychology';
    }
    return 'sparkles';
  }

  static String _fallbackSlugForCategory(int id, String name) {
    final lower = name.toLowerCase();
    if (id == 17 || id == 18 || id == 19 || lower.contains('science')) {
      return 'science';
    }
    if (id == 23 || lower.contains('history')) {
      return 'history';
    }
    if (id == 22 || lower.contains('geo')) {
      return 'geography';
    }
    if (lower.contains('music')) {
      return 'music';
    }
    if (lower.contains('film') || lower.contains('television')) {
      return 'film_and_tv';
    }
    if (lower.contains('sport')) {
      return 'sport_and_leisure';
    }
    if (lower.contains('book') || lower.contains('art')) {
      return 'arts_and_literature';
    }
    return 'general_knowledge';
  }
}
