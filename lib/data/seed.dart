import '../models/models.dart';

/// Initial catalog data. In production these collections are served by the
/// backend (admin-managed); they are bundled here so the app is fully
/// functional before the client's server accounts are connected.
class Seed {
  // v1.9.0 — ALL countries (client: tapping Pakistan must show overall
  // countries). Pakistan pinned first, then the previous shortlist,
  // then alphabetical. Search in the picker filters this list.
  static const countries = <Country>[
    Country('Pakistan', 'PK', '+92'),
    Country('India', 'IN', '+91'),
    Country('Bangladesh', 'BD', '+880'),
    Country('United Arab Emirates', 'AE', '+971'),
    Country('Saudi Arabia', 'SA', '+966'),
    Country('United Kingdom', 'GB', '+44'),
    Country('United States', 'US', '+1'),
    Country('Canada', 'CA', '+1'),
    Country('Nepal', 'NP', '+977'),
    Country('Sri Lanka', 'LK', '+94'),
    Country('Afghanistan', 'AF', '+93'),
    Country('Algeria', 'DZ', '+213'),
    Country('Argentina', 'AR', '+54'),
    Country('Australia', 'AU', '+61'),
    Country('Austria', 'AT', '+43'),
    Country('Bahrain', 'BH', '+973'),
    Country('Belgium', 'BE', '+32'),
    Country('Bhutan', 'BT', '+975'),
    Country('Brazil', 'BR', '+55'),
    Country('Brunei', 'BN', '+673'),
    Country('Cambodia', 'KH', '+855'),
    Country('Cameroon', 'CM', '+237'),
    Country('Chile', 'CL', '+56'),
    Country('China', 'CN', '+86'),
    Country('Colombia', 'CO', '+57'),
    Country('Croatia', 'HR', '+385'),
    Country('Cyprus', 'CY', '+357'),
    Country('Czech Republic', 'CZ', '+420'),
    Country('Denmark', 'DK', '+45'),
    Country('Egypt', 'EG', '+20'),
    Country('Ethiopia', 'ET', '+251'),
    Country('Finland', 'FI', '+358'),
    Country('France', 'FR', '+33'),
    Country('Georgia', 'GE', '+995'),
    Country('Germany', 'DE', '+49'),
    Country('Ghana', 'GH', '+233'),
    Country('Greece', 'GR', '+30'),
    Country('Hong Kong', 'HK', '+852'),
    Country('Hungary', 'HU', '+36'),
    Country('Indonesia', 'ID', '+62'),
    Country('Iran', 'IR', '+98'),
    Country('Iraq', 'IQ', '+964'),
    Country('Ireland', 'IE', '+353'),
    Country('Israel', 'IL', '+972'),
    Country('Italy', 'IT', '+39'),
    Country('Japan', 'JP', '+81'),
    Country('Jordan', 'JO', '+962'),
    Country('Kazakhstan', 'KZ', '+7'),
    Country('Kenya', 'KE', '+254'),
    Country('Kuwait', 'KW', '+965'),
    Country('Kyrgyzstan', 'KG', '+996'),
    Country('Laos', 'LA', '+856'),
    Country('Lebanon', 'LB', '+961'),
    Country('Libya', 'LY', '+218'),
    Country('Malaysia', 'MY', '+60'),
    Country('Maldives', 'MV', '+960'),
    Country('Mexico', 'MX', '+52'),
    Country('Morocco', 'MA', '+212'),
    Country('Myanmar', 'MM', '+95'),
    Country('Netherlands', 'NL', '+31'),
    Country('New Zealand', 'NZ', '+64'),
    Country('Nigeria', 'NG', '+234'),
    Country('Norway', 'NO', '+47'),
    Country('Oman', 'OM', '+968'),
    Country('Palestine', 'PS', '+970'),
    Country('Philippines', 'PH', '+63'),
    Country('Poland', 'PL', '+48'),
    Country('Portugal', 'PT', '+351'),
    Country('Qatar', 'QA', '+974'),
    Country('Romania', 'RO', '+40'),
    Country('Russia', 'RU', '+7'),
    Country('Singapore', 'SG', '+65'),
    Country('Somalia', 'SO', '+252'),
    Country('South Africa', 'ZA', '+27'),
    Country('South Korea', 'KR', '+82'),
    Country('Spain', 'ES', '+34'),
    Country('Sudan', 'SD', '+249'),
    Country('Sweden', 'SE', '+46'),
    Country('Switzerland', 'CH', '+41'),
    Country('Syria', 'SY', '+963'),
    Country('Taiwan', 'TW', '+886'),
    Country('Tajikistan', 'TJ', '+992'),
    Country('Tanzania', 'TZ', '+255'),
    Country('Thailand', 'TH', '+66'),
    Country('Togo', 'TG', '+228'),
    Country('Tunisia', 'TN', '+216'),
    Country('Turkey', 'TR', '+90'),
    Country('Turkmenistan', 'TM', '+993'),
    Country('Uganda', 'UG', '+256'),
    Country('Ukraine', 'UA', '+380'),
    Country('Uzbekistan', 'UZ', '+998'),
    Country('Vietnam', 'VN', '+84'),
    Country('Yemen', 'YE', '+967'),
    Country('Zambia', 'ZM', '+260'),
    Country('Zimbabwe', 'ZW', '+263'),
  ];

