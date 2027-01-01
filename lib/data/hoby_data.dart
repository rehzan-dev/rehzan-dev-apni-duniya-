import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Hoby-style catalogs for Phase 1 (v1.6.0).
///
/// All prices, rewards and amounts here are DEMO values — the client has
/// NOT confirmed final Nobility prices, task rewards, blind-box odds or
/// sign-in rewards. They are labelled as samples wherever shown.
/// Structure, levels and mechanics follow Hoby's own structure (see
/// HOBY-APK-INVENTORY.md §2), re-implemented in our own code with our
/// pastel theme.
/// One item of the Popular tab banner carousel (v1.8.0). See
/// HobyData.popularBanners for the sequence and the meaning of kind.
class PopularBanner {
  final String asset;
  final String title;
  final String subtitle;
  final String kind;
  final String payload;
  final bool showLabel;
  bool get isClientSlide => kind == 'event' && !showLabel;
  const PopularBanner.eventImage(String image, this.title, this.payload)
    : asset = 'assets/generated/dec25_$image.webp',
      kind = 'event',
      subtitle = '',
      showLabel = false;
  const PopularBanner(
    this.asset,
    this.title,
    this.subtitle,
    this.kind, [
    this.payload = '',
    this.showLabel = true,
  ]);
}

class HobyData {
  /// Nobility / Aristocracy — 5 levels, as in Hoby (giftable cards,
  /// renewal discount within 7 days of expiry, cards go to backpack).
  static const List<NobilityLevel> nobilityLevels = [
    NobilityLevel(
      level: 1,
      name: 'Bronze Noble',
      priceCoins: 2999,
      perks: [
        'Noble badge on profile',
        'Special room entry effect',
        'Noble card in backpack',
      ],
    ),
    NobilityLevel(
      level: 2,
      name: 'Silver Noble',
      priceCoins: 5999,
      perks: [
        'Silver badge + frame',
        'Room entry effect',
        'Priority mic queue',
        'Noble card in backpack',
      ],
    ),
    NobilityLevel(
      level: 3,
      name: 'Gold Noble',
      priceCoins: 12999,
      perks: [
        'Gold badge + frame',
        'Golden entry effect',
        'Exclusive chat bubble',
        'Noble card in backpack',
      ],
    ),
    NobilityLevel(
      level: 4,
      name: 'Platinum Noble',
      priceCoins: 29999,
      perks: [
        'Platinum badge + frame',
        'Platinum entry effect',
        'Exclusive avatar frame',
        'Noble card in backpack',
      ],
    ),
    NobilityLevel(
      level: 5,
      name: 'Diamond Noble',
      priceCoins: 59999,
      perks: [
        'Diamond badge + frame',
        'Diamond entry effect',
        'Top rank on profiles',
        'Noble card in backpack',
      ],
    ),
  ];

  /// Mic seat skins — the frame colour shown around a seated user's
  /// avatar in the voice room.
  static const List<(String, Color)> micSkins = [
    ('Classic Gold', Color(0xFFFFCC00)),
    ('Rose Pink', Color(0xFFFF2D55)),
    ('Royal Purple', Color(0xFF6750A4)),
    ('Sky Blue', Color(0xFF2F74FB)),
    ('Emerald', Color(0xFF06997C)),
  ];

  /// Daily tasks (Task Center). Rewards are demo values.
  static List<DailyTask> freshDailyTasks() => [
    DailyTask(
      id: 't1',
      title: 'Sign in today',
      description: 'Open the app and claim your daily reward',
      rewardCoins: 100,
    ),
    DailyTask(
      id: 't2',
      title: 'Join a voice room',
      description: 'Spend 10 minutes in any voice room',
      rewardCoins: 200,
    ),
    DailyTask(
      id: 't3',
      title: 'Send a gift',
      description: 'Send any gift to a host',
      rewardCoins: 150,
    ),
    DailyTask(
      id: 't4',
      title: 'Post a Moment',
      description: 'Share a moment with your friends',
      rewardCoins: 150,
    ),
    DailyTask(
      id: 't5',
      title: 'Follow a host',
      description: 'Follow any host in a room',
      rewardCoins: 100,
    ),
    DailyTask(
      id: 't6',
      title: 'Chat in a room',
      description: 'Send 5 messages in a voice room',
      rewardCoins: 100,
    ),
  ];

