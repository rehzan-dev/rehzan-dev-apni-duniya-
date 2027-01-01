// Core data models for Apni Duniya.
// These mirror the backend collections (users, rooms, gifts, ledger, ...)
// defined in the App Structure document, so the local data layer can be
// swapped for the live API without changing the screens.
import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

class AppUser {
  final String id; // unique numeric-style user ID shown in app
  String name;
  String avatarSeed; // placeholder avatar key until real photos are uploaded
  String countryCode;
  String countryName;
  int level;
  int? sentCoins; // Absent until a verified sending total is available.
  int points;
  int wealthLevel;
  int charmLevel;
  int vipLevel; // 0 = none
  bool isHost;
  bool isAgencyOwner;
  bool isCoinSeller;
  bool isOfficial; // v2.1.0 — Official role tag source
  bool verified;
  String gender; // v2.1.0 — 'Male' / 'Female' / '' (unknown)
  List<String> tags; // v2.1.0 — honor/role tags shown on friend rows
  String? familyName;
  String? agencyId;
  int following;
  int followers;
  String agencyName; // agency the user joined, or '—' when none
  Uint8List? photoBytes; // v1.9.0 — DP picked by the user (gallery)

  AppUser({
    required this.id,
    required this.name,
    this.avatarSeed = '',
    this.countryCode = 'PK',
    this.countryName = 'Pakistan',
    this.level = 1,
    this.points = 0,
    this.sentCoins,
    this.wealthLevel = 0,
    this.charmLevel = 0,
    this.vipLevel = 0,
    this.isHost = false,
    this.isAgencyOwner = false,
    this.isCoinSeller = false,
    this.isOfficial = false,
    this.verified = false,
    this.gender = '',
    List<String>? tags,
    this.familyName,
    this.agencyId,
    this.following = 0,
    this.followers = 0,
    this.agencyName = '—',
    this.photoBytes,
  }) : tags = tags ?? <String>[];

  /// v2.1.0 — Sending level = Wealth level, Receiving = Charm level
  /// (client naming). Single source of truth stays wealth/charm.
  int get sendingLevel => wealthLevel;
  set sendingLevel(int v) => wealthLevel = v;
  int get receivingLevel => charmLevel;
  set receivingLevel(int v) => charmLevel = v;
}

enum SeatState { empty, locked, occupied }

class MicSeat {
  final int index;
  SeatState state = SeatState.empty;
  AppUser? user;
  bool muted = false;
  bool speaking = false;
  MicSeat(this.index);
}

class Room {
  final String id;
  String name;
  String coverSeed;
  AppUser owner;
  String category; // Music, Chat, Games, Love
  String countryName;
  int online;
  int seatCount;
  final hiddenSeats = <int>{};
  bool isPrivate;
  String announcement;
  int level; // room level (demo)
  int totalCoins; // room total coins (demo)
  Uint8List? photoBytes; // v1.9.0 — room DP picked by the owner

  Room({
    required this.id,
    required this.name,
    this.coverSeed = '',
    required this.owner,
    this.category = 'Chat',
    this.countryName = 'Pakistan',
    this.online = 0,
    this.seatCount = 20,
    this.isPrivate = false,
    this.announcement =
        'Welcome to Apni Duniya. Please obey the platform rules.',
    this.level = 14,
    this.totalCoins = 0,
  });
}

class Gift {
  final String id;
  final String name;
  final int coinPrice;
  final bool hasFullAnimation;
  final String?
  imageAsset; // assets/generated/<file>.webp, null = GlossyIcon fallback
  final bool isPremium; // shows a gold 'Star' badge in the gift panel
  const Gift(
    this.id,
    this.name,
    this.coinPrice,
    this.hasFullAnimation, {
    this.imageAsset,
    this.isPremium = false,
  });
}