  // Gift catalog — old ids kept (admin_state / other screens use
  // them), extended in v1.7.0 with the meeting gift tabs. All prices
  // below are as shown in client meeting videos 2026-12-10 — to
  // confirm with client. Some names were truncated in the videos.
  static const gifts = <Gift>[
    Gift('rose', 'Rose', 10, false, imageAsset: 'assets/generated/jewel_00.webp'),
    Gift('heart', 'Heart', 25, false, imageAsset: 'assets/generated/jewel_01.webp'),
    Gift('teddy', 'Teddy', 120, false, imageAsset: 'assets/generated/jewel_02.webp'),
    Gift('ring', 'Diamond Ring', 388, false, imageAsset: 'assets/generated/jewel_14.webp'),
    Gift('perfume', 'Perfume', 499, false, imageAsset: 'assets/generated/jewel_10.webp'),
    Gift('car', 'Sports Car', 999, true, imageAsset: 'assets/generated/jewel_12.webp'),
    Gift('crown', 'Crown', 1888, true, imageAsset: 'assets/generated/jewel_06.webp'),
    Gift('castle', 'Castle', 3999, true, imageAsset: 'assets/generated/jewel_07.webp'),
    Gift('rocket', 'Rocket', 5200, true, imageAsset: 'assets/generated/jewel_13.webp'),
    Gift('yacht', 'Yacht', 9999, true, imageAsset: 'assets/generated/jewel_11.webp'),
    // Activity tab
    Gift('cyber_car', 'Cyberpunk Car', 140389, true, imageAsset: 'assets/generated/gift_cyber_car.webp', isPremium: true),
    Gift('knight', 'Knights Templar', 1727989, true, imageAsset: 'assets/generated/gift_knight.webp', isPremium: true),
    Gift('sky_city', 'Sky City', 453589, true, imageAsset: 'assets/generated/gift_sky_city.webp', isPremium: true),
    Gift('gift_box', 'Gift Box', 40000, false, imageAsset: 'assets/generated/gift_box_gold.webp'),
    Gift('diamond_gift', 'Diamond Gift', 80000, true, imageAsset: 'assets/generated/gift_diamond.webp', isPremium: true),
    Gift('winter_tree', 'Yuletide Card', 80000, false, imageAsset: 'assets/generated/gift_winter_tree.webp'),
    Gift('workshop', 'Workshop Gift', 200000, true, imageAsset: 'assets/generated/gift_workshop.webp', isPremium: true),
    Gift('flame_feast', 'Flame Grill', 200000, true, imageAsset: 'assets/generated/gift_flame_feast.webp', isPremium: true),
    // Lucky tab
    Gift('orange_juice', 'Orange Juice', 200, false, imageAsset: 'assets/generated/gift_orange_juice.webp'),
    Gift('coconut', 'Coconut Water', 300, false, imageAsset: 'assets/generated/gift_coconut.webp'),
    Gift('popsicle', 'Popsicle', 400, false, imageAsset: 'assets/generated/gift_popsicle.webp'),
    Gift('swim_ring', 'Swimming Ring', 800, false, imageAsset: 'assets/generated/gift_swim_ring.webp'),
    Gift('mask', 'Mystery Gift', 8400, false, imageAsset: 'assets/generated/gift_mask.webp'),
    Gift('ice_sword', 'Ice Sword', 77, false, imageAsset: 'assets/generated/gift_ice_sword.webp'),
    Gift('ice_totem', 'Ice Totem', 177, false, imageAsset: 'assets/generated/gift_ice_totem.webp'),
    Gift('ice_wand', 'Ice Magic Wand', 277, false, imageAsset: 'assets/generated/gift_ice_wand.webp'),
    // Lucky tab 24 gifts (client Ali video 2026-12-29, exact names/prices/pages)
    Gift('lucky_butterfly', 'Lucky Butterfly', 2160, false, imageAsset: 'assets/generated/gift_lucky_butterfly.webp'),
    Gift('lucky_icecream', 'Lucky Icecream', 324, false, imageAsset: 'assets/generated/gift_lucky_icecream.webp'),
    Gift('lucky_sunflower', 'Lucky Sunflower', 756, false, imageAsset: 'assets/generated/gift_lucky_sunflower.webp'),
    Gift('magic_snow', 'Magic Snow', 540, false, imageAsset: 'assets/generated/gift_magic_snow.webp'),
    Gift('lucky_chicken', 'Lucky Chicken', 864, false, imageAsset: 'assets/generated/gift_lucky_chicken.webp'),
    Gift('pigeon', 'pigeon', 30, false, imageAsset: 'assets/generated/gift_pigeon.webp'),
    Gift('flower_bunch', 'Flower Bunch', 50, false, imageAsset: 'assets/generated/gift_flower_bunch.webp'),
    Gift('lucky_clover', 'Lucky Clover', 216, false, imageAsset: 'assets/generated/gift_lucky_clover.webp'),
    Gift('golden_rocket', 'Golden Rocket', 5400, false, imageAsset: 'assets/generated/gift_golden_rocket.webp'),
    Gift('golden_microphone', 'Golden Microphone', 10800, false, imageAsset: 'assets/generated/gift_microphone.webp'),
    Gift('lucky_star', 'LuckyStar', 21600, false, imageAsset: 'assets/generated/lucky_star_big.webp'),
    Gift('lucky_rose', 'Lucky Rose', 540, false, imageAsset: 'assets/generated/gift_lucky_rose.webp'),
    Gift('football', 'football', 1080, false, imageAsset: 'assets/generated/gift_football.webp'),
    Gift('magic_ball', 'Magic ball', 864, false, imageAsset: 'assets/generated/gift_magic_ball.webp'),
    Gift('lucky_microphone', 'Lucky microphone', 2700, false, imageAsset: 'assets/generated/gift_lucky_microphone.webp'),
    Gift('lucky_kiss', 'Lucky Kiss', 1620, false, imageAsset: 'assets/generated/gift_lucky_kiss.webp'),
    Gift('fire_knife', 'Fire Knife', 77, false, imageAsset: 'assets/generated/gift_fire_knife.webp'),
    Gift('fire_totem', 'Fire Totem', 177, false, imageAsset: 'assets/generated/gift_fire_totem.webp'),
    Gift('fire_wand', 'Fire Magic Wand', 277, false, imageAsset: 'assets/generated/gift_fire_wand.webp'),
    Gift('lucky_crown', 'Lucky Crown', 3240, false, imageAsset: 'assets/generated/gift_lucky_crown.webp'),
    // Gift tab
    Gift('lion_crown', 'Lion Crown', 12949, true, imageAsset: 'assets/generated/gift_lion_crown.webp', isPremium: true),
    Gift('golden_apple', 'Golden Apple', 23589, true, imageAsset: 'assets/generated/gift_golden_apple.webp', isPremium: true),
    Gift('gem_scepter', 'Gem Scepter', 32905, true, imageAsset: 'assets/generated/gift_gem_scepter.webp', isPremium: true),
    Gift('crown_gold', 'Crown', 32589, true, imageAsset: 'assets/generated/gift_crown.webp', isPremium: true),
    Gift('lion_king', 'Lion King', 67789, true, imageAsset: 'assets/generated/gift_lion_king.webp', isPremium: true),
    Gift('bb_gun', 'BB Gun', 91591, true, imageAsset: 'assets/generated/gift_bb_gun.webp', isPremium: true),
    Gift('anubis', 'Anubis', 107989, true, imageAsset: 'assets/generated/gift_anubis.webp', isPremium: true),
    Gift('birthday', 'Happy Birthday', 107989, true, imageAsset: 'assets/generated/gift_birthday.webp', isPremium: true),
    // Relationship tab
    Gift('cp_ring', 'CP Ring', 50000, true, imageAsset: 'assets/generated/gift_cp_ring.webp', isPremium: true),
    Gift('spring', 'Spring Gift', 800000, true, imageAsset: 'assets/generated/gift_spring.webp', isPremium: true),
    Gift('magic', 'Magic Gift', 1200000, true, imageAsset: 'assets/generated/gift_magic.webp', isPremium: true),
    Gift('moon', 'Moon Gift', 2400000, true, imageAsset: 'assets/generated/gift_moon.webp', isPremium: true),
    Gift('rose_vow', 'Rose Vow', 3111108, true, imageAsset: 'assets/generated/gift_rose_vow.webp', isPremium: true),
    Gift('flower_sea', 'Sea of Flowers', 3111108, true, imageAsset: 'assets/generated/gift_flower_sea.webp', isPremium: true),
    // Custom tab
    Gift('microphone', 'Microphone', 3240, false, imageAsset: 'assets/generated/gift_microphone.webp'),
  ];

