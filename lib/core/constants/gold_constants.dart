abstract final class MarketType {
  static const String global = 'global';
  static const String myanmar = 'myanmar';
}

/// Grades that are not part of [GoldQuality] (global reference gold).
abstract final class GoldGrades {
  static const String twentyFourKarat = '24K';
}

abstract final class GoldCategories {
  static const String rings = 'Rings';
  static const String necklaces = 'Necklaces';
  static const String bracelets = 'Bracelets';
  static const String bangles = 'Bangles';
  static const String earrings = 'Earrings';
  static const String pendants = 'Pendants';

  static const List<String> all = [
    rings,
    necklaces,
    bracelets,
    bangles,
    earrings,
    pendants,
  ];
}
