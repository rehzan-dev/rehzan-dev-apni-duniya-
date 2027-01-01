import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Exact data extracted from the client's HTML demo (Demo-Inventory.md,
/// 2026-12-04). Where the demo and the client's official sheets disagree,
/// the official sheets win for money values; the demo wins for screens,
/// layout and feature structure.

// v2.1.0 — DEMO Gold Salary table DELETED (client point 27): it was
// Hoby's sheet (230,000 received coins -> $2.50). The ONLY salary
// source now is the official Apni Duniya sheet in lib/data/salary.dart
// (Level 1-20, targets 100k..38.2M PKR, host salary beside).

// ---------------------------------------------------------------------------
// Mall — CLIENT OFFICIAL catalog (2026-12-21 price sheets + voice notes).
// 6 categories x Normal/Premium/Super, prices in COINS exactly as the
// client's sheets show (image prices win over the text summary where
// they differed — see client-changes-2026-12-21/ANALYSIS.md).
// Frame 1,00,000/3,00,000/5,00,000 · Entry 1,00,000 / 3,00,000+5,00,000 /
// 10,00,000 · Entry Effect 10,000/25,000/50,000 · Message Card
// 10,000/25,000/50,000 · Profile Card 1,00,000/3,00,000/5,00,000 ·
// Mic Sound Wave 1,00,000/2,00,000/3,00,000 (text; no sheet sent).
// Artwork cropped from the client's own sheets. 7 days per item.
// ---------------------------------------------------------------------------
class MallItem {
  final String name;
  final IconData icon;
  final int price; // coins
  final String tier; // Normal | Premium | Super
  final String asset;
  const MallItem(this.name, this.icon, this.price, this.tier, this.asset);
}

class MallCategory {
  final String name;
  final IconData icon;
  final List<MallItem> items;
  const MallCategory(this.name, this.icon, this.items);
}