  /// 7-day Daily Rewards (v1.9.0, client 2026-12-13): Day 1 = 100
  /// coins, Day 2 = frame, Day 3 = 200, Day 4 = frame, Day 5 = 300,
  /// Day 6 = frame. Day 7 was not spoken — 500 coins from the
  /// client's Weekly Sign-in reference image [unclear — to confirm].
  static const List<SignInReward> signInRewardDays = [
    SignInReward.coins(100),
    SignInReward.frame('Hearts Frame', 'assets/generated/frame_hearts.webp'),
    SignInReward.coins(200),
    SignInReward.frame('Blue Royal Frame', 'assets/generated/frame_blue.webp'),
    SignInReward.coins(300),
    SignInReward.frame(
      'Royal Crown Frame',
      'assets/generated/frame_royal.webp',
    ),
    SignInReward.coins(500),
  ];

  /// Coin amounts only (0 on frame days) — kept for older callers.
  static const List<int> signInRewards = [100, 0, 200, 0, 300, 0, 500];

  /// Blind-box (gacha) collectibles. Rarity weights are demo values.
  static const List<BlindBoxItem> blindBoxItems = [
    BlindBoxItem(
      id: 'bb1',
      name: 'Lucky Rose',
      rarity: 'Common',
      icon: Icons.local_florist,
    ),
    BlindBoxItem(
      id: 'bb2',
      name: 'Sweet Heart',
      rarity: 'Common',
      icon: Icons.favorite,
    ),
    BlindBoxItem(
      id: 'bb3',
      name: 'Mini Teddy',
      rarity: 'Common',
      icon: Icons.toys,
    ),
    BlindBoxItem(
      id: 'bb4',
      name: 'Star Charm',
      rarity: 'Rare',
      icon: Icons.star,
    ),
    BlindBoxItem(
      id: 'bb5',
      name: 'Moon Light',
      rarity: 'Rare',
      icon: Icons.nightlight_round,
    ),
    BlindBoxItem(
      id: 'bb6',
      name: 'Golden Ring',
      rarity: 'Rare',
      icon: Icons.diamond,
    ),
    BlindBoxItem(
      id: 'bb7',
      name: 'Royal Crown',
      rarity: 'Epic',
      icon: Icons.workspace_premium,
    ),
    BlindBoxItem(
      id: 'bb8',
      name: 'Magic Castle',
      rarity: 'Epic',
      icon: Icons.castle,
    ),
    BlindBoxItem(
      id: 'bb9',
      name: 'Phoenix Wings',
      rarity: 'Legendary',
      icon: Icons.auto_awesome,
    ),
    BlindBoxItem(
      id: 'bb10',
      name: 'Dragon Pearl',
      rarity: 'Legendary',
      icon: Icons.flutter_dash,
    ),
  ];

  /// Blind-box open price (demo value).
  static const int blindBoxPrice = 500;

