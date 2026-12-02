import '../models/models.dart';

/// Initial catalog data. In production these collections are served by the
/// backend (admin-managed); they are bundled here so the app is fully
/// functional before the client's server accounts are connected.
class Seed {
  static const countries = <Country>[
    Country('Pakistan', 'PK', '+92', '🇵🇰'),
    Country('India', 'IN', '+91', '🇮🇳'),
    Country('Bangladesh', 'BD', '+880', '🇧🇩'),
    Country('United Arab Emirates', 'AE', '+971', '🇦🇪'),
    Country('Saudi Arabia', 'SA', '+966', '🇸🇦'),
    Country('United Kingdom', 'GB', '+44', '🇬🇧'),
    Country('United States', 'US', '+1', '🇺🇸'),
    Country('Canada', 'CA', '+1', '🇨🇦'),
    Country('Nepal', 'NP', '+977', '🇳🇵'),
    Country('Sri Lanka', 'LK', '+94', '🇱🇰'),
  ];

  static const gifts = <Gift>[
    Gift('rose', 'Rose', '🌹', 10, false),
    Gift('heart', 'Heart', '❤️', 25, false),
    Gift('teddy', 'Teddy', '🧸', 120, false),
    Gift('ring', 'Ring', '💍', 388, false),
    Gift('perfume', 'Perfume', '🌸', 499, false),
    Gift('car', 'Sports Car', '🚗', 999, true),
    Gift('crown', 'Crown', '👑', 1888, true),
    Gift('castle', 'Castle', '🏰', 3999, true),
    Gift('rocket', 'Rocket', '🚀', 5200, true),
    Gift('yacht', 'Yacht', '🛥️', 9999, true),
  ];

  /// Coin packages — ⚠️ SAMPLE rates. Final rates are a client decision
  /// (Structure Section 23) and are set from the Admin Dashboard.
  static const rechargePackages = <Map<String, int>>[
    {'coins': 100, 'rs': 20},
    {'coins': 500, 'rs': 100},
    {'coins': 1000, 'rs': 200},
    {'coins': 5000, 'rs': 1000},
    {'coins': 12000, 'rs': 2300},
    {'coins': 30000, 'rs': 5500},
  ];

  static AppUser user(String id, String name, {int points = 0, int level = 1, bool host = false, bool verified = false, String country = 'Pakistan'}) {
    return AppUser(id: id, name: name, points: points, level: level, isHost: host, verified: verified, countryName: country, avatarSeed: name);
  }

  static List<AppUser> topUsers() => [
        user('1004', 'Mahwish', points: 12560, level: 12, host: true, verified: true),
        user('1001', 'Ali Khan', points: 1250, level: 6, host: true),
        user('1002', 'Sara Malik', points: 980, level: 5),
        user('1003', 'Ahmed Raza', points: 762, level: 4),
        user('1005', 'Ayesha Noor', points: 12500, level: 11, host: true, verified: true),
        user('1006', 'Hamza Khan', points: 7840, level: 9, host: true),
        user('1007', 'Maira Ali', points: 11200, level: 10, host: true),
        user('1008', 'Usman Shah', points: 6310, level: 8),
      ];

  static AppUser official() => AppUser(
        id: '1', name: 'Apni Duniya Official', verified: true, avatarSeed: 'official', level: 99,
      );

  static AppUser coinSeller() => AppUser(
        id: '1004', name: 'Mahwish', isCoinSeller: true, verified: true, avatarSeed: 'Mahwish', level: 12, points: 12560,
      );

  static List<Room> rooms(List<AppUser> u) => [
        Room(id: '2001001', name: "Mahwish's Room", owner: u[0], category: 'Music', online: 128, seatCount: 15),
        Room(id: '2001002', name: 'Evening Hangout — Urdu Chit Chat', owner: u[1], category: 'Chat', online: 86, seatCount: 15),
        Room(id: '2001003', name: 'Gaming Lounge — PUBG Squad', owner: u[5], category: 'Games', online: 64, seatCount: 15),
        Room(id: '2001004', name: 'Music & Fun', owner: u[6], category: 'Music', online: 210, seatCount: 20),
        Room(id: '2001005', name: 'Love & Poetry', owner: u[4], category: 'Love', online: 45, seatCount: 10),
        Room(id: '2001006', name: 'Late Night Talks', owner: u[7], category: 'Chat', online: 33, seatCount: 15),
      ];

  static List<AppEvent> events() {
    final now = DateTime.now();
    return [
      AppEvent('e1', 'Eid Celebration', 'Festival event — special gifts & rewards', 'festival', now.add(const Duration(days: 3))),
      AppEvent('e2', 'Weekly CP', 'Weekly CP ranking is live', 'cp', now.add(const Duration(days: 2))),
      AppEvent('e3', 'Lucky Star', 'Play and collect points', 'lucky', now.add(const Duration(days: 5))),
      AppEvent('e4', 'Recharge Activity', 'Recharge rewards up to 30% bonus', 'recharge', now.add(const Duration(days: 7))),
      AppEvent('e5', 'Weekly Star', 'Top users of the week', 'featured', now.add(const Duration(days: 4))),
    ];
  }
}