const mallCatalog = <MallCategory>[
  MallCategory('Frame', Icons.workspace_premium, [
    MallItem('Violet Crystal Frame', Icons.workspace_premium, 100000, 'Normal', 'assets/generated/mall2_frame_01.webp'),
    MallItem('Flame Pearl Frame', Icons.workspace_premium, 100000, 'Normal', 'assets/generated/mall2_frame_02.webp'),
    MallItem('Starlight Frame', Icons.workspace_premium, 100000, 'Normal', 'assets/generated/mall2_frame_03.webp'),
    MallItem('Rose Blossom Frame', Icons.workspace_premium, 100000, 'Normal', 'assets/generated/mall2_frame_04.webp'),
    MallItem('Pink Crown Frame', Icons.workspace_premium, 100000, 'Normal', 'assets/generated/mall2_frame_05.webp'),
    MallItem('Eagle Crown Frame', Icons.workspace_premium, 300000, 'Premium', 'assets/generated/mall2_frame_06.webp'),
    MallItem('Lion Crown Frame', Icons.workspace_premium, 300000, 'Premium', 'assets/generated/mall2_frame_07.webp'),
    MallItem('Royal Gold Frame', Icons.workspace_premium, 300000, 'Premium', 'assets/generated/mall2_frame_08.webp'),
    MallItem('Flame Lion Frame', Icons.workspace_premium, 300000, 'Premium', 'assets/generated/mall2_frame_09.webp'),
    MallItem('Radiant Wings Frame', Icons.workspace_premium, 500000, 'Super', 'assets/generated/mall2_frame_10.webp'),
    MallItem('Golden Wings Frame', Icons.workspace_premium, 500000, 'Super', 'assets/generated/mall2_frame_11.webp'),
    MallItem('Pink Royal Frame', Icons.workspace_premium, 500000, 'Super', 'assets/generated/mall2_frame_12.webp'),
    MallItem('Imperial Crown Frame', Icons.workspace_premium, 500000, 'Super', 'assets/generated/mall2_frame_13.webp'),
  ]),
  MallCategory('Entry', Icons.door_front_door, [
    MallItem('Cosmic Jet Entry', Icons.door_front_door, 100000, 'Normal', 'assets/generated/mall2_entry_01.webp'),
    MallItem('Golden Luxury Car', Icons.door_front_door, 100000, 'Normal', 'assets/generated/mall2_entry_02.webp'),
    MallItem('Pony Ride Entry', Icons.door_front_door, 100000, 'Normal', 'assets/generated/mall2_entry_03.webp'),
    MallItem('Golden Sports Car', Icons.door_front_door, 100000, 'Normal', 'assets/generated/mall2_entry_04.webp'),
    MallItem('Red Sports Car', Icons.door_front_door, 300000, 'Premium', 'assets/generated/mall2_entry_05.webp'),
    MallItem('Royal Bike Entry', Icons.door_front_door, 300000, 'Premium', 'assets/generated/mall2_entry_06.webp'),
    MallItem('Sky Helicopter', Icons.door_front_door, 500000, 'Premium', 'assets/generated/mall2_entry_07.webp'),
    MallItem('Crown Lion Entry', Icons.door_front_door, 500000, 'Premium', 'assets/generated/mall2_entry_08.webp'),
    MallItem('Midnight Supercar', Icons.door_front_door, 1000000, 'Super', 'assets/generated/mall2_entry_09.webp'),
    MallItem('Royal Yacht Entry', Icons.door_front_door, 1000000, 'Super', 'assets/generated/mall2_entry_10.webp'),
    MallItem('Fire Dragon Entry', Icons.door_front_door, 1000000, 'Super', 'assets/generated/mall2_entry_11.webp'),
    MallItem('Golden Phoenix Entry', Icons.door_front_door, 1000000, 'Super', 'assets/generated/mall2_entry_12.webp'),
  ]),
  MallCategory('Entry Effect', Icons.flight, [
    MallItem('Pink Heart Effect', Icons.flight, 10000, 'Normal', 'assets/generated/mall2_effect_01.webp'),
    MallItem('Blue Butterfly Effect', Icons.flight, 10000, 'Normal', 'assets/generated/mall2_effect_02.webp'),
    MallItem('Red Heart Effect', Icons.flight, 10000, 'Normal', 'assets/generated/mall2_effect_03.webp'),
    MallItem('Purple Heart Effect', Icons.flight, 10000, 'Normal', 'assets/generated/mall2_effect_04.webp'),
    MallItem('Black Crown Effect', Icons.flight, 25000, 'Premium', 'assets/generated/mall2_effect_05.webp'),
    MallItem('Pink Rose Effect', Icons.flight, 25000, 'Premium', 'assets/generated/mall2_effect_06.webp'),
    MallItem('Blue Crown Effect', Icons.flight, 25000, 'Premium', 'assets/generated/mall2_effect_07.webp'),
    MallItem('Purple Crown Effect', Icons.flight, 25000, 'Premium', 'assets/generated/mall2_effect_08.webp'),
    MallItem('Golden Crown Effect', Icons.flight, 50000, 'Super', 'assets/generated/mall2_effect_09.webp'),
    MallItem('Pink Wings Effect', Icons.flight, 50000, 'Super', 'assets/generated/mall2_effect_10.webp'),
    MallItem('Blue Wings Effect', Icons.flight, 50000, 'Super', 'assets/generated/mall2_effect_11.webp'),
    MallItem('Red Crown Effect', Icons.flight, 50000, 'Super', 'assets/generated/mall2_effect_12.webp'),
  ]),
  MallCategory('Message Card', Icons.chat_bubble, [
    MallItem('Gold Heart Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_01.webp'),
    MallItem('Pink Heart Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_02.webp'),
    MallItem('Blue Star Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_03.webp'),
    MallItem('Purple Butterfly Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_04.webp'),
    MallItem('Green Leaf Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_05.webp'),
    MallItem('Red Heart Card', Icons.chat_bubble, 10000, 'Normal', 'assets/generated/mall2_message_06.webp'),
    MallItem('Black Crown Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_07.webp'),
    MallItem('Pink Rose Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_08.webp'),
    MallItem('Blue Wings Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_09.webp'),
    MallItem('Purple Butterfly Premium Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_10.webp'),
    MallItem('Red Rose Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_11.webp'),
    MallItem('Green Star Card', Icons.chat_bubble, 25000, 'Premium', 'assets/generated/mall2_message_12.webp'),
    MallItem('Golden Crown Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_13.webp'),
    MallItem('Pink Wings Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_14.webp'),
    MallItem('Blue Diamond Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_15.webp'),
    MallItem('Purple Butterfly Super Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_16.webp'),
    MallItem('Red Crown Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_17.webp'),
    MallItem('Green Wings Card', Icons.chat_bubble, 50000, 'Super', 'assets/generated/mall2_message_18.webp'),
  ]),
  MallCategory('Profile Card', Icons.account_circle, [
    MallItem('Black Gold Profile', Icons.account_circle, 100000, 'Normal', 'assets/generated/mall2_profile_01.webp'),
    MallItem('Pink Rose Profile', Icons.account_circle, 100000, 'Normal', 'assets/generated/mall2_profile_02.webp'),
    MallItem('Blue Wings Profile', Icons.account_circle, 100000, 'Normal', 'assets/generated/mall2_profile_03.webp'),
    MallItem('Purple Crown Profile', Icons.account_circle, 100000, 'Normal', 'assets/generated/mall2_profile_04.webp'),
    MallItem('Black Gold Premium Profile', Icons.account_circle, 300000, 'Premium', 'assets/generated/mall2_profile_05.webp'),
    MallItem('Pink Rose Premium Profile', Icons.account_circle, 300000, 'Premium', 'assets/generated/mall2_profile_06.webp'),
    MallItem('Blue Wings Premium Profile', Icons.account_circle, 300000, 'Premium', 'assets/generated/mall2_profile_07.webp'),
    MallItem('Purple Crown Premium Profile', Icons.account_circle, 300000, 'Premium', 'assets/generated/mall2_profile_08.webp'),
    MallItem('Black Gold Super Profile', Icons.account_circle, 500000, 'Super', 'assets/generated/mall2_profile_09.webp'),
    MallItem('Pink Rose Super Profile', Icons.account_circle, 500000, 'Super', 'assets/generated/mall2_profile_10.webp'),
    MallItem('Blue Wings Super Profile', Icons.account_circle, 500000, 'Super', 'assets/generated/mall2_profile_11.webp'),
    MallItem('Purple Crown Super Profile', Icons.account_circle, 500000, 'Super', 'assets/generated/mall2_profile_12.webp'),
  ]),
  MallCategory('Mic Sound Wave', Icons.mic, [
    MallItem('Pink Heart Mic', Icons.mic, 100000, 'Normal', 'assets/generated/mall2_mic_01.webp'),
    MallItem('Blue Butterfly Mic', Icons.mic, 100000, 'Normal', 'assets/generated/mall2_mic_02.webp'),
    MallItem('Purple Crystal Mic', Icons.mic, 100000, 'Normal', 'assets/generated/mall2_mic_03.webp'),
    MallItem('Green Emerald Mic', Icons.mic, 100000, 'Normal', 'assets/generated/mall2_mic_04.webp'),
    MallItem('Golden Crown Mic', Icons.mic, 200000, 'Premium', 'assets/generated/mall2_mic_05.webp'),
    MallItem('Red Rose Mic', Icons.mic, 200000, 'Premium', 'assets/generated/mall2_mic_06.webp'),
    MallItem('Blue Diamond Mic', Icons.mic, 200000, 'Premium', 'assets/generated/mall2_mic_07.webp'),
    MallItem('Violet Butterfly Mic', Icons.mic, 200000, 'Premium', 'assets/generated/mall2_mic_08.webp'),
    MallItem('Imperial Wings Mic', Icons.mic, 300000, 'Super', 'assets/generated/mall2_mic_09.webp'),
    MallItem('Phoenix Flame Mic', Icons.mic, 300000, 'Super', 'assets/generated/mall2_mic_10.webp'),
    MallItem('Celestial Dragon Mic', Icons.mic, 300000, 'Super', 'assets/generated/mall2_mic_11.webp'),
    MallItem('Supreme Crown Mic', Icons.mic, 300000, 'Super', 'assets/generated/mall2_mic_12.webp'),
  ]),
];