/// One Room Rewards tier: a weekly coin-spend target and its reward.
/// v1.7.0 (client meeting 2026-12-10): tiers are 5M / 10M / 15M / 30M /
/// 60M. ONLY the 5M tier has a confirmed percentage: 10% (reward
/// 500,000 coins). All other tiers have a null confirmed percent —
/// "Pending confirmation" — and cannot be claimed. Do NOT invent
/// percentages for them. NOTE: this replaces the earlier KolaParty
/// tiers (2M/7M/20M/40M/60M, client-confirmed 2026-12-08); the
/// meeting also mentions a "2 million target" (v3 8:40) and Hoby
/// chest Lv1 400K / Lv2 2M / Lv5 12M, so the client must confirm
/// the tier mapping. Each level keeps its own chest colour
/// (Lv1 green, Lv2 blue, Lv3 pink, Lv4 purple, Lv5 red/gold).
class RoomRewardTier {
  final int level;
  final int targetCoins;
  final double? confirmedRewardPercent; // null = pending confirmation
  final LinearGradient chestGradient;
  const RoomRewardTier({
    required this.level,
    required this.targetCoins,
    required this.confirmedRewardPercent,
    required this.chestGradient,
  });

  /// Reward coins for this tier at the confirmed percentage, or null
  /// when the percentage is still pending confirmation.
  int? get confirmedRewardCoins => confirmedRewardPercent == null
      ? null
      : (targetCoins * confirmedRewardPercent! / 100).round();
}

/// One treasure-chest box on the Room Rewards screen (Hoby chest).
/// Targets/prizes as shown in client meeting 2026-12-10 — to confirm
/// with client. Lv3/Lv4 targets were not shown in the videos.
class TreasureChestBox {
  final int level;
  final int? targetCoins; // null = target to be confirmed
  final int? prizeCoins; // coin prize only; Hoby VIP-day items not implemented
  const TreasureChestBox({
    required this.level,
    required this.targetCoins,
    required this.prizeCoins,
  });
}

/// One reward won by opening a treasure chest, held in My Pocket
/// until the user sends it to someone as a gift.
class PocketReward {
  final String label;
  final int coins;
  final DateTime time;
  const PocketReward({
    required this.label,
    required this.coins,
    required this.time,
  });

  String encode() =>
      '${label.replaceAll('|', ' ')}|$coins|${time.toIso8601String()}';
  static PocketReward? decode(String s) {
    final p = s.split('|');
    if (p.length != 3) return null;
    final coins = int.tryParse(p[1]);
    final time = DateTime.tryParse(p[2]);
    if (coins == null || time == null) return null;
    return PocketReward(label: p[0], coins: coins, time: time);
  }
}

/// One claimed Room Reward (this week). The room name is stored with
/// the claim so history stays readable even if room data changes.
class RoomRewardClaim {
  final String roomId;
  final String roomName;
  final int level;
  final double percent;
  final int coins;
  final DateTime time;
  const RoomRewardClaim({
    required this.roomId,
    required this.roomName,
    required this.level,
    required this.percent,
    required this.coins,
    required this.time,
  });

  String encode() =>
      '$roomId|${roomName.replaceAll('|', ' ')}|$level|$percent|$coins|${time.toIso8601String()}';

  static RoomRewardClaim? decode(String s) {
    final p = s.split('|');
    if (p.length != 6) return null;
    final level = int.tryParse(p[2]);
    final percent = double.tryParse(p[3]);
    final coins = int.tryParse(p[4]);
    final time = DateTime.tryParse(p[5]);
    if (level == null || percent == null || coins == null || time == null) {
      return null;
    }
    return RoomRewardClaim(
      roomId: p[0],
      roomName: p[1],
      level: level,
      percent: percent,
      coins: coins,
      time: time,
    );
  }
}

/// v2.1.0 — rechargePending records a recharge attempt whose payment
/// account is not connected yet (NO coins are credited for it).
/// Exchange/purchase/reward entries power the real Transaction /
/// Exchange History. Old values kept for existing screens.
enum LedgerType {
  recharge,
  rechargePending,
  exchangeCoinsToDiamonds,
  exchangeDiamondsToCoins,
  giftSent,
  giftReceived,
  purchase,
  reward,
  withdrawal,
  bonus,
  adjustment,
}

class LedgerEntry {
  final String id;
  final LedgerType type;
  final int coinsDelta;
  final int diamondsDelta;
  final int rubiesDelta;
  final String note;
  final DateTime time;
  LedgerEntry({
    required this.id,
    required this.type,
    this.coinsDelta = 0,
    this.diamondsDelta = 0,
    this.rubiesDelta = 0,
    required this.note,
    required this.time,
  });

  /// Signed amount in [currency] (the non-zero delta of this entry).
  int get amount => coinsDelta != 0
      ? coinsDelta
      : (diamondsDelta != 0 ? diamondsDelta : rubiesDelta);