  /// Gift categories for the gift bottom sheet (Hoby-style tabs,
  /// v1.7.0). Prices as shown in client meeting videos 2026-12-10 —
  /// to confirm with client. BlindBox tab shows blind-box items;
  /// Custom tab shows the Microphone + Backpack sub-view.
  static const Map<String, List<String>> giftCategories = {
    'Gift': [
      'lion_crown',
      'golden_apple',
      'gem_scepter',
      'crown_gold',
      'lion_king',
      'bb_gun',
      'anubis',
      'birthday',
    ],
    'Activity': [
      'cyber_car',
      'knight',
      'sky_city',
      'gift_box',
      'diamond_gift',
      'winter_tree',
      'workshop',
      'flame_feast',
    ],
    // 24 Lucky gifts, exact client-video order/prices (2026-12-29).
    'Lucky': [
      'lucky_butterfly',
      'lucky_icecream',
      'lucky_sunflower',
      'magic_snow',
      'lucky_chicken',
      'pigeon',
      'flower_bunch',
      'lucky_clover',
      'golden_rocket',
      'golden_microphone',
      'lucky_star',
      'lucky_rose',
      'football',
      'magic_ball',
      'lucky_microphone',
      'lucky_kiss',
      'mask',
      'ice_sword',
      'ice_totem',
      'ice_wand',
      'fire_knife',
      'fire_totem',
      'fire_wand',
      'lucky_crown',
    ],
    'Relationship': [
      'cp_ring',
      'spring',
      'magic',
      'moon',
      'rose_vow',
      'flower_sea',
    ],
    'BlindBox': [],
    'Custom': ['golden_microphone', 'lucky_star', 'microphone'],
  };

  /// Treasure-chest boxes (Room Rewards). Targets/prizes as shown in
  /// client meeting 2026-12-10 — to confirm with client. Lv3/Lv4
  /// targets were not shown in the videos.
  static const List<TreasureChestBox> treasureChestBoxes = [
    TreasureChestBox(level: 1, targetCoins: 400000, prizeCoins: 7560),
    TreasureChestBox(level: 2, targetCoins: 2000000, prizeCoins: 37800),
    TreasureChestBox(level: 3, targetCoins: null, prizeCoins: null),
    TreasureChestBox(level: 4, targetCoins: null, prizeCoins: null),
    TreasureChestBox(level: 5, targetCoins: 12000000, prizeCoins: 226800),
  ];

  /// Home banner carousel (v1.7.0): generated art + titles overlaid
  /// in code. Tap goes to the Event tab.
  static const List<(String, String)> homeBanners = [
    ('assets/generated/banner_stars.webp', 'Hall of Stars'),
    ('assets/generated/banner_chest.webp', 'Treasure Chest Week'),
    ('assets/generated/banner_spin.webp', 'Lucky Spin'),
  ];