// ---------------------------------------------------------------------------
// Honor (demo §6.3) — 15 achievement badges + 4 identity badges.
// The demo uses glossy JPEG artwork; the app renders glossy icon medallions
// (client rule: no emojis anywhere).
// ---------------------------------------------------------------------------
class HonorBadge {
  final String name;
  final IconData icon;
  final List<Color> colors;
  final String asset; // v1.9.0 premium shield art
  const HonorBadge(this.name, this.icon, this.colors, [this.asset = '']);
}

const honorBadges = <HonorBadge>[
  HonorBadge('CP Badge', Icons.favorite, [Color(0xFF8E24AA), Color(0xFF5E35B1)], 'assets/generated/badge_05.webp'),
  HonorBadge('Weekly Star', Icons.star, [Color(0xFFFFB300), Color(0xFFFB8C00)], 'assets/generated/badge_01.webp'),
  HonorBadge('Purchasing King', Icons.workspace_premium, [Color(0xFFFFD54F), Color(0xFFFF8F00)], 'assets/generated/badge_02.webp'),
  HonorBadge('Sender Star', Icons.mail, [Color(0xFFFFB300), Color(0xFFF57F17)], 'assets/generated/badge_04.webp'),
  HonorBadge('Event Champion', Icons.emoji_events, [Color(0xFFFFC107), Color(0xFFFF6F00)], 'assets/generated/badge_07.webp'),
  HonorBadge('Weekly Event Star', Icons.celebration, [Color(0xFF42A5F5), Color(0xFF1E88E5)], 'assets/generated/badge_11.webp'),
  HonorBadge('VIP Star', Icons.diamond, [Color(0xFF7E57C2), Color(0xFF512DA8)], 'assets/generated/badge_16.webp'),
  HonorBadge('Gift King', Icons.card_giftcard, [Color(0xFFE53935), Color(0xFFB71C1C)], 'assets/generated/badge_04.webp'),
  HonorBadge('Top Supporter', Icons.handshake, [Color(0xFFFFB300), Color(0xFFEF6C00)], 'assets/generated/badge_14.webp'),
  HonorBadge('Family Star', Icons.family_restroom, [Color(0xFFEC407A), Color(0xFFAD1457)], 'assets/generated/badge_12.webp'),
  HonorBadge('Agency Star', Icons.shield, [Color(0xFF42A5F5), Color(0xFF1565C0)], 'assets/generated/badge_15.webp'),
  HonorBadge('Host Star', Icons.mic, [Color(0xFFFFB300), Color(0xFFFF8F00)], 'assets/generated/badge_03.webp'),
  HonorBadge('Recharge King', Icons.phone_android, [Color(0xFF66BB6A), Color(0xFF2E7D32)], 'assets/generated/badge_06.webp'),
  HonorBadge('Global Star', Icons.public, [Color(0xFF29B6F6), Color(0xFF0277BD)], 'assets/generated/badge_09.webp'),
  HonorBadge('Room Legend', Icons.workspace_premium, [Color(0xFFE53935), Color(0xFF8E0000)], 'assets/generated/badge_08.webp'),
];

