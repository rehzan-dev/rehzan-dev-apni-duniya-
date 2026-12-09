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
class HobyData {
  /// Nobility / Aristocracy — 5 levels, as in Hoby (giftable cards,
  /// renewal discount within 7 days of expiry, cards go to backpack).
  static const List<NobilityLevel> nobilityLevels = [
    NobilityLevel(level: 1, name: 'Bronze Noble', priceCoins: 2999, perks: ['Noble badge on profile', 'Special room entry effect', 'Noble card in backpack']),
    NobilityLevel(level: 2, name: 'Silver Noble', priceCoins: 5999, perks: ['Silver badge + frame', 'Room entry effect', 'Priority mic queue', 'Noble card in backpack']),
    NobilityLevel(level: 3, name: 'Gold Noble', priceCoins: 12999, perks: ['Gold badge + frame', 'Golden entry effect', 'Exclusive chat bubble', 'Noble card in backpack']),
    NobilityLevel(level: 4, name: 'Platinum Noble', priceCoins: 29999, perks: ['Platinum badge + frame', 'Platinum entry effect', 'Exclusive avatar frame', 'Noble card in backpack']),
    NobilityLevel(level: 5, name: 'Diamond Noble', priceCoins: 59999, perks: ['Diamond badge + frame', 'Diamond entry effect', 'Top rank on profiles', 'Noble card in backpack']),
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
        DailyTask(id: 't1', title: 'Sign in today', description: 'Open the app and claim your daily reward', rewardCoins: 100),
        DailyTask(id: 't2', title: 'Join a voice room', description: 'Spend 10 minutes in any voice room', rewardCoins: 200),
        DailyTask(id: 't3', title: 'Send a gift', description: 'Send any gift to a host', rewardCoins: 150),
        DailyTask(id: 't4', title: 'Post a Moment', description: 'Share a moment with your friends', rewardCoins: 150),
        DailyTask(id: 't5', title: 'Follow a host', description: 'Follow any host in a room', rewardCoins: 100),
        DailyTask(id: 't6', title: 'Chat in a room', description: 'Send 5 messages in a voice room', rewardCoins: 100),
      ];

  /// 7-day Daily Rewards sign-in amounts (demo values).
  /// Day 7 is the "surprise" — the biggest reward.
  static const List<int> signInRewards = [100, 150, 200, 250, 300, 500, 1000];

  /// Blind-box (gacha) collectibles. Rarity weights are demo values.
  static const List<BlindBoxItem> blindBoxItems = [
    BlindBoxItem(id: 'bb1', name: 'Lucky Rose', rarity: 'Common', icon: Icons.local_florist),
    BlindBoxItem(id: 'bb2', name: 'Sweet Heart', rarity: 'Common', icon: Icons.favorite),
    BlindBoxItem(id: 'bb3', name: 'Mini Teddy', rarity: 'Common', icon: Icons.toys),
    BlindBoxItem(id: 'bb4', name: 'Star Charm', rarity: 'Rare', icon: Icons.star),
    BlindBoxItem(id: 'bb5', name: 'Moon Light', rarity: 'Rare', icon: Icons.nightlight_round),
    BlindBoxItem(id: 'bb6', name: 'Golden Ring', rarity: 'Rare', icon: Icons.diamond),
    BlindBoxItem(id: 'bb7', name: 'Royal Crown', rarity: 'Epic', icon: Icons.workspace_premium),
    BlindBoxItem(id: 'bb8', name: 'Magic Castle', rarity: 'Epic', icon: Icons.castle),
    BlindBoxItem(id: 'bb9', name: 'Phoenix Wings', rarity: 'Legendary', icon: Icons.auto_awesome),
    BlindBoxItem(id: 'bb10', name: 'Dragon Pearl', rarity: 'Legendary', icon: Icons.flutter_dash),
  ];

  /// Blind-box open price (demo value).
  static const int blindBoxPrice = 500;

  /// Gift categories for the gift bottom sheet (Hoby-style tabs).
  /// Gift ids come from Seed.gifts.
  static const Map<String, List<String>> giftCategories = {
    'All': ['rose', 'heart', 'teddy', 'ring', 'perfume', 'car', 'crown', 'castle', 'rocket', 'yacht'],
    'Popular': ['rose', 'heart', 'teddy', 'ring'],
    'Luxury': ['car', 'crown', 'castle', 'rocket', 'yacht'],
    'Special': ['perfume', 'ring', 'heart'],
  };

  /// In-room game entries. PLACEHOLDER ONLY — the user instructed that
  /// no games are to be built until the client names them. These entries
  /// are UI shells that say so; no game logic exists behind them.
  static const List<(String, IconData, String)> gameEntries = [
    ('Bomb Game', Icons.bolt, 'Pass the bomb before it explodes'),
    ('Dice', Icons.casino, 'Roll the dice with the room'),
    ('Lucky Number', Icons.confirmation_number, 'Pick a lucky number'),
    ('Rock Paper Scissors', Icons.front_hand, 'Mora PK — guess and win'),
  ];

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