  /// Weekly sending podium comes before the logo, never as a final trophy.
  static const List<PopularBanner> popularBanners = [
    PopularBanner(
      'assets/generated/weekly_rooms.webp',
      'This Week Top Rooms',
      '',
      'weekly',
      '',
      false,
    ),
    PopularBanner(
      'assets/generated/banner_logo_wide.webp',
      'Apni Duniya',
      'Live Chat & Voice Room',
      'logo',
      '',
      false,
    ),
    PopularBanner(
      'assets/generated/mehwish_dec25.webp',
      'MEHWISH — Coin Seller',
      'Coin packages · 1 USD = 280 PKR',
      'coins',
      '',
      false,
    ),
    // Client 2026-12-29: Asia Official and PK Manager right after Coin Seller.
    PopularBanner(
      'assets/generated/banner_asia.webp',
      'Asia Faisal',
      'Asia Official · Play · Earn · Grow',
      'asia',
      '',
      false,
    ),
    PopularBanner(
      'assets/generated/banner_ali_pk.webp',
      'Mr. Ali — PK Manager',
      'Apni Duniya Live Chat & Voice Room',
      'pk',
      '',
      false,
    ),
    // Client JPEGs in ZIP order. v2.8.0 (client 2026-12-30): 3 duplicate
    // pictures deleted — second Weekly CP, second Room Activities
    // (room_lounge) and second Lucky Star (banner_stars). 30 -> 27 slides.
    // Recharge Activity variants kept: different titles (Top Supporters /
    // Top Spotter).
    PopularBanner.eventImage('lucky_star', 'Lucky Star', 'lucky_star'),
    PopularBanner.eventImage(
      'customized_gift_battle',
      'Customized Gift Battle',
      'customized_gift_battle',
    ),
    PopularBanner.eventImage('royal_glory', 'Royal Glory', 'royal_glory'),
    PopularBanner.eventImage('weekly_star', 'Weekly Star', 'weekly_star'),
    PopularBanner.eventImage('global_star', 'Global Star', 'global_star'),
    PopularBanner.eventImage('weekly_cp_wide', 'Weekly CP', 'weekly_cp'),
    PopularBanner.eventImage(
      'recharge_activity',
      'Top Supporters · Recharge Activity',
      'recharge_activity',
    ),
    PopularBanner.eventImage(
      'recharge_spotter',
      'Top Spotter · Recharge Activity',
      'recharge_activity',
    ),
    PopularBanner.eventImage('pk_battle', 'PK Battle', 'pk_battle'),
    PopularBanner.eventImage('premium_id', 'Premium ID', 'premium_id'),
    PopularBanner.eventImage('game_winner', 'Game Winner', 'game_winner'),
    PopularBanner.eventImage(
      'room_activities',
      'Room Activities',
      'room_activities',
    ),
    PopularBanner.eventImage('ramadan', 'Ramadan Mubarak', 'ramadan'),
    PopularBanner.eventImage('eid', 'Eid Celebration', 'eid'),
    PopularBanner.eventImage('christmas', 'Christmas', 'christmas'),
    PopularBanner.eventImage('diwali', 'Diwali', 'diwali'),
    PopularBanner.eventImage('new_year', 'Happy New Year 2027', 'new_year'),
    PopularBanner.eventImage(
      'world_festivals',
      'World Festivals',
      'world_festivals',
    ),
    PopularBanner.eventImage('room_party', 'Room Party', 'room_party'),
    PopularBanner.eventImage('room_star', 'Room Star', 'room_star'),
    PopularBanner(
      'assets/generated/banner_join_team.webp',
      'Join Our Team',
      'Manager, SA, Admin · Contact: Apni Duniya Official',
      'join',
      '',
      true,
    ),
    PopularBanner(
      'assets/generated/banner_chest.webp',
      'Treasure Chest Week',
      'Treasure gifts',
      'event',
      'chest',
      true,
    ),
  ];

  /// Room-cover art, one distinct cover per room (v1.7.0 QA fix,
  /// v1.7.2 rework): plain and framed variants are the SAME scene
  /// (verified by reading the files), so the old mapping gave only
  /// 3 distinct scenes for 6 rooms. v1.7.2 adds new scenes
  /// (gaming / lounge / night / bonfire, plus spare music2) and maps each
  /// seed room to its own scene, thematically matched; any other room
  /// falls back to a stable hash of its id. Music & Fun uses the
  /// bonfire scene — the music2 stage read as a near-duplicate of the
  /// framed music scene on screen, so it stays only as a pool spare.
  static const Map<String, String> _roomCovers = {
    '2001001': 'assets/generated/cover_music_framed.webp', // MEHWISH's Room
    '2001002': 'assets/generated/cover_chat_framed.webp', // Evening Hangout
    '2001003': 'assets/generated/cover_gaming.webp', // Gaming Lounge
    '2001004': 'assets/generated/cover_bonfire.webp', // Music & Fun
    '2001005': 'assets/generated/cover_lounge.webp', // Love & Poetry
    '2001006': 'assets/generated/cover_night.webp', // Late Night Talks
  };
  static const List<String> _roomCoverPool = [
    'assets/generated/cover_chat_framed.webp',
    'assets/generated/cover_music_framed.webp',
    'assets/generated/cover_music2.webp',
    'assets/generated/cover_bonfire.webp',
    'assets/generated/cover_gaming.webp',
    'assets/generated/cover_lounge.webp',
    'assets/generated/cover_night.webp',
  ];
  static String coverAssetForRoom(String roomId) {
    final fixed = _roomCovers[roomId];
    if (fixed != null) return fixed;
    var h = 0;
    for (final c in roomId.codeUnits) {
      h = (h * 31 + c) % 1000003;
    }
    return _roomCoverPool[h % _roomCoverPool.length];
  }