const identityBadges = <HonorBadge>[
  HonorBadge('HOST', Icons.mic, [Color(0xFF7B1FA2), Color(0xFF4A148C)], 'assets/generated/badge_03.webp'),
  HonorBadge('AGENCY', Icons.apartment, [Color(0xFF7B1FA2), Color(0xFF4A148C)], 'assets/generated/badge_12.webp'),
  HonorBadge('OFFICIAL', Icons.verified_user, [Color(0xFF7B1FA2), Color(0xFF4A148C)], 'assets/generated/badge_15.webp'),
  HonorBadge('COIN SELLER', Icons.monetization_on, [Color(0xFF7B1FA2), Color(0xFF4A148C)], 'assets/generated/badge_06.webp'),
];

// ---------------------------------------------------------------------------
// Level system (demo §6.6) — Wealth & Charm share the same band table.
// ---------------------------------------------------------------------------
const levelBands = <(String, int)>[
  ('1-10', 10), ('11-20', 20), ('21-30', 30), ('31-40', 40), ('41-50', 50),
  ('51-60', 60), ('61-70', 70), ('71-80', 80), ('81-90', 90), ('91-100', 100),
];

// ---------------------------------------------------------------------------
// Message Center (demo §5) — 9 categories, 15 messages.
// ---------------------------------------------------------------------------
class CenterMessage {
  final String category;
  final String sender;
  final String title;
  final String body;
  final String time;
  bool read;
  CenterMessage(this.category, this.sender, this.title, this.body, this.time, {this.read = false});
}

const messageCategories = ['All', 'Friends', 'System', 'App', 'Coins', 'Target', 'Events', 'Games', 'Level Up'];