  /// 'coins' | 'diamonds' | 'rubies' — currency of [amount].
  String get currency =>
      coinsDelta != 0 ? 'coins' : (diamondsDelta != 0 ? 'diamonds' : 'rubies');

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'coinsDelta': coinsDelta,
    'diamondsDelta': diamondsDelta,
    'rubiesDelta': rubiesDelta,
    'note': note,
    'time': time.toIso8601String(),
  };

  factory LedgerEntry.fromJson(Map<String, dynamic> j) => LedgerEntry(
    id: j['id'] as String? ?? '',
    type: LedgerType.values.firstWhere(
      (t) => t.name == j['type'],
      orElse: () => LedgerType.adjustment,
    ),
    coinsDelta: (j['coinsDelta'] as num?)?.toInt() ?? 0,
    diamondsDelta: (j['diamondsDelta'] as num?)?.toInt() ?? 0,
    rubiesDelta: (j['rubiesDelta'] as num?)?.toInt() ?? 0,
    note: j['note'] as String? ?? '',
    time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
  );
}

class RoomChatMessage {
  final AppUser sender;
  final String text;
  final DateTime time;
  final bool isSystem;
  final bool isGift;
  final String? giftAsset;
  final bool isWelcome;

  /// v2.8.0 — picture sent from the gallery in room chat (local bytes).
  final Uint8List? imageBytes;

  /// v2.8.0 — named room emoji (label + generated face artwork).
  final String? emojiLabel;
  final String? emojiAsset;
  RoomChatMessage(
    this.sender,
    this.text, {
    this.isSystem = false,
    this.isGift = false,
    this.giftAsset,
    this.isWelcome = false,
    this.imageBytes,
    this.emojiLabel,
    this.emojiAsset,
  }) : time = DateTime.now();
}

/// Nobility / Aristocracy VIP level (Hoby-style, 5 levels). Prices are
/// DEMO values — the client has not confirmed final VIP prices.
class NobilityLevel {
  final int level;
  final String name;
  final int priceCoins;
  final List<String> perks;
  const NobilityLevel({
    required this.level,
    required this.name,
    required this.priceCoins,
    required this.perks,
  });
}

/// A Family (guild). Join rules, monthly contribution and ranks follow
/// the Hoby structure; all values here are demo data.
class Family {
  final String id;
  final String name;
  final AppUser owner;
  final List<AppUser> members;
  int monthlyContribution;
  final int requiredCharmLevel;
  final int requiredWealthLevel;
  Family({
    required this.id,
    required this.name,
    required this.owner,
    List<AppUser>? members,
    this.monthlyContribution = 0,
    this.requiredCharmLevel = 1,
    this.requiredWealthLevel = 1,
  }) : members = members ?? [];
}

/// One daily task in the Task Center. Reward coins are DEMO values.
class DailyTask {
  final String id;
  final String title;
  final String description;
  final int rewardCoins;
  bool done;
  DailyTask({
    required this.id,
    required this.title,
    required this.description,
    required this.rewardCoins,
    this.done = false,
  });
}

/// One sent/received gift, for the Gift Records list.
class GiftRecord {
  final String id;
  final String giftName;
  final String otherParty;
  final int coins;
  final DateTime time;
  final bool sent; // true = I sent it, false = I received it
  GiftRecord({
    required this.id,
    required this.giftName,
    required this.otherParty,
    required this.coins,
    required this.time,
    required this.sent,
  });
}

/// One blind-box (gacha) collectible item.
class BlindBoxItem {
  final String id;
  final String name;
  final String rarity; // Common / Rare / Epic / Legendary
  final IconData icon;
  const BlindBoxItem({
    required this.id,
    required this.name,
    required this.rarity,
    required this.icon,
  });
}

/// A red packet (cash-gift envelope) sent in a room or chat.
class RedPacket {
  final String id;
  final AppUser sender;
  final int amount;
  final int totalReceivers;
  int claimedCount;
  final String message;
  final DateTime time;
  bool claimedByMe;
  RedPacket({
    required this.id,
    required this.sender,
    required this.amount,
    required this.totalReceivers,
    this.claimedCount = 0,
    this.message = '',
    required this.time,
    this.claimedByMe = false,
  });
}

