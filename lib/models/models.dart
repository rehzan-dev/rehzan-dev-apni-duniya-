// Core data models for Apni Duniya.
// These mirror the backend collections (users, rooms, gifts, ledger, ...)
// defined in the App Structure document, so the local data layer can be
// swapped for the live API without changing the screens.
import 'package:flutter/material.dart';

class AppUser {
  final String id; // unique numeric-style user ID shown in app
  String name;
  String avatarSeed; // placeholder avatar key until real photos are uploaded
  String countryCode;
  String countryName;
  int level;
  int points;
  int wealthLevel;
  int charmLevel;
  int vipLevel; // 0 = none
  bool isHost;
  bool isAgencyOwner;
  bool isCoinSeller;
  bool verified;
  String? agencyId;
  int following;
  int followers;

  AppUser({
    required this.id,
    required this.name,
    this.avatarSeed = '',
    this.countryCode = 'PK',
    this.countryName = 'Pakistan',
    this.level = 1,
    this.points = 0,
    this.wealthLevel = 1,
    this.charmLevel = 1,
    this.vipLevel = 0,
    this.isHost = false,
    this.isAgencyOwner = false,
    this.isCoinSeller = false,
    this.verified = false,
    this.agencyId,
    this.following = 0,
    this.followers = 0,
  });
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
  bool isPrivate;
  String announcement;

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
    this.announcement = 'Welcome to Apni Duniya. Please obey the platform rules.',
  });
}

class Gift {
  final String id;
  final String name;
  final int coinPrice;
  final bool hasFullAnimation;
  const Gift(this.id, this.name, this.coinPrice, this.hasFullAnimation);
}

/// One Room Rewards tier: a weekly coin-spend target and its reward.
/// The reward is a PERCENTAGE of the target (client direction, voice
/// notes 2026-12-08): the room owner gets `sampleRewardPercent` % of
/// the target coins when the room hits it. The percentages are SAMPLES
/// — the client has NOT confirmed them yet. Replace them once the
/// client sets the real percentages. Never present these values to the
/// client as confirmed. Each level has its own chest colour, as in the
/// client's KolaParty screenshots (Lv1 green, Lv2 blue, Lv3 pink,
/// Lv4 purple, Lv5 red/gold).
class RoomRewardTier {
  final int level;
  final int targetCoins;
  final double sampleRewardPercent;
  final LinearGradient chestGradient;
  const RoomRewardTier({required this.level, required this.targetCoins, required this.sampleRewardPercent, required this.chestGradient});

  /// Reward coins for this tier at the sample percentage.
  int get sampleRewardCoins => (targetCoins * sampleRewardPercent / 100).round();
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
  const RoomRewardClaim({required this.roomId, required this.roomName, required this.level, required this.percent, required this.coins, required this.time});

  String encode() => '$roomId|${roomName.replaceAll('|', ' ')}|$level|$percent|$coins|${time.toIso8601String()}';

  static RoomRewardClaim? decode(String s) {
    final p = s.split('|');
    if (p.length != 6) return null;
    final level = int.tryParse(p[2]);
    final percent = double.tryParse(p[3]);
    final coins = int.tryParse(p[4]);
    final time = DateTime.tryParse(p[5]);
    if (level == null || percent == null || coins == null || time == null) return null;
    return RoomRewardClaim(roomId: p[0], roomName: p[1], level: level, percent: percent, coins: coins, time: time);
  }
}

enum LedgerType { recharge, giftSent, giftReceived, withdrawal, bonus, adjustment }

class LedgerEntry {
  final String id;
  final LedgerType type;
  final int coinsDelta;
  final int diamondsDelta;
  final String note;
  final DateTime time;
  LedgerEntry({
    required this.id,
    required this.type,
    this.coinsDelta = 0,
    this.diamondsDelta = 0,
    required this.note,
    required this.time,
  });
}

class RoomChatMessage {
  final AppUser sender;
  final String text;
  final DateTime time;
  final bool isSystem;
  RoomChatMessage(this.sender, this.text, {this.isSystem = false}) : time = DateTime.now();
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
  MomentPost({
    required this.id,
    required this.author,
    required this.text,
    this.mediaSeed = '',
    this.likes = 0,
    List<String>? comments,
    this.gifts = 0,
    required this.time,
  }) : comments = comments ?? [];
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime time;
  bool read;
  AppNotification(this.id, this.title, this.body, this.time, {this.read = false});
}

class HostRecord {
  final AppUser host;
  double hoursLive;
  int giftsReceived;
  int targetGoal; // gifts target for the period
  int salaryCoins;
  HostRecord(this.host, {this.hoursLive = 0, this.giftsReceived = 0, this.targetGoal = 0, this.salaryCoins = 0});
  double get targetProgress => targetGoal == 0 ? 0 : (giftsReceived / targetGoal).clamp(0, 1).toDouble();
}

class Agency {
  final String id;
  String name;
  AppUser owner;
  List<HostRecord> hosts;
  int monthlyTarget;
  Agency({required this.id, required this.name, required this.owner, List<HostRecord>? hosts, this.monthlyTarget = 0})
      : hosts = hosts ?? [];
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