// v2.1.0 — fake seeded messages removed (client point 10): no invented
// coin/reward/target messages presented as real. Real messages come
// from AppState.inboxMessages (official / messageCenter / system
// threads); this legacy seed keeps only generic announcements until
// wave 2 deletes the categories page.
List<CenterMessage> seedCenterMessages() => [
      CenterMessage('System', 'System Notification', 'Welcome to Apni Duniya', 'Welcome! Explore rooms, chat with friends, join events and enjoy your community.', 'Today'),
      CenterMessage('System', 'System Notification', 'Account security reminder', 'Keep your account safe. Never share your password or verification code with anyone.', 'Today'),
    ];

IconData centerCategoryIcon(String c) => switch (c) {
      'Friends' => Icons.chat_bubble_outline,
      'System' => Icons.settings,
      'App' => Icons.phone_android,
      'Coins' => Icons.monetization_on,
      'Target' => Icons.track_changes,
      'Events' => Icons.celebration,
      'Games' => Icons.sports_esports,
      'Level Up' => Icons.emoji_events,
      _ => Icons.mail,
    };

// ---------------------------------------------------------------------------
// Events (demo §4) — 13 event detail pages on one template.
// ---------------------------------------------------------------------------
class EventDef {
  final String key;
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final String theme; // gold | pink | battle | royal
  final List<String> tabs;
  final String description;
  final String rankingHeading;
  const EventDef(this.key, this.tag, this.title, this.subtitle, this.icon, this.theme, this.tabs, this.description, this.rankingHeading);

  // Light pastel banner gradients only (v1.3.0 restyle — no dark banners).
  List<Color> get themeColors => switch (theme) {
        'pink' => const [Color(0xFFF8BBD0), Color(0xFFF48FB1)],
        'battle' => const [Color(0xFFDCEEFF), Color(0xFF9ED2F5)],
        'royal' => const [Color(0xFFEDE1FA), Color(0xFFD5B8F5)],
        _ => const [Color(0xFFFFF2DF), Color(0xFFF6D58A)],
      };
}