/// A live PK battle (demo logic — no real opponent; the opponent's
/// score is simulated). kind: 'room' = Room PK, 'user' = User PK.
class PkBattle {
  final String id;
  final String kind;
  final String opponentName;
  final String stakeGift;
  int myScore;
  int oppScore;
  final DateTime endsAt;
  PkBattle({
    required this.id,
    required this.kind,
    required this.opponentName,
    required this.stakeGift,
    this.myScore = 0,
    this.oppScore = 0,
    required this.endsAt,
  });
}

class Conversation {
  final AppUser peer;
  String lastMessage;
  DateTime lastTime;
  int unread;
  Conversation(this.peer, this.lastMessage, this.lastTime, this.unread);
}

class DirectMessage {
  final bool mine;
  final String text;
  final DateTime time;
  DirectMessage(this.mine, this.text) : time = DateTime.now();
}

class MomentPost {
  final String id;
  final AppUser author;
  final String text;
  final String mediaSeed;
  int likes;
  bool likedByMe = false;
  final List<String> comments;
  int gifts;
  final DateTime time;
  // v2.1.0 — gallery photos (base64, stored on device) + visibility
  // ('Public' / 'Friends' / 'Private'). Own posts persist across
  // restarts and always sit at the very top (newest first).
  final List<String> photosBase64;
  final String visibility;
  MomentPost({
    required this.id,
    required this.author,
    required this.text,
    this.mediaSeed = '',
    this.likes = 0,
    List<String>? comments,
    this.gifts = 0,
    required this.time,
    List<String>? photosBase64,
    this.visibility = 'Public',
  }) : comments = comments ?? [],
       photosBase64 = photosBase64 ?? <String>[];

  String get authorName => author.name;
  String get authorId => author.id;

  Map<String, dynamic> toJson() => {
    'id': id,
    'authorName': authorName,
    'authorId': authorId,
    'text': text,
    'photosBase64': photosBase64,
    'visibility': visibility,
    'time': time.toIso8601String(),
    'likes': likes,
  };

  factory MomentPost.fromJson(Map<String, dynamic> j) => MomentPost(
    id: j['id'] as String? ?? '',
    author: AppUser(
      id: j['authorId'] as String? ?? '',
      name: j['authorName'] as String? ?? '',
      avatarSeed: j['authorName'] as String? ?? '',
    ),
    text: j['text'] as String? ?? '',
    photosBase64: ((j['photosBase64'] as List?) ?? const [])
        .map((e) => '$e')
        .toList(),
    visibility: j['visibility'] as String? ?? 'Public',
    time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
    likes: (j['likes'] as num?)?.toInt() ?? 0,
  );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  bool read;
  AppNotification(
    this.id,
    this.title,
    this.body,
    this.time, {
    this.read = false,
  });
}

class HostRecord {
  final AppUser host;
  double hoursLive;
  int giftsReceived;
  int targetGoal; // gifts target for the period
  int salaryCoins;
  HostRecord(
    this.host, {
    this.hoursLive = 0,
    this.giftsReceived = 0,
    this.targetGoal = 0,
    this.salaryCoins = 0,
  });
  double get targetProgress =>
      targetGoal == 0 ? 0 : (giftsReceived / targetGoal).clamp(0, 1).toDouble();
}

class Agency {
  final String id;
  String name;
  AppUser owner;
  List<HostRecord> hosts;
  int monthlyTarget;
  Agency({
    required this.id,
    required this.name,
    required this.owner,
    List<HostRecord>? hosts,
    this.monthlyTarget = 0,
  }) : hosts = hosts ?? [];
  int get totalGifts => hosts.fold(0, (s, h) => s + h.giftsReceived);
  double get totalHours => hosts.fold(0.0, (s, h) => s + h.hoursLive);
  int get totalSalary => hosts.fold(0, (s, h) => s + h.salaryCoins);
}

class Country {
  final String name;
  final String code; // ISO
  final String dial;
  const Country(this.name, this.code, this.dial);
}

class AppEvent {
  final String id;
  final String title;
  final String subtitle;
  final String kind; // featured, festival, cp, lucky, recharge
  final DateTime endsAt;
  AppEvent(this.id, this.title, this.subtitle, this.kind, this.endsAt);
}

// ---------------------------------------------------------------------------
// v2.1.0 foundation models (production pass)
// ---------------------------------------------------------------------------

/// The three real message threads (client point 9): each opens ONLY
/// its own messages. The old 9-category page is deleted in wave 2.
enum InboxThread { official, messageCenter, system }