  /// In-room game entries. PLACEHOLDER ONLY — the user instructed that
  /// no games are to be built until the client names them. These entries
  /// are UI shells that say so; no game logic exists behind them.
  static const List<(String, IconData, String)> gameEntries = [
    ('Bomb Game', Icons.bolt, 'Pass the bomb before it explodes'),
    ('Dice', Icons.casino, 'Roll the dice with the room'),
    ('Lucky Number', Icons.confirmation_number, 'Pick a lucky number'),
    ('Rock Paper Scissors', Icons.front_hand, 'Mora PK — guess and win'),
  ];

  /// Room emoji panel (client 2026-12-30): ONLY the first Hoby
  /// category, 34 named emojis, exact labels and order from the
  /// client's Hoby screenshots. Other categories are dropped.
  /// Artwork: generated faces in assets/generated/emoji_*.webp.
  static const List<(String, String)> roomEmojis = [
    ('Welcome', 'assets/generated/emoji_fix_welcome.webp'),
    ('Toss coins', 'assets/generated/emoji_fix_toss_coins.webp'),
    ('Sing', 'assets/generated/emoji_fix_sing.webp'),
    ('Shy', 'assets/generated/emoji_shy.webp'),
    ('LOL', 'assets/generated/emoji_lol.webp'),
    ('Right Kiss', 'assets/generated/emoji_right_kiss.webp'),
    ('Left Kiss', 'assets/generated/emoji_left_kiss.webp'),
    ('Hug', 'assets/generated/emoji_hug.webp'),
    ('Frozen', 'assets/generated/emoji_frozen.webp'),
    ('Fear', 'assets/generated/emoji_fear.webp'),
    ('Doubt', 'assets/generated/emoji_doubt.webp'),
    ('Dance', 'assets/generated/emoji_fix_dance.webp'),
    ('Bye', 'assets/generated/emoji_fix_bye.webp'),
    ('Ask gift', 'assets/generated/emoji_fix_ask_gift.webp'),
    ('happy', 'assets/generated/emoji_happy.webp'),
    ('heart eyes', 'assets/generated/emoji_heart_eyes.webp'),
    ('Raise hand', 'assets/generated/emoji_raise_hand.webp'),
    ('crying', 'assets/generated/emoji_fix_crying.webp'),
    ('angry', 'assets/generated/emoji_angry.webp'),
    ('flushed', 'assets/generated/emoji_flushed.webp'),
    ('cool', 'assets/generated/emoji_cool.webp'),
    ('laughing', 'assets/generated/emoji_laughing.webp'),
    ('laughing tear', 'assets/generated/emoji_laughing_tear.webp'),
    ('vomiting', 'assets/generated/emoji_vomiting.webp'),
    ('sleeping', 'assets/generated/emoji_sleeping.webp'),
    ('blushing', 'assets/generated/emoji_blushing.webp'),
    ('silly', 'assets/generated/emoji_silly.webp'),
    ('nose steam', 'assets/generated/emoji_nose_steam.webp'),
    ('sad', 'assets/generated/emoji_sad.webp'),
    ('sad tear', 'assets/generated/emoji_sad_tear.webp'),
    ('shocked', 'assets/generated/emoji_shocked.webp'),
    ('meh', 'assets/generated/emoji_meh.webp'),
    ('cussing', 'assets/generated/emoji_cussing.webp'),
    ('angle', 'assets/generated/emoji_fix_angle.webp'),
    ('Love Eyes', 'assets/generated/love_0.webp'),
    ('Heart Hands', 'assets/generated/love_1.webp'),
    ('Wave', 'assets/generated/love_2.webp'),
    ('Kiss Right', 'assets/generated/love_3.webp'),
    ('Kiss Left', 'assets/generated/love_4.webp'),
    ('Adore', 'assets/generated/love_5.webp'),
    ('Hold Heart', 'assets/generated/love_6.webp'),
    ('Wink', 'assets/generated/love_7.webp'),
    ('Tears of Joy', 'assets/generated/love_8.webp'),
    ('Blown Kiss', 'assets/generated/love_9.webp'),
    ('Heart Touch', 'assets/generated/love_10.webp'),
    ('In Love', 'assets/generated/love_11.webp'),
    ('Pink Bow', 'assets/generated/love_12.webp'),
    ('Shades', 'assets/generated/love_13.webp'),
    ('Royal Right', 'assets/generated/love_14.webp'),
    ('Royal Left', 'assets/generated/love_27.webp'),
    ('Cuddle', 'assets/generated/love_15.webp'),
    ('Sweet Kiss', 'assets/generated/love_16.webp'),
    ('Together', 'assets/generated/love_17.webp'),
    ('Our Heart', 'assets/generated/love_18.webp'),
    ('Dance Beat', 'assets/generated/love_19.webp'),
    ('Headphones', 'assets/generated/love_20.webp'),
    ('Cap Dance', 'assets/generated/love_21.webp'),
    ('Pink Dance', 'assets/generated/love_22.webp'),
    ('Happy Dance', 'assets/generated/love_23.webp'),
    ('Cool Pose', 'assets/generated/love_24.webp'),
    ('Rose', 'assets/generated/love_25.webp'),
    ('Music', 'assets/generated/love_26.webp'),
  ];