const eventCatalog = <EventDef>[
  EventDef('global_star', 'Worldwide Ranking', 'GLOBAL STAR', 'Shine on the world stage', Icons.emoji_events, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'Global Star celebrates the highest-ranked users across the community. A live global ranking shows profile photos, positions and scores.', 'Worldwide Top Ranking'),
  EventDef('weekly_cp', 'Couple Champions', 'WEEKLY CP', 'Two hearts - One winning team', Icons.favorite, 'pink', ['Ranking', 'Tasks', 'Rewards'], 'Weekly CP celebrates two-person couples. The leaderboard shows both partners together.', 'Couple Champions Ranking'),
  EventDef('recharge_activity', 'Top Supporters', 'RECHARGE ACTIVITY', 'Top recharge leaderboard', Icons.monetization_on, 'gold', ['Ranking', 'My Recharge', 'Rewards'], 'A leaderboard for top recharge activity, with user photos, ranks and totals.', 'Top Recharge Ranking'),
  EventDef('pk_battle', 'Battle Arena', 'PK BATTLE', 'Fight for the PK King title', Icons.sports_martial_arts, 'battle', ['Ranking', 'Tasks', 'Rewards'], 'PK Battle ranks players by battle performance. The top performer receives the PK King title.', 'PK King Ranking'),
  EventDef('premium_id', 'Exclusive Membership', 'PREMIUM ID', 'Discover premium privileges', Icons.workspace_premium, 'royal', ['Ranking', 'Tasks', 'Rewards'], 'A showcase for premium membership, benefits and featured premium profiles.', 'Premium Privileges'),
  EventDef('lucky_star', 'Shining Winner', 'LUCKY STAR', 'Your lucky moment starts here', Icons.star, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'A weekly lucky winner feature with a clean golden star design.', 'Lucky Star Ranking'),
  EventDef('weekly_star', 'Weekly Champions', 'WEEKLY STAR', 'Top stars of the week', Icons.auto_awesome, 'gold', ['Ranking', 'Tasks', 'Rewards'], "A weekly ranking for the community's most popular stars.", 'Weekly Star Ranking'),
  EventDef('game_winner', 'Gaming Competition', 'GAME WINNER', 'Play smart - Win the match', Icons.sports_esports, 'battle', ['Ranking', 'Tasks', 'Rewards'], "Players compete in games. The winner's profile, score and winning position are displayed.", 'Worldwide Top Ranking'),
  EventDef('eid', 'Festival Event', 'EID CELEBRATION', 'Celebrate together', Icons.nightlight_round, 'pink', ['Ranking', 'Tasks', 'Rewards'], 'A festival space for Eid celebrations, with artwork selected for the relevant country and occasion.', 'Worldwide Top Ranking'),
  EventDef('christmas', 'Festival Event', 'CHRISTMAS', 'Celebrate the festive season', Icons.card_giftcard, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'A Christmas celebration with seasonal artwork and community activities.', 'Worldwide Top Ranking'),
  EventDef('diwali', 'Festival Event', 'DIWALI', 'Festival of Lights', Icons.lightbulb, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'A Festival of Lights celebration with suitable festive artwork.', 'Worldwide Top Ranking'),
  EventDef('world_festivals', 'Festival Events', 'WORLD FESTIVALS', 'Celebrations around the world', Icons.celebration, 'pink', ['Ranking', 'Tasks', 'Rewards'], 'A flexible festival collection for different countries and communities.', 'Worldwide Top Ranking'),
  EventDef('room_activities', 'Community Rooms', 'ROOM ACTIVITIES', 'Explore room events', Icons.mic, 'battle', ['Ranking', 'Tasks', 'Rewards'], 'Community room events and activities.', 'Worldwide Top Ranking'),
  // v1.8.0 — banners from the client's HTML demo (no prices/dates: the
  // client supplied titles only).
  EventDef('customized_gift_battle', 'Gift Competition', 'CUSTOMIZED GIFT BATTLE', 'Battle with custom gifts', Icons.emoji_events, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'Customized Gift Battle is a gift competition between rooms. Send custom gifts to climb the ranking.', 'Gift Battle Ranking'),
  EventDef('royal_glory', 'Honor & Glory', 'ROYAL GLORY', 'Honor and glory leaderboard', Icons.auto_awesome, 'royal', ['Ranking', 'Tasks', 'Rewards'], 'Royal Glory celebrates honor and glory — the most prestigious ranking in the community.', 'Royal Glory Ranking'),
  EventDef('room_party', 'Live Room Event', 'ROOM PARTY', 'Join the room party', Icons.celebration, 'pink', ['Ranking', 'Tasks', 'Rewards'], 'Room Party brings live room activities, music and games to the whole community.', 'Room Party Ranking'),
  EventDef('room_star', 'Featured Rooms', 'ROOM STAR', 'Featured room stars', Icons.star, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'Room Star features the most popular rooms and their hosts.', 'Room Star Ranking'),
EventDef('ramadan', 'Festival Event', 'RAMADAN MUBARAK', 'Blessed month of Ramadan', Icons.nightlight_round, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'A Ramadan celebration space with its own golden lantern gift, activities and rewards for the community.', 'Worldwide Top Ranking'),
EventDef('new_year', 'Festival Event', 'HAPPY NEW YEAR', 'Celebrate the new year together', Icons.celebration, 'gold', ['Ranking', 'Tasks', 'Rewards'], 'A New Year celebration space with its own golden fireworks gift, activities and rewards for the community.', 'Worldwide Top Ranking'),
EventDef('hall','Featured Events','Hall of Stars','Top stars of the week', Icons.star,'gold',['Ranking','Tasks','Rewards'],'','Hall of Stars'),
EventDef('chest','Featured Events','Treasure Chest Week','Treasure gifts', Icons.star,'gold',['Ranking','Tasks','Rewards'],'','Treasure Chest Week'),
EventDef('spin','Featured Events','Lucky Spin','Lucky gifts', Icons.star,'gold',['Ranking','Tasks','Rewards'],'','Lucky Spin'),
];

/// Shared event ranking sample (demo §4.2.1 — same list on every event).
const eventRanking = <(String, String)>[
  ('Sherish', '999.9K'), ('MEHWISH', '865.4K'), ('Ayesha', '742.8K'),
  ('Noor', '628.5K'), ('Zara', '517.2K'), ('Hania', '408.6K'), ('Mina', '326.1K'),
];