/// One real inbox message, created by an actual in-app event
/// (reward claimed, item received, agency joined, payment pending…)
/// — never seeded fake coin/reward messages.
class InboxMessage {
  final String id;
  final InboxThread thread;
  final String title;
  final String body;
  final DateTime time;
  bool read;
  InboxMessage({
    required this.id,
    required this.thread,
    required this.title,
    required this.body,
    required this.time,
    this.read = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'thread': thread.name,
    'title': title,
    'body': body,
    'time': time.toIso8601String(),
    'read': read,
  };

  factory InboxMessage.fromJson(Map<String, dynamic> j) => InboxMessage(
    id: j['id'] as String? ?? '',
    thread: InboxThread.values.firstWhere(
      (t) => t.name == j['thread'],
      orElse: () => InboxThread.system,
    ),
    title: j['title'] as String? ?? '',
    body: j['body'] as String? ?? '',
    time: DateTime.tryParse(j['time'] as String? ?? '') ?? DateTime.now(),
    read: j['read'] as bool? ?? false,
  );
}

/// One day of the Agency Living Record (client point 28): real
/// activity only — days with no activity stay honest zeros.
class ActivityEntry {
  final String dateKey; // yyyy-MM-dd (local)
  int liveMinutes;
  int sendingCoins;
  int receivingCoins;
  ActivityEntry({
    required this.dateKey,
    this.liveMinutes = 0,
    this.sendingCoins = 0,
    this.receivingCoins = 0,
  });

  Map<String, dynamic> toJson() => {
    'dateKey': dateKey,
    'liveMinutes': liveMinutes,
    'sendingCoins': sendingCoins,
    'receivingCoins': receivingCoins,
  };

  factory ActivityEntry.fromJson(Map<String, dynamic> j) => ActivityEntry(
    dateKey: j['dateKey'] as String? ?? '',
    liveMinutes: (j['liveMinutes'] as num?)?.toInt() ?? 0,
    sendingCoins: (j['sendingCoins'] as num?)?.toInt() ?? 0,
    receivingCoins: (j['receivingCoins'] as num?)?.toInt() ?? 0,
  );
}

/// One owned My Pocket item with a real expiry (mall purchase, event
/// reward, headdress…). Expired items stay listed but labelled.
class OwnedItem {
  final String name;
  final String category; // Frame / Entry / Entry Effect / Room Card / VIP …
  final String? asset;
  final DateTime grantedAt;
  final DateTime expiresAt;
  const OwnedItem({
    required this.name,
    required this.category,
    this.asset,
    required this.grantedAt,
    required this.expiresAt,
  });

  bool get isExpired => !expiresAt.isAfter(DateTime.now());
  int get daysLeft => expiresAt.difference(DateTime.now()).inHours <= 0
      ? 0
      : (expiresAt.difference(DateTime.now()).inHours / 24).ceil();

  Map<String, dynamic> toJson() => {
    'name': name,
    'category': category,
    'asset': asset,
    'grantedAt': grantedAt.toIso8601String(),
    'expiresAt': expiresAt.toIso8601String(),
  };

  factory OwnedItem.fromJson(Map<String, dynamic> j) => OwnedItem(
    name: j['name'] as String? ?? '',
    category: j['category'] as String? ?? '',
    asset: j['asset'] as String?,
    grantedAt:
        DateTime.tryParse(j['grantedAt'] as String? ?? '') ?? DateTime.now(),
    expiresAt:
        DateTime.tryParse(j['expiresAt'] as String? ?? '') ?? DateTime.now(),
  );
}

/// Payment methods shown on recharge (client points 19/23). NONE is
/// connected yet — merchant accounts (Play Console / JazzCash /
/// easypaisa / card / PayPal) are client accounts still to connect,
/// so selecting one records an honest pending attempt and credits
/// ZERO coins. See AppState.paymentConnected.
enum PaymentMethod {
  googlePlay,
  jazzCash,
  easypaisa,
  raast,
  creditCard,
  visaDebit,
  mastercard,
  paypal,
}

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.googlePlay => 'Google Play',
    PaymentMethod.jazzCash => 'JazzCash',
    PaymentMethod.easypaisa => 'easypaisa',
    PaymentMethod.raast => 'Raast',
    PaymentMethod.creditCard => 'Credit Card',
    PaymentMethod.visaDebit => 'VISA Debit',
    PaymentMethod.mastercard => 'Mastercard',
    PaymentMethod.paypal => 'PayPal',
  };
}