  /// Coin packages — CLIENT-CONFIRMED rates (Coin Sheet, 2026-12-04):
  /// 100 coins per PKR; 1 USD = 280 PKR. All 20 official packages.
  static final rechargePackages = <Map<String, int>>[
    for (var pkr = 1000; pkr <= 20000; pkr += 1000) {'coins': pkr * 100, 'rs': pkr},
  ];

  static AppUser user(String id, String name, {int points = 0, int level = 1, bool host = false, bool verified = false, String country = 'Pakistan', String countryCode = 'PK', int wealth = 1, int charm = 1, String gender = '', List<String>? tags}) {
    return AppUser(id: id, name: name, points: points, level: level, isHost: host, verified: verified, countryName: country, countryCode: countryCode, avatarSeed: name, wealthLevel: wealth, charmLevel: charm, gender: gender, tags: tags);
  }

  // Sample people (pre-backend app) — existing names/values kept;
  // v2.1.0 adds sending/receiving levels, gender, country, tags so
  // the Friends list (client point 11) renders from real records.
  static List<AppUser> topUsers() => [
        user('1004', 'MEHWISH', points: 12560, level: 12, host: true, verified: true, wealth: 24, charm: 27, gender: 'Female', tags: ['Agency', 'Host Star']),
        user('1001', 'Ali Khan', points: 1250, level: 6, host: true, wealth: 15, charm: 12, gender: 'Male'),
        user('1002', 'Sara Malik', points: 980, level: 5, wealth: 9, charm: 14, gender: 'Female'),
        user('1003', 'Ahmed Raza', points: 762, level: 4, wealth: 11, charm: 8, gender: 'Male'),
        user('1005', 'Ayesha Noor', points: 12500, level: 11, host: true, verified: true, wealth: 21, charm: 25, gender: 'Female', tags: ['Weekly Star']),
        user('1006', 'Hamza Khan', points: 7840, level: 9, host: true, wealth: 18, charm: 16, gender: 'Male'),
        user('1007', 'Maira Ali', points: 11200, level: 10, host: true, wealth: 13, charm: 19, gender: 'Female'),
        user('1008', 'Usman Shah', points: 6310, level: 8, wealth: 16, charm: 10, gender: 'Male'),
      ];