List<String> eventTasks(EventDef e) => switch (e.key) {
      'pk_battle' => ['Join a PK battle', 'Complete one battle round', 'Support your team'],
      'weekly_cp' => ['Pair with your partner', 'Send couple support', 'Complete daily couple task'],
      _ => ['Visit the event page', 'Join the event', 'Check the leaderboard'],
    };

// ---------------------------------------------------------------------------
// Room lists (demo §2) — covers are pravatar photo numbers, exactly as the
// client's demo uses them.
// ---------------------------------------------------------------------------
class DemoRoom {
  final String name;
  final int visitors;
  final int img;
  const DemoRoom(this.name, this.visitors, this.img);
  String get coverUrl => 'https://i.pravatar.cc/500?img=$img';
}

const hotRooms = <DemoRoom>[
  DemoRoom('Friendship Room', 340, 12), DemoRoom('Love Friends', 300, 32),
  DemoRoom('Entertainment', 200, 45), DemoRoom('Pakistan Friends', 100, 25),
  DemoRoom('Music Lovers', 80, 15), DemoRoom('Sweet Friends', 65, 51),
  DemoRoom('Royal Family', 50, 22), DemoRoom('Fun And Masti', 35, 44),
];

const newRooms = <DemoRoom>[
  DemoRoom('Love Is Life', 340, 12), DemoRoom('Friends Club', 300, 32),
  DemoRoom('Apni Mehfil', 200, 45), DemoRoom('Royal Family', 180, 25),
  DemoRoom('Music World', 120, 15), DemoRoom('Sweet Friends', 100, 51),
  DemoRoom('New Friends', 75, 22), DemoRoom('Happy World', 50, 44),
];

const countryRooms = <String, (String, List<DemoRoom>)>{
  'Pakistan': ('PK', [DemoRoom('Pakistan Friends', 950, 12), DemoRoom('Lahore Royal Room', 750, 32), DemoRoom('Karachi Friends', 550, 45), DemoRoom('Islamabad Club', 300, 25), DemoRoom('Sweet Pakistan', 150, 15)]),
  'India': ('IN', [DemoRoom('India Friendship', 850, 22), DemoRoom('Mumbai Club', 650, 36), DemoRoom('Delhi Friends', 450, 44), DemoRoom('Indian Music', 250, 51)]),
  'Myanmar': ('MM', [DemoRoom('Myanmar Friends', 700, 11), DemoRoom('Yangon Club', 500, 28), DemoRoom('Myanmar Love', 350, 38), DemoRoom('Sweet Friends', 180, 48)]),
  'Cambodia': ('KH', [DemoRoom('Cambodia Friends', 600, 14), DemoRoom('Phnom Penh Club', 420, 24), DemoRoom('Cambodia Love', 280, 34), DemoRoom('Happy Friends', 120, 54)]),
  'France': ('FR', [DemoRoom('France Friends', 500, 16), DemoRoom('Paris Club', 350, 26), DemoRoom('France Music', 200, 46)]),
  'Bangladesh': ('BD', [DemoRoom('Bangladesh Friends', 400, 18), DemoRoom('Dhaka Club', 250, 29), DemoRoom('Sweet Bangladesh', 150, 39)]),
  'Nepal': ('NP', [DemoRoom('Nepal Friends', 300, 19), DemoRoom('Kathmandu Club', 200, 49), DemoRoom('Nepal Love', 100, 59)]),
};

// ---------------------------------------------------------------------------
// Agency demo data (demo §6.9) — members, hosts, living records.
// ---------------------------------------------------------------------------
class AgencyMember {
  final String name;
  final String id;
  final String gender; // F / M
  final int wealth;
  final int charm;
  final bool isOwner;
  bool isAdmin;
  AgencyMember(this.name, this.id, this.gender, this.wealth, this.charm, {this.isOwner = false, this.isAdmin = false});
}

List<AgencyMember> seedAgencyMembers() => [
      AgencyMember('Alone', '232344', 'F', 29, 28, isOwner: true),
      AgencyMember('Mehwis', '1224850', 'F', 24, 27),
      AgencyMember('na a na', '1215607', 'M', 25, 23),
      AgencyMember('HAMXA', '9264311', 'F', 15, 23),
      AgencyMember('jutt sahb', '1226879', 'M', 23, 23),
      AgencyMember('ZiddiMano', '1145369', 'F', 15, 20),
    ];