  /// Gift quantity presets (client voice 2026-12-30). His two notes
  /// conflict: one lists 200, the other 300 — both are included
  /// pending his confirmation. The Hoby picture set (7/17/77/177/777)
  /// is NOT used; the client's voice governs.
  static const List<int> giftQuantities = [1, 5, 10, 50, 100, 200, 300, 500];

  /// Demo families (guilds). Built from the seeded users by AppState.
  static List<Family> demoFamilies(List<AppUser> users) => [
    Family(
      id: 'FAM-1',
      name: 'Dil Dosti Family',
      owner: users[0],
      members: [users[0], users[4], users[6]],
      monthlyContribution: 4820000,
      requiredCharmLevel: 3,
      requiredWealthLevel: 2,
    ),
    Family(
      id: 'FAM-2',
      name: 'Night Owls',
      owner: users[1],
      members: [users[1], users[2], users[5]],
      monthlyContribution: 2150000,
      requiredCharmLevel: 2,
      requiredWealthLevel: 1,
    ),
    Family(
      id: 'FAM-3',
      name: 'Music Lovers',
      owner: users[6],
      members: [users[6], users[3], users[7]],
      monthlyContribution: 1980000,
      requiredCharmLevel: 1,
      requiredWealthLevel: 1,
    ),
  ];

  /// Red packet preset amounts (demo values).
  static const List<int> redPacketAmounts = [100, 500, 1000, 5000];

  /// Rubies exchange (demo rates — client has not confirmed them):
  /// 100 coins = 10 rubies, 10 rubies = 90 coins (small fee, as a demo).
  static const int coinsPerRubyPack = 100;
  static const int rubiesPerPack = 10;
}

/// One day of the Weekly Sign-in (v1.9.0): either coins or a frame.
class SignInReward {
  final int coins;
  final String? frameName;
  final String? frameAsset;
  const SignInReward.coins(this.coins) : frameName = null, frameAsset = null;
  const SignInReward.frame(this.frameName, this.frameAsset) : coins = 0;
  bool get isFrame => frameName != null;
  String get label => isFrame ? frameName! : '$coins Coins';
}