  static AppUser official() => AppUser(
        id: '1', name: 'Apni Duniya Official', verified: true, isOfficial: true, avatarSeed: 'official', level: 99, tags: ['Official'],
      );

  static AppUser coinSeller() => AppUser(
        id: '1004', name: 'MEHWISH', isCoinSeller: true, verified: true, avatarSeed: 'MEHWISH', level: 12, points: 12560,
      );

  static List<Room> rooms(List<AppUser> u) => [
        Room(id: '2001001', name: "MEHWISH's Room", owner: u[0], category: 'Music', online: 128, seatCount: 20, level: 36, totalCoins: 100100000),
        Room(id: '2001002', name: 'Evening Hangout — Urdu Chit Chat', owner: u[1], category: 'Chat', online: 86, seatCount: 20),
        Room(id: '2001003', name: 'Gaming Lounge — PUBG Squad', owner: u[5], category: 'Games', online: 64, seatCount: 20),
        Room(id: '2001004', name: 'Music & Fun', owner: u[6], category: 'Music', online: 210, seatCount: 20),
        Room(id: '2001005', name: 'Love & Poetry', owner: u[4], category: 'Love', online: 45, seatCount: 20),
        Room(id: '2001006', name: 'Late Night Talks', owner: u[7], category: 'Chat', online: 33, seatCount: 20),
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