class LivingRow {
  final String date;
  final String coins;
  final String duration;
  const LivingRow(this.date, this.coins, this.duration);
}

const agencyDailySummary = <LivingRow>[
  LivingRow('2026-11-14', '485.6K', '79.7h'),
  LivingRow('2026-11-13', '601.7K', '74.0h'),
  LivingRow('2026-11-12', '272.7K', '53.1h'),
  LivingRow('2026-11-11', '286.7K', '206.9h'),
  LivingRow('2026-11-10', '72.5K', '16.8h'),
];

const hostLivingRecord = <LivingRow>[
  LivingRow('2026-11-13', '601.7K', '4.75h'),
  LivingRow('2026-11-12', '272.7K', '4.37h'),
  LivingRow('2026-11-11', '286.7K', '8.68h'),
  LivingRow('2026-11-10', '72.5K', '4.30h'),
  LivingRow('2026-11-09', '321.9K', '3.88h'),
  LivingRow('2026-11-08', '251', '0.23h'),
  LivingRow('2026-11-07', '1.9K', '13.42h'),
  LivingRow('2026-11-06', '32.6K', '7.22h'),
  LivingRow('2026-11-05', '8K', '2.52h'),
  LivingRow('2026-11-04', '18K', '6.18h'),
];

/// Room effect toggles (demo §3.7.3).
const effectNames = <(String, String)>[
  ('Entry Effect', 'Room entry animation'),
  ('Gift Effect', 'Gift animation effects'),
  ('Sound Effect', 'Effect sounds'),
  ('Gift Message', 'Gift message display'),
  ('Noise Reduction', 'Reduce background noise'),
  ('Lucky Bag Effects', 'Lucky bag animations'),
  ('PK Effects', 'PK battle visual effects'),
  ('Lucky Play Effects', 'Lucky Play banners at the top of the room'),
];

Color avatarColor(String seed) {
  const palette = [AppColors.pink, AppColors.royalBlue, AppColors.purple, Color(0xFF7B3FC4), Color(0xFF0277BD), AppColors.hotPink];
  return palette[seed.hashCode.abs() % palette.length];
}

/// Room background presets (Room Settings → Room Background).
/// Room backgrounds — LIGHT pastel pairs only (client's demo theme).
/// Dark "night" backgrounds were removed in the v1.3.0 restyle.
/// Room background themes — Hoby tints (v1.6.0 restyle): light tints of
/// Hoby's red-pink, violet, gold and blue so dark text stays readable.
const roomBackgrounds = <(String, List<Color>)>[
  ('Hoby Rose', [Color(0xFFFFF0F3), Color(0xFFFFE3E8)]),
  ('Violet Haze', [Color(0xFFF1EBFF), Color(0xFFEADDFF)]),
  ('Golden Hour', [Color(0xFFFFF8E1), Color(0xFFFFDE2F)]),
  ('Ocean Blue', [Color(0xFFEAF6FF), Color(0xFFBFE3FF)]),
  ('Mint Fresh', [Color(0xFFEAFBF3), Color(0xFFC8F0DA)]),
  ('Sunset Rose', [Color(0xFFFFF0EA), Color(0xFFFFC9B8)]),
  ('Ocean Pearl', [Color(0xFFEAF7FF), Color(0xFFCDEBFF)]),
  ('Lilac Night', [Color(0xFFF4ECFF), Color(0xFFE2D2FF)]),
  ('Honey Gold', [Color(0xFFFFF7DC), Color(0xFFFFDE2F)]),
  ('Snow White', [Color(0xFFFFFFFF), Color(0xFFF6F7F8)]),
  ('Moonlit Lake', [Color(0xFFE6F3FF), Color(0xFFBFD8FF)]),
  ('Rose Palace', [Color(0xFFFFEAF3), Color(0xFFE6CDFB)]),
  ('Crescent Courtyard', [Color(0xFFE1F5F3), Color(0xFFB9E6DA)]),
];

/// A shared mapping keeps the room, settings and theme preview consistent.
String? roomBackgroundAsset(int index) => switch (index) {
  0 => 'assets/generated/room_bg_pink.webp',
  10 => 'assets/generated/room_bg_moonlit_lake.webp',
  11 => 'assets/generated/room_bg_rose_palace.webp',
  12 => 'assets/generated/room_bg_crescent_courtyard.webp',
  _ => null,
};
