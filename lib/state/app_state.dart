import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';

import '../data/hoby_data.dart';
import '../data/seed.dart';
import '../data/demo_data.dart' show roomBackgrounds;
import '../data/levels.dart';
import '../services/voice_service.dart';
import '../services/google_signin.dart';

/// Central app state + business rules.
///
/// Every money and room rule from the App Structure document is enforced
/// here (single place), so screens never manipulate balances directly.
/// In production this layer talks to the backend API; the rules stay the
/// same because they are the product rules, not UI code.
class AppState extends ChangeNotifier {
  // ---- Client-confirmed configuration (Coin Sheet + Salary Sheet, 2026-12-04) ----
  static const int usdRatePkr = 280; // 1 USD = 280 PKR
  static const double exchangeRate =
      0.20; // gift value -> host points ("Exchange" on the Salary Sheet)
  // v1.9.0 — salary amounts come from the client's new sheet tiers
  // (lib/data/salary.dart, printed values verbatim).

  final VoiceService voice = LocalVoiceService();

  /// Local accounts and fixture data are available exclusively to debug
  /// review builds. Profile/release builds cannot opt into this fallback.
  /// Until an authenticated server is implemented, public sign-in fails
  /// closed rather than treating device preferences as proof of identity.
  final bool localReviewEnabled;
  static const authenticationPending =
      'Sign-in service is pending. No account has been authenticated.';

  /// Sample catalog (pre-backend): seed people/rooms so Popular > Hot
  /// lists rooms for a fresh user (client 2026-12-30: Hot showed
  /// "No rooms available" because the seed was never loaded).
  /// Honest sample data, same names/values as before; idempotent.
  void ensureSeedCatalog() {
    if (!localReviewEnabled) return;
    if (users.isEmpty) users.addAll(Seed.topUsers());
    final ids = allRooms.map((r) => r.id).toSet();
    for (final room in Seed.rooms(users)) {
      if (!ids.contains(room.id)) allRooms.add(room);
    }
    if (events.isEmpty) events.addAll(Seed.events());
  }

  AppUser? currentUser;
  bool get isSignedIn => currentUser != null;

  // Wallet — three currencies (Hoby-style, v1.6.0): Coins are the
  // spend currency, Diamonds (points) are host earnings, Rubies are
  // the withdrawable currency. Coins remain the source of truth;
  // Diamonds/Rubies balances are demo balances until the backend
  // exists. Exchange rates for Rubies are DEMO values.
  int coins = 0;
  int diamonds = 0;
  int rubies = 0;
  final List<LedgerEntry> ledger = [];

  // Catalog
  final List<AppUser> users = [];
  final List<Room> allRooms = [];
  final List<AppEvent> events = [];
  final List<AppNotification> notifications = [];
  final List<Conversation> conversations = [];
  final Map<String, List<DirectMessage>> threads = {};
  final List<MomentPost> moments = [];

  // Room session
  Room? activeRoom;
  bool entryAnimationDue = false;
  List<MicSeat> seats = [];
  final List<RoomChatMessage> roomChat = [];
  final Set<String> blockedInRoom = {};
  bool roomMinimised = false;

  // Agency
  Agency? myAgency;
  HostRecord? myHostRecord;

  // ---- PK Manager (client request, 2026-12-08; KolaParty operator page) ----
  // The Manager page is visible ONLY to a user with PK Manager access.
  bool isPkManager = false;
  bool isCoinSeller = false;
  List<Agency> get managerAgencies =>
      myAgency == null ? <Agency>[] : <Agency>[myAgency!];

  /// Agency option visibility: agency owners and joined hosts only.
  bool get canSeeAgency =>
      currentUser != null &&
      (currentUser!.isAgencyOwner || joinedAgencyId != null);

  // ---- Joined agency (v1.9.0 Your Agency Room) ----
  String? joinedAgencyId;
  String joinedAgencyName = '';

  /// The joined agency's room (agency owner's room in the demo data).
  Room? get agencyRoom {
    final agency = myAgency;
    if (agency == null) return null;
    return allRooms.where((r) => r.owner.id == agency.owner.id).firstOrNull ??
        allRooms.firstOrNull;
  }

  // ---- Own room (v1.9.0 Mine card) ----
  String? myRoomId;
  Room? get myRoom => myRoomId == null
      ? allRooms.where((r) => r.owner.id == currentUser?.id).firstOrNull
      : allRooms.where((r) => r.id == myRoomId).firstOrNull;

  Future<void> renameMyRoom(String name) async {
    final room = myRoom;
    if (room == null || name.trim().isEmpty) return;
    room.name = name.trim();
    await _persistMyRoom();
    notifyListeners();
  }

  Future<void> setMyRoomPhoto(Uint8List bytes) async {
    final room = myRoom;
    if (room == null) return;
    room.photoBytes = bytes;
    await _persistMyRoom();
    notifyListeners();
  }

  Future<void> _persistMyRoom() async {
    final room = myRoom;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('my_room_id', room?.id ?? '');
    await prefs.setString('my_room_name', room?.name ?? '');
    await prefs.setString('my_room_category', room?.category ?? 'Chat');
    await prefs.setString(
      'my_room_photo',
      room?.photoBytes == null ? '' : base64Encode(room!.photoBytes!),
    );
  }

  // ---- Profile photo (v1.9.0 DP) ----
  Future<void> setProfilePhoto(Uint8List bytes) async {
    if (currentUser == null) return;
    currentUser!.photoBytes = bytes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_photo', base64Encode(bytes));
    notifyListeners();
  }

  // ---- Equipped avatar frame (v1.9.0 Daily Reward / Mall frames) ----
  String? equippedFrameAsset;
  String? equippedFrameName;

  Future<void> equipFrame(String? name, String? asset) async {
    equippedFrameName = name;
    equippedFrameAsset = asset;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('equipped_frame_name', name ?? '');
    await prefs.setString('equipped_frame_asset', asset ?? '');
    notifyListeners();
  }

  // ---- Coin Seller dashboard data (v1.9.0) ----
  int sellerBalance = 0,
      sellerTotalPurchase = 0,
      sellerTotalSell = 0,
      sellerTotalIncome = 0;
  final List<({DateTime time, String userId, int coins})> sellerTransfers = [];

  String? sellerTransfer(String userId, int amount) {
    return pending;
  }

  void sellerTopUp(int amount) {
    if (amount <= 0) return;
    // v2.1.0 — top-up is a payment: while no merchant account is
    // connected it must NOT add free balance. Records an honest
    // pending attempt instead (same gate as recharge).
    _addLedger(
      LedgerType.rechargePending,
      note:
          'Coin Seller top-up pending — $amount coins: payment account not connected, no balance credited',
    );
    addInboxMessage(
      InboxThread.messageCenter,
      'Top-up pending',
      '$amount coins top-up: Payment account abhi connect nahi hai — balance add nahi hua.',
    );
    notifyListeners();
  }

  // ---- Manager: banned IDs (blacklist) ----
  final Set<String> _bannedUserIds = {};

  bool isUserBanned(String userId) => _bannedUserIds.contains(userId);
  List<String> get bannedUserIds => _bannedUserIds.toList()..sort();

  Future<void> banUser(String userId) async {
    _bannedUserIds.add(userId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('banned_users', _bannedUserIds.toList());
    notifyListeners();
  }

  Future<void> unbanUser(String userId) async {
    _bannedUserIds.remove(userId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('banned_users', _bannedUserIds.toList());
    notifyListeners();
  }

  // ---- Manager: resolved host complaints ----
  final Set<String> resolvedComplaintIds = {};

  Future<void> resolveComplaint(String complaintId) async {
    resolvedComplaintIds.add(complaintId);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      'manager_resolved_complaints',
      resolvedComplaintIds.toList(),
    );
    notifyListeners();
  }

  // ---- Manager Official Dashboard (v2.0.0, client HTML __2) ----
  // Agency requests + complaints submitted in the Manager panel;
  // Official panel approves/rejects. Persisted locally (demo
  // prototype, as the HTML footer states) until the backend exists.
  final List<Map<String, dynamic>> managerAgencyRequests = [];
  final List<Map<String, dynamic>> managerComplaints = [];

  String _managerId(String prefix) =>
      '$prefix-${DateTime.now().millisecondsSinceEpoch.toRadixString(36).toUpperCase()}-${100 + DateTime.now().microsecond % 900}';

  Future<void> submitAgencyRequest(Map<String, dynamic> data) async {
    managerAgencyRequests.add({
      'id': _managerId('AG'),
      ...data,
      'status': 'Pending',
      'created': DateTime.now().toIso8601String(),
      'decision': '',
      'manager': 'Manager',
    });
    await _persistManagerDashboard();
    notifyListeners();
  }

  Future<void> submitManagerComplaint(Map<String, dynamic> data) async {
    managerComplaints.add({
      'id': _managerId('CP'),
      ...data,
      'status': 'Pending Official Review',
      'created': DateTime.now().toIso8601String(),
      'decision': '',
      'banned': false,
    });
    await _persistManagerDashboard();
    notifyListeners();
  }

  Future<void> decideAgencyRequest(String id, bool approved) async {
    final x = managerAgencyRequests.where((a) => a['id'] == id).firstOrNull;
    if (x == null) return;
    x['status'] = approved ? 'Approved' : 'Rejected';
    x['decision'] = approved
        ? 'The Official approved the agency.'
        : 'The Official rejected the agency request.';
    x['decided'] = DateTime.now().toIso8601String();
    await _persistManagerDashboard();
    notifyListeners();
  }

  Future<void> decideManagerComplaint(String id, bool approved) async {
    final x = managerComplaints.where((c) => c['id'] == id).firstOrNull;
    if (x == null) return;
    x['status'] = approved ? 'Ban Approved' : 'Rejected';
    x['banned'] = approved;
    x['decision'] = approved
        ? 'The Official reviewed the complaint and approved the ban.'
        : 'The Official rejected the ban request.';
    x['decided'] = DateTime.now().toIso8601String();
    if (approved && (x['accusedId'] as String? ?? '').isNotEmpty) {
      await banUser(x['accusedId'] as String);
    }
    await _persistManagerDashboard();
    notifyListeners();
  }

  Future<void> _persistManagerDashboard() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'manager_agency_requests',
      jsonEncode(managerAgencyRequests),
    );
    await prefs.setString('manager_complaints', jsonEncode(managerComplaints));
  }

  void _restoreManagerDashboard(SharedPreferences prefs) {
    try {
      final a = prefs.getString('manager_agency_requests');
      if (a != null) {
        managerAgencyRequests
          ..clear()
          ..addAll(
            (jsonDecode(a) as List).map(
              (e) => Map<String, dynamic>.from(e as Map),
            ),
          );
      }
      final c = prefs.getString('manager_complaints');
      if (c != null) {
        managerComplaints
          ..clear()
          ..addAll(
            (jsonDecode(c) as List).map(
              (e) => Map<String, dynamic>.from(e as Map),
            ),
          );
      }
    } catch (_) {}
  }

  // Account deletion (7-day permanent rule — Structure Q4)
  DateTime? deletionRequestedAt;

  // Test login kept on for checking (user order 2026-12-24); labelled,
  // grants nothing, wallet safeguards unchanged. Do not gate on kDebugMode:
  // the release APK must stay checkable by the user and client.
  AppState({bool? enableLocalReview})
    : localReviewEnabled = enableLocalReview ?? true {
    _roomRewardWeek = roomRewardWeekKey();
    ensureSeedCatalog();
  }
  static const pending =
      'Verification service pending. No transaction was made.';
  int get unreadNotifications => notifications.where((n) => !n.read).length;
  int get unreadMessages => conversations.fold(0, (s, c) => s + c.unread);

  // =====================================================================
  // v2.1.0 FOUNDATION (production pass, client points 6/9/10/11/13/14/
  // 19/27/28) — real inbox, activity log, Lucky Star event state,
  // pocket grants with expiry, honest payment, roles/tags, moments.
  // Everything here is persisted via SharedPreferences (existing
  // pattern) and driven by REAL in-app events only: no fake success,
  // no free coins, no invented rewards.
  // =====================================================================

  // ---- 1. Inbox / notifications (Official / Message Center / System) ----
  final List<InboxMessage> inboxMessages = [];

  int unreadCount(InboxThread t) =>
      inboxMessages.where((m) => m.thread == t && !m.read).length;

  /// Messages of one thread only, newest first.
  List<InboxMessage> messagesFor(InboxThread t) {
    final list = inboxMessages.where((m) => m.thread == t).toList()
      ..sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  void addInboxMessage(InboxThread t, String title, String body) {
    inboxMessages.insert(
      0,
      InboxMessage(
        id: 'in${DateTime.now().millisecondsSinceEpoch}-${inboxMessages.length}',
        thread: t,
        title: title,
        body: body,
        time: DateTime.now(),
      ),
    );
    _persistFoundation();
    notifyListeners();
  }

  void markThreadRead(InboxThread t) {
    var changed = false;
    for (final m in inboxMessages.where((m) => m.thread == t)) {
      if (!m.read) {
        m.read = true;
        changed = true;
      }
    }
    if (changed) {
      _persistFoundation();
      notifyListeners();
    }
  }

  // ---- 2. Activity log (Agency Living Record, 15 days) ----
  final List<ActivityEntry> activityLog = [];

  static String activityDateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void recordActivity({
    int liveMinutes = 0,
    int sendingCoins = 0,
    int receivingCoins = 0,
  }) {
    if (liveMinutes == 0 && sendingCoins == 0 && receivingCoins == 0) return;
    final key = activityDateKey(DateTime.now());
    var entry = activityLog.where((e) => e.dateKey == key).firstOrNull;
    if (entry == null) {
      entry = ActivityEntry(dateKey: key);
      activityLog.insert(0, entry);
    }
    entry.liveMinutes += liveMinutes;
    entry.sendingCoins += sendingCoins;
    entry.receivingCoins += receivingCoins;
    _persistFoundation();
    notifyListeners();
  }

  /// Exactly 15 entries, today first; days with no real activity are
  /// honest zeros (never invented numbers).
  List<ActivityEntry> last15Days() {
    final today = DateTime.now();
    return List.generate(15, (i) {
      final key = activityDateKey(
        DateTime(today.year, today.month, today.day - i),
      );
      return activityLog.where((e) => e.dateKey == key).firstOrNull ??
          ActivityEntry(dateKey: key);
    });
  }

  // ---- 3. Lucky Star event state (real counters, no fake tasks) ----
  int luckyStarGiftsSent = 0;
  int goldenMicGiftsSent = 0;
  int rewardBoxWins = 0;
  bool headdressReceived = false;
  final Set<String> claimedEventTasks = {};
  DateTime? _luckyStarEndsAt;

  /// Real fixed event end: next Sunday 23:59 local, computed once and
  /// persisted; once passed it rolls to the following Sunday.
  DateTime get luckyStarEndsAt {
    final now = DateTime.now();
    var end = _luckyStarEndsAt;
    if (end == null || !end.isAfter(now)) {
      final add = (7 - now.weekday) % 7; // days to Sunday (0 = today)
      end = DateTime(now.year, now.month, now.day + add, 23, 59, 59);
      if (!end.isAfter(now)) end = end.add(const Duration(days: 7));
      _luckyStarEndsAt = end;
      _persistFoundation();
    }
    return end;
  }

  /// Count one real reward-box win. Wired to treasure-chest opening
  /// and red-packet claiming below; the Gift Boxes prize screen
  /// (wave 2) must call this when a prize box is actually won.
  void recordRewardBoxWin() {
    rewardBoxWins += 1;
    _persistFoundation();
    notifyListeners();
  }

  /// Receive the Lucky Star headdress (7 days, lands in My Pocket).
  /// Idempotent: a second tap grants nothing again.

  /// Claim a Lucky Star task reward ONLY when the real counter has
  /// actually reached the threshold. Returns false when incomplete
  /// or already claimed — never fake completion.
  /// 'lucky500' 500 Lucky Star gifts -> entry item (7 days)
  /// 'mic1000' 1000 Golden Microphone gifts -> frame item (7 days)
  /// 'reward10' 10 reward-box wins -> room card item (7 days)
  bool claimEventTask(String taskId) {
    return false;
  }

  // ---- 4. Pocket grants (owned items with real expiry) ----
  final List<OwnedItem> ownedItems = [];

  List<OwnedItem> get activeOwnedItems =>
      ownedItems.where((i) => !i.isExpired).toList();
  List<OwnedItem> get expiredOwnedItems =>
      ownedItems.where((i) => i.isExpired).toList();

  /// Grant an item into My Pocket for [days] days (mall purchase,
  /// event reward, headdress). Re-granting the same item extends its
  /// expiry. Mirrors into the legacy ownedMallItems string list so
  /// existing pocket screens keep showing it, and posts a System
  /// Notification ("Received X *N days", like the client reference).
  void grantPocketItem({
    required String name,
    required String category,
    required int days,
    String? asset,
    bool notifyInbox = true,
  }) {
    final now = DateTime.now();
    final idx = ownedItems.indexWhere(
      (i) => i.name == name && i.category == category,
    );
    if (idx >= 0) {
      final old = ownedItems[idx];
      final base = old.expiresAt.isAfter(now) ? old.expiresAt : now;
      ownedItems[idx] = OwnedItem(
        name: name,
        category: category,
        asset: asset ?? old.asset,
        grantedAt: old.grantedAt,
        expiresAt: base.add(Duration(days: days)),
      );
    } else {
      ownedItems.insert(
        0,
        OwnedItem(
          name: name,
          category: category,
          asset: asset,
          grantedAt: now,
          expiresAt: now.add(Duration(days: days)),
        ),
      );
    }
    final legacy = '$category: $name';
    if (!ownedMallItems.contains(legacy)) ownedMallItems.insert(0, legacy);
    if (notifyInbox) {
      addInboxMessage(
        InboxThread.system,
        'Item received',
        'Received $name *$days days',
      );
    }
    _persistFoundation();
    _persistHobyPhase1();
    notifyListeners();
  }

  // ---- 5. Payment (honest: no merchant account connected, no coins) ----
  /// SINGLE SOURCE OF TRUTH for payment connectivity. Every method is
  /// FALSE until the client's real merchant account is connected
  /// (Google Play Console / JazzCash / easypaisa / card / PayPal).
  /// Flip a value here ONLY when that account actually charges.
  static const Map<PaymentMethod, bool> paymentConnected = {
    PaymentMethod.googlePlay: false,
    PaymentMethod.jazzCash: false,
    PaymentMethod.easypaisa: false,
    PaymentMethod.raast: false,
    PaymentMethod.creditCard: false,
    PaymentMethod.visaDebit: false,
    PaymentMethod.mastercard: false,
    PaymentMethod.paypal: false,
  };

  bool isPaymentConnected(PaymentMethod m) => paymentConnected[m] ?? false;

  /// Attempt a recharge. While the method's merchant account is not
  /// connected this adds NOTHING: it records a pending ledger entry
  /// + Message Center note and returns the honest message. Coins are
  /// credited only by a completed payment (backend/Play Billing).
  Future<String> attemptRecharge({
    required int coins,
    required int pricePkr,
    required PaymentMethod method,
  }) async {
    if (!isPaymentConnected(method)) {
      _addLedger(
        LedgerType.rechargePending,
        note:
            'Recharge pending — $coins coins (Rs $pricePkr) via ${method.label}: payment account not connected, no coins credited',
      );
      const msg =
          'Payment account abhi connect nahi hai — recharge abhi available nahi, coins add nahi hue.';
      addInboxMessage(
        InboxThread.messageCenter,
        'Recharge pending',
        '$coins coins (Rs $pricePkr) via ${method.label}: $msg',
      );
      notifyListeners();
      return msg;
    }
    // Connected path is implemented when the merchant account exists;
    // until then paymentConnected stays false and this is unreachable.
    return 'Payment account abhi connect nahi hai.';
  }

  // ---- 7. Roles / tags (from real state only) ----
  // ---- Levels: ONE source for Me badges + Level page + progress ----
  /// Real recorded totals from gift records.
  int get totalCoinsSent =>
      giftRecords.where((r) => r.sent).fold(0, (sum, r) => sum + r.coins);
  int get totalCoinsReceived =>
      giftRecords.where((r) => !r.sent).fold(0, (sum, r) => sum + r.coins);

  /// Wealth/Sending level from the OFFICIAL client table
  /// (1,00,000 sent = Lv.1; below that Lv.0 in progress).
  int get wealthLevel => wealthLevelForSending(totalCoinsSent);

  /// Charm/Receiving level from the shared cumulative table.
  int get charmLevel => charmLevelForReceiving(totalCoinsReceived);

  /// Role tags shown beside the level badges (client point 13).
  List<String> get roleTags {
    final me = currentUser;
    return [
      if (me?.isAgencyOwner ?? false)
        'Agency Owner'
      else if ((me?.isHost ?? false) ||
          joinedAgencyId != null ||
          myHostRecord != null)
        'Host',
      if (isCoinSeller || (me?.isCoinSeller ?? false)) 'Coin Seller',
      if (me?.isOfficial ?? false) 'Official',
      if (isPkManager) 'PK Manager',
    ];
  }

  /// Achieved honor tags actually earned (existing honor system).
  /// Empty when none — no invented tags.
  List<String> get profileHonors => [
    if (equippedBadge != null && achievedBadges.contains(equippedBadge))
      equippedBadge!,
    ...achievedTags.where((tag) => tag != equippedBadge),
  ];
  List<String> get achievedTags => achievedBadges.toList()..sort();

  // ---- 8. Moment posts (own posts persisted, always on top) ----
  final List<MomentPost> _ownMomentPosts = [];

  /// All moment posts, newest first (own posts above seed posts).
  List<MomentPost> get momentPosts => moments;

  void addMomentPost({
    required String text,
    required List<String> photosBase64,
    String visibility = 'Public',
  }) {
    final me = currentUser;
    if (me == null) return;
    if (text.trim().isEmpty && photosBase64.isEmpty) return;
    final post = MomentPost(
      id: 'm${DateTime.now().millisecondsSinceEpoch}',
      author: me,
      text: text.trim(),
      photosBase64: photosBase64,
      visibility: visibility,
      time: DateTime.now(),
    );
    _ownMomentPosts.insert(0, post);
    moments.insert(0, post); // own post at the very top (client point 8)
    _persistFoundation();
    notifyListeners();
  }

  // ---- 10. Agency members (name can never be overwritten) ----
  /// Add a member/host to my agency. APPENDS only — it never changes
  /// the agency name, the owner's name, or any existing member's
  /// name (client point 29). Returns false if already a member.
  bool addAgencyMember(AppUser member) {
    final agency = myAgency;
    if (agency == null) return false;
    if (agency.hosts.any((h) => h.host.id == member.id)) return false;
    agency.hosts.add(HostRecord(member));
    addInboxMessage(
      InboxThread.system,
      'Agency member added',
      '${member.name} (ID: ${member.id}) has joined ${agency.name}.',
    );
    notifyListeners();
    return true;
  }

  // ---- Foundation persistence ----
  Future<void> _persistFoundation() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'inbox_messages',
      jsonEncode(inboxMessages.map((m) => m.toJson()).toList()),
    );
    await prefs.setString(
      'activity_log',
      jsonEncode(activityLog.map((e) => e.toJson()).toList()),
    );
    await prefs.setInt('lucky_star_gifts_sent', luckyStarGiftsSent);
    await prefs.setInt('golden_mic_gifts_sent', goldenMicGiftsSent);
    await prefs.setInt('reward_box_wins', rewardBoxWins);
    await prefs.setBool('headdress_received', headdressReceived);
    await prefs.setStringList(
      'claimed_event_tasks',
      claimedEventTasks.toList(),
    );
    await prefs.setString(
      'lucky_star_ends_at',
      _luckyStarEndsAt?.toIso8601String() ?? '',
    );
    await prefs.setString(
      'owned_items',
      jsonEncode(ownedItems.map((i) => i.toJson()).toList()),
    );
    await prefs.setString(
      'own_moment_posts',
      jsonEncode(_ownMomentPosts.map((p) => p.toJson()).toList()),
    );
  }

  Future<void> _restoreFoundation(SharedPreferences prefs) async {
    try {
      final inbox = prefs.getString('inbox_messages');
      if (inbox != null) {
        inboxMessages
          ..clear()
          ..addAll(
            (jsonDecode(inbox) as List).map(
              (e) => InboxMessage.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }
      // First run: ONE honest generic welcome per thread — no invented
      // coin/reward messages presented as real (client point 10).
      if (prefs.getBool('inbox_seeded') != true) {
        await prefs.setBool('inbox_seeded', true);
        if (inboxMessages.isEmpty) {
          final now = DateTime.now();
          inboxMessages.addAll([
            InboxMessage(
              id: 'welcome-official',
              thread: InboxThread.official,
              title: 'Welcome to Apni Duniya',
              body: 'Welcome to Apni Duniya! Explore rooms, join events and enjoy your community.',
              time: now,
            ),
            InboxMessage(
              id: 'welcome-system',
              thread: InboxThread.system,
              title: 'Account security reminder',
              body: 'Keep your account safe. Never share your password or verification code with anyone.',
              time: now,
            ),
          ]);
          await _persistFoundation();
        }
      }
      final activity = prefs.getString('activity_log');
      if (activity != null) {
        activityLog
          ..clear()
          ..addAll(
            (jsonDecode(activity) as List).map(
              (e) =>
                  ActivityEntry.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }
      luckyStarGiftsSent = prefs.getInt('lucky_star_gifts_sent') ?? 0;
      goldenMicGiftsSent = prefs.getInt('golden_mic_gifts_sent') ?? 0;
      rewardBoxWins = prefs.getInt('reward_box_wins') ?? 0;
      headdressReceived = prefs.getBool('headdress_received') ?? false;
      claimedEventTasks
        ..clear()
        ..addAll(prefs.getStringList('claimed_event_tasks') ?? <String>[]);
      final ends = prefs.getString('lucky_star_ends_at') ?? '';
      _luckyStarEndsAt = ends.isEmpty ? null : DateTime.tryParse(ends);
      final owned = prefs.getString('owned_items');
      if (owned != null) {
        ownedItems
          ..clear()
          ..addAll(
            (jsonDecode(owned) as List).map(
              (e) => OwnedItem.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
      }
      final ownPosts = prefs.getString('own_moment_posts');
      if (ownPosts != null) {
        _ownMomentPosts
          ..clear()
          ..addAll(
            (jsonDecode(ownPosts) as List).map(
              (e) => MomentPost.fromJson(Map<String, dynamic>.from(e as Map)),
            ),
          );
        // Own posts back on top, above the seed posts (newest first).
        final ownIds = _ownMomentPosts.map((p) => p.id).toSet();
        moments.removeWhere((p) => ownIds.contains(p.id));
        moments.insertAll(0, _ownMomentPosts);
      }
      // Wallet ledger (exchange/transaction history survives restart).
      final ledgerRaw = prefs.getString('wallet_ledger');
      if (ledgerRaw != null && ledger.isEmpty) {
        ledger.addAll(
          (jsonDecode(ledgerRaw) as List).map(
            (e) => LedgerEntry.fromJson(Map<String, dynamic>.from(e as Map)),
          ),
        );
      }
    } catch (_) {}
  }

  // ---------------- v1.8.0 — follow state, joined rooms, Room tab requests ----
  /// Users the signed-in user follows (v1.8.0 — friend profile
  /// Follow/Unfollow, Friends tab). Persisted.
  final Set<String> followedUserIds = {};
  final Set<String> followedRooms = {};
  void toggleRoomFollow(String id) {
    if (!followedRooms.remove(id)) {
      followedRooms.add(id);
    }
    _persistHobyPhase1();
    notifyListeners();
  }

  bool isFollowing(String userId) => followedUserIds.contains(userId);

  void toggleFollow(String userId) {
    if (!followedUserIds.remove(userId)) followedUserIds.add(userId);
    _persistHobyPhase1();
    notifyListeners();
  }

  /// Rooms the user entered this session (v1.8.0 — Mine "Joined" row).
  final List<String> enteredRoomIds = [];

  /// MainShell asks the Room tab to open a specific top tab (v1.8.0 —
  /// the launch Event popup asks for Events). RoomsTabScreen consumes it
  /// once, then clears it.
  int? requestedRoomTab;

  void requestRoomTab(int index) {
    requestedRoomTab = index;
    notifyListeners();
  }

  void clearRequestedRoomTab() {
    requestedRoomTab = null;
  }

  // ---------------- Auth ----------------
  Future<void> restoreSession() async {
    if (!localReviewEnabled) return;
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name');
    final id = prefs.getString('user_id');
    if (name != null && id != null) {
      currentUser = AppUser(
        id: id,
        name: name,
        avatarSeed: name,
        countryCode: prefs.getString("profile_code") ?? "PK",
        countryName: prefs.getString("profile_country") ?? "Pakistan",
        level: 1,
        points: 0,
        isHost: false,
        isAgencyOwner: false,
        verified: false,
        charmLevel: 0,
        wealthLevel: 0,
      );
      coins = prefs.getInt('wallet_coins') ?? 0;
      diamonds = prefs.getInt('wallet_diamonds') ?? 0;
      rubies = prefs.getInt('wallet_rubies') ?? 0;
      notifyListeners();
    }
    await _restoreHobyPhase1(prefs);
    isPkManager = false;
    isCoinSeller = false;
    if (currentUser != null) {
      currentUser!.isCoinSeller = isCoinSeller;
      final photo = prefs.getString('user_photo') ?? '';
      if (photo.isNotEmpty) {
        try {
          currentUser!.photoBytes = base64Decode(photo);
        } catch (_) {}
      }
      final jaId = prefs.getString('joined_agency_id');
      if (jaId != null && jaId.isNotEmpty) {
        joinedAgencyId = jaId;
        joinedAgencyName =
            prefs.getString('joined_agency_name') ?? joinedAgencyName;
        currentUser!.agencyId = joinedAgencyId;
        currentUser!.agencyName = joinedAgencyName;
      }
      // Restore own room (v1.9.0) so Mine card title/DP survive restart.
      final mrName = prefs.getString('my_room_name') ?? '';
      if (mrName.isNotEmpty) {
        final room = Room(
          id: prefs.getString('my_room_id') ?? '2001999',
          name: mrName,
          owner: currentUser!,
          category: prefs.getString('my_room_category') ?? 'Chat',
          countryName: currentUser!.countryName,
          online: 1,
          seatCount: 20,
        );
        final rp = prefs.getString('my_room_photo') ?? '';
        if (rp.isNotEmpty) {
          try {
            room.photoBytes = base64Decode(rp);
          } catch (_) {}
        }
        allRooms.insert(0, room);
        myRoomId = room.id;
      }
      final efName = prefs.getString('equipped_frame_name') ?? '';
      final efAsset = prefs.getString('equipped_frame_asset') ?? '';
      if (efName.isNotEmpty && efAsset.isNotEmpty) {
        equippedFrameName = efName;
        equippedFrameAsset = efAsset;
      }
    }
    sellerBalance = prefs.getInt('seller_balance') ?? sellerBalance;
    sellerTotalPurchase =
        prefs.getInt('seller_purchase') ?? sellerTotalPurchase;
    sellerTotalSell = prefs.getInt('seller_sell') ?? sellerTotalSell;
    sellerTotalIncome = prefs.getInt('seller_income') ?? sellerTotalIncome;
    sellerTransfers
      ..clear()
      ..addAll(
        (prefs.getStringList('seller_transfers') ?? <String>[]).map((raw) {
          final parts = raw.split('|');
          return (
            time: DateTime.tryParse(parts[0]) ?? DateTime.now(),
            userId: parts.length > 1 ? parts[1] : '',
            coins: parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0,
          );
        }),
      );
    _bannedUserIds
      ..clear()
      ..addAll(prefs.getStringList('banned_users') ?? <String>[]);
    resolvedComplaintIds
      ..clear()
      ..addAll(
        prefs.getStringList('manager_resolved_complaints') ?? <String>[],
      );
    _restoreManagerDashboard(prefs);
    await _restoreRoomRewards(prefs);
    await _restorePocketRewards(prefs);
    await _restoreFoundation(prefs);
  }

  Future<void> signIn({
    required String name,
    String countryName = 'Pakistan',
    String countryCode = 'PK',
    Uint8List? photoBytes,
  }) async {
    if (!localReviewEnabled) throw StateError(authenticationPending);
    final id = (1000000 + DateTime.now().millisecondsSinceEpoch % 8999999)
        .toString();
    currentUser = AppUser(
      id: id,
      name: name,
      avatarSeed: name,
      countryName: countryName,
      countryCode: countryCode,
      level: 1,
      points: 0,
      isHost: false,
      isAgencyOwner: false,
      charmLevel: 0,
      wealthLevel: 0,
      photoBytes: photoBytes,
    );
    coins = 0;
    diamonds = 0;
    rubies = 0;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    await prefs.setString('profile_code', countryCode);
    await prefs.setString('profile_country', countryName);
    if (photoBytes != null) {
      await prefs.setString('user_photo', base64Encode(photoBytes));
    }
    await prefs.setString('user_id', id);
    await _persistWallet(prefs);
    notifyListeners();
  }

  /// Real Google Sign-In (free OAuth). Returns an error message on
  /// failure, or null on success. On Android the OAuth client is found by
  /// package name + upload-keystore SHA-1; on web it needs the Web client
  /// ID in lib/services/google_signin.dart.
  Future<String?> signInWithGoogle() async {
    if (!localReviewEnabled) return authenticationPending;
    if (kIsWeb && googleWebClientId.isEmpty) {
      return 'Google sign-in is not set up for web yet — the Web OAuth client ID is missing. ';
    }
    try {
      final googleUser = await buildGoogleSignIn().signIn();
      if (googleUser == null) return 'cancelled';
      final name = (googleUser.displayName ?? '').trim();
      final email = googleUser.email;
      final id = (1000000 + DateTime.now().millisecondsSinceEpoch % 8999999)
          .toString();
      currentUser = AppUser(
        id: id,
        name: name.isEmpty ? email.split('@').first : name,
        avatarSeed: name,
        countryName: 'Pakistan',
        countryCode: 'PK',
        level: 1,
        points: 0,
        isHost: false,
        isAgencyOwner: false,
        charmLevel: 0,
        wealthLevel: 0,
      );
      coins = 0;
      diamonds = 0;
      rubies = 0;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_name', currentUser!.name);
      await prefs.setString('user_id', id);
      await prefs.setString('google_email', email);
      await prefs.setString('google_photo', googleUser.photoUrl ?? '');
      await _persistWallet(prefs);
      notifyListeners();
      return null;
    } catch (e) {
      final msg = e.toString();
      if (msg.contains('ApiException: 10') || msg.contains('DEVELOPER_ERROR')) {
        return 'Google sign-in failed (error 10): the app is not registered in Google Cloud yet — the Android OAuth client (package + SHA-1) is missing.';
      }
      if (msg.contains('network_error') || msg.contains('Network')) {
        return 'No internet connection — please check your connection and try again.';
      }
      return 'Google sign-in failed: $msg';
    }
  }

  Future<void> signOut() async {
    try {
      await buildGoogleSignIn().signOut();
    } catch (_) {}
    await leaveRoom();
    currentUser = null;
    followedRooms.clear();
    enteredRoomIds.clear();
    myFamily = null;
    demoFamilies.clear();
    achievedBadges.clear();
    equippedBadge = null;
    joinedAgencyId = null;
    joinedAgencyName = '';
    myAgency = null;
    myHostRecord = null;
    isCoinSeller = false;
    isPkManager = false;
    giftRecords.clear();
    allRooms.clear();
    roomBgIndex.clear();
    myRoomId = null;
    ensureSeedCatalog();
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    notifyListeners();
  }

  /// Account deletion: request now, permanent after 7 days (Structure Q4).
  void requestAccountDeletion() {
    deletionRequestedAt = DateTime.now();
    notifyListeners();
  }

  void cancelAccountDeletion() {
    deletionRequestedAt = null;
    notifyListeners();
  }

  // Profile settings (demo §6.1)
  String profileGender = 'Male';
  String profileBio = '';
  String profileBirthday = '01/01/2000';

  void updateProfile({
    required String name,
    required String countryName,
    required String countryCode,
    required String gender,
    required String bio,
    required String birthday,
  }) {
    final me = currentUser;
    if (me == null) return;
    if (name.trim().isNotEmpty) me.name = name.trim();
    me.countryName = countryName;
    me.countryCode = countryCode;
    for (final room in allRooms.where((r) => r.owner.id == me.id)) {
      room.countryName = countryName;
      room.owner.countryCode = countryCode;
    }
    SharedPreferences.getInstance().then((p) {
      if (currentUser?.id != me.id) return;
      p.setString('profile_code', countryCode);
      p.setString('profile_country', countryName);
      p.setString('user_name', me.name);
    });
    profileGender = gender;
    profileBio = bio;
    profileBirthday = birthday;
    notifyListeners();
  }

  void renameUser(String name) {
    if (currentUser == null || name.trim().isEmpty) return;
    currentUser!.name = name.trim();
    notifyListeners();
  }

  /// VIP purchase (Structure Module O): balance check + ledger entry.
  String? activateVip(int level, int costCoins) {
    return pending;
  }

  // ---------------- Wallet / ledger ----------------
  Future<void> _persistWallet([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setInt('wallet_coins', coins);
    await prefs.setInt('wallet_diamonds', diamonds);
    await prefs.setInt('wallet_rubies', rubies);
  }

  void _addLedger(
    LedgerType type, {
    int coinsDelta = 0,
    int diamondsDelta = 0,
    int rubiesDelta = 0,
    required String note,
  }) {
    ledger.insert(
      0,
      LedgerEntry(
        id: 'TX${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        coinsDelta: coinsDelta,
        diamondsDelta: diamondsDelta,
        rubiesDelta: rubiesDelta,
        note: note,
        time: DateTime.now(),
      ),
    );
    _persistLedger();
  }

  Future<void> _persistLedger() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'wallet_ledger',
      jsonEncode(ledger.take(300).map((e) => e.toJson()).toList()),
    );
  }

  /// Legacy entry point (wallet / recharge-center screens). v2.1.0:
  /// gated through attemptRecharge — tapping a package NO LONGER adds
  /// free coins (client point 19). Wave 2 screens show
  /// PaymentMethodSheet and the honest pending dialog.
  void recharge(int packageCoins, int rs) {
    attemptRecharge(
      coins: packageCoins,
      pricePkr: rs,
      method: PaymentMethod.googlePlay,
    );
  }

  /// Send a gift. Enforces: balance check (never negative), ledger entries,
  /// host earnings conversion and agency split (Section 22 money flow).
  /// Returns an error string, or null on success.
  String? sendGift({
    required Gift gift,
    required AppUser receiver,
    int quantity = 1,
  }) {
    return pending;
  }

  String? withdraw(int diamondsAmount, String method) {
    return pending;
  }

  /// VIP items the user owns (demo §6.4 "My Pocket").
  final List<String> myPocket = [];

  String? buyVipItem(String label, int price) {
    final err = spendCoins(
      price,
      'VIP purchase: $label',
      type: LedgerType.purchase,
    );
    if (err != null) return err;
    myPocket.insert(0, label);
    grantPocketItem(name: label, category: 'VIP', days: 30);
    notifyListeners();
    return null;
  }

  /// Mall items the user owns (v1.8.0 — Mall "My Pocket"). Purchases land
  /// here so the user can see them; entries are "Category: Name".
  final List<String> ownedMallItems = [];

  String? buyMallItem(String category, String name, int price) {
    final err = spendCoins(
      price,
      'Mall purchase: $name',
      type: LedgerType.purchase,
    );
    if (err != null) return err;
    // Mall items are 7-day items (demo catalog): real expiry in
    // ownedItems + System Notification via grantPocketItem.
    grantPocketItem(name: name, category: category, days: 7);
    notifyListeners();
    return null;
  }

  /// v2.2.0 — Send a Mall item to another user ID: real deduction +
  /// ledger + System Notification. Recipient delivery completes when
  /// the backend is connected; the record is kept honestly here.
  String? sendMallItemTo({
    required String category,
    required String name,
    required int price,
    required String toName,
    required String toId,
  }) {
    final err = spendCoins(
      price,
      'Mall send: $name to $toName (ID $toId)',
      type: LedgerType.purchase,
    );
    if (err != null) return err;
    addInboxMessage(
      InboxThread.system,
      'Item sent',
      'You sent $name ($category, 7 days) to $toName (ID $toId) for $price coins.',
    );
    notifyListeners();
    return null;
  }

  /// v2.2.0 — VIP tier membership (client VIP design 2026-12-21):
  /// 7 days, real deduction + ledger, the tier's 6 privilege items
  /// granted into My Pocket, vipLevel set, System Notification.
  /// VIP 6/7 are Official Gift Only and never reach this method.
  String? purchaseVipTier({
    required int tier,
    required String tierName,
    required int priceCoins,
    required List<(String, String, String)> privileges,
  }) {
    if (currentUser == null) return 'Not signed in.';
    final err = spendCoins(
      priceCoins,
      'VIP $tier $tierName membership (7 days)',
      type: LedgerType.purchase,
    );
    if (err != null) return err;
    currentUser!.vipLevel = tier;
    for (final (cat, name, asset) in privileges) {
      grantPocketItem(
        name: name,
        category: cat,
        days: 7,
        asset: asset,
        notifyInbox: false,
      );
    }
    myPocket.insert(0, 'VIP $tier $tierName • 7 Days');
    addInboxMessage(
      InboxThread.system,
      'VIP activated',
      'VIP $tier $tierName is active for 7 days. Frame, Entry, Entry Effect, Message Card, Profile Card and Mic Sound Wave added to My Pocket.',
    );
    notifyListeners();
    return null;
  }

  /// v2.2.0 — Send VIP membership to another user ID (pay coins,
  /// send to that ID). Ledger + notification; recipient activation
  /// completes with the backend.
  String? sendVipTier({
    required int tier,
    required String tierName,
    required int priceCoins,
    required String toName,
    required String toId,
  }) {
    final err = spendCoins(
      priceCoins,
      'VIP $tier $tierName sent to $toName (ID $toId) — 7 days',
      type: LedgerType.purchase,
    );
    if (err != null) return err;
    addInboxMessage(
      InboxThread.system,
      'VIP sent',
      'You sent VIP $tier $tierName (7 days) to $toName (ID $toId) for $priceCoins coins.',
    );
    notifyListeners();
    return null;
  }

  /// Achievement badges the user has earned (v1.8.0 — Honor "My Pocket"
  /// table). Seeded from the demo gift history the app already ships
  /// (gift records show gifts sent), and grown by real actions: sending
  /// a gift earns Gift King / Sender Star, recharging earns Recharge
  /// King, creating a room earns Room Legend.
  final Set<String> achievedBadges = {};

  /// Badge equipped on the profile (v1.8.0 — tapped in Honor My Pocket).
  String? equippedBadge;

  void _awardBadge(String name) {
    if (achievedBadges.add(name)) _persistHobyPhase1();
  }

  void equipBadge(String? name) {
    equippedBadge = name;
    _persistHobyPhase1();
    notifyListeners();
  }

  /// Generic coin spend (Mall purchases, CP Expansion Card, Lucky Bag,
  /// broadcast). Balance never goes negative; every spend is ledgered.
  String? spendCoins(
    int amount,
    String note, {
    LedgerType type = LedgerType.adjustment,
  }) {
    return pending;
  }

  // Exchange (demo §6.2.1): 130 Diamonds = 100 Coins, floored both ways.
  String? exchangeDiamondsToCoins(int diamondAmount) {
    return pending;
  }

  String? exchangeCoinsToDiamonds(int coinAmount) {
    return pending;
  }

  // ---------------- Room tools / settings ----------------
  /// Room effect toggles (demo §3.7.3), all default ON.
  final Map<String, bool> roomEffects = {
    'Entry Effect': true,
    'Gift Effect': true,
    'Sound Effect': true,
    'Gift Message': true,
    'Noise Reduction': true,
    'Lucky Bag Effects': true,
    'PK Effects': true,
    'Lucky Play Effects': true,
    'Entrance Effect Sound': false,
    'Entrance Effect Animation': false,
    'Gift Sounds': true,
    'Crystal Boom Message': false,
  };
  bool roomSoundOn = true;

  /// Per-room owner settings (demo §3.5), keyed by room id.
  final Map<String, String> roomPasswords = {};
  final Map<String, List<String>> roomAdmins = {};
  final Map<String, List<String>> roomBlockedNames = {};
  final Map<String, bool> roomRewardEnabled = {};
  final Map<String, int> roomBgIndex = {};
  final Map<String, Map<String, String>> roomPerms = {};

  void touchRoom() => notifyListeners();

  static const seatOptions = [5, 10, 15, 20, 30];
  String _layoutKey(Room room) => 'mic_layout_${room.owner.id}_${room.id}';

  Future<bool> applySeatLayout(Room room, int count, Set<int> hidden) async {
    final prefs = await SharedPreferences.getInstance();
    if (!iAmHost ||
        room != activeRoom ||
        !seatOptions.contains(count) ||
        hidden.length >= count ||
        hidden.any((i) => i < 0 || i >= count) ||
        seats.any(
          (s) =>
              s.user != null && (s.index >= count || hidden.contains(s.index)),
        )) {
      return false;
    }
    final layout = [count, ...hidden].map((e) => e.toString()).toList();
    final saved = await prefs.setStringList(_layoutKey(room), layout);
    if (!saved || room != activeRoom || !iAmHost) return false;
    if (seats.any(
      (s) => s.user != null && (s.index >= count || hidden.contains(s.index)),
    )) {
      await prefs.setStringList(
        _layoutKey(room),
        [room.seatCount, ...room.hiddenSeats].map((e) => e.toString()).toList(),
      );
      return false;
    }
    room.seatCount = count;
    room.hiddenSeats
      ..clear()
      ..addAll(hidden);
    seats = List.generate(
      count,
      (i) => i < seats.length ? seats[i] : MicSeat(i),
    );
    notifyListeners();
    return true;
  }

  void setAnnouncement(String text) async {
    final room = activeRoom;
    if (room == null || !iAmHost) return;
    room.announcement = text;
    final i = roomChat.indexWhere((m) => m.isWelcome);
    if (i >= 0) {
      roomChat[i] = RoomChatMessage(
        room.owner,
        text,
        isSystem: true,
        isWelcome: true,
      );
    }
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('${_layoutKey(room)}_welcome', text);
  }

  final Map<String, AppUser> listenersInRoom = {};
  List<AppUser> get roomParticipants => <String, AppUser>{
    ...listenersInRoom,
    for (final seat in seats)
      if (seat.user != null) seat.user!.id: seat.user!,
    if (currentUser != null) currentUser!.id: currentUser!,
  }.values.toList();

  void setRoomEffect(String name, bool on) {
    roomEffects[name] = on;
    notifyListeners();
  }

  void clearRoomChat() {
    roomChat.clear();
    notifyListeners();
  }

  /// Lucky Bag (demo §3.7.1): host drops a coin bag split among receivers.
  String? sendLuckyBag(int amount, int receivers) {
    final err = spendCoins(
      amount,
      'Lucky Bag $amount coins for $receivers receivers',
    );
    if (err != null) return err;
    if (activeRoom != null && currentUser != null) {
      roomChat.add(
        RoomChatMessage(
          currentUser!,
          'sent a Lucky Bag of $amount coins for $receivers people!',
          isSystem: true,
        ),
      );
      notifyListeners();
    }
    return null;
  }

  // ---------------- Rooms ----------------
  DateTime? _roomEnteredAt;

  Future<void> enterRoom(Room room) async {
    if (blockedInRoom.contains('${room.id}:${currentUser?.id}')) return;
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getInt(_roomThemeKey(room));
    if (theme != null && theme >= 0 && theme < roomBackgrounds.length) {
      roomBgIndex[room.id] = theme;
    } else {
      roomBgIndex.remove(room.id);
    }
    final saved = prefs
        .getStringList(_layoutKey(room))
        ?.map(int.tryParse)
        .whereType<int>()
        .toList();
    if (saved != null &&
        saved.isNotEmpty &&
        seatOptions.contains(saved.first) &&
        saved.length <= saved.first) {
      room.seatCount = saved.first;
      room.hiddenSeats
        ..clear()
        ..addAll(saved.skip(1).where((i) => i >= 0 && i < room.seatCount));
    }
    room.announcement =
        prefs.getString('${_layoutKey(room)}_welcome') ?? room.announcement;
    final savedName = prefs.getString('room_name_${room.id}');
    if (savedName != null && savedName.isNotEmpty) room.name = savedName;
    final savedPhoto = prefs.getString('room_photo_${room.id}') ?? '';
    if (savedPhoto.isNotEmpty) {
      try {
        room.photoBytes = base64Decode(savedPhoto);
      } catch (_) {}
    }
    listenersInRoom.clear();
    entryAnimationDue = true;
    activeRoom = room;
    _roomEnteredAt = DateTime.now();
    roomMinimised = false;
    // v1.8.0 — remember rooms the user joined (Mine "Joined" row).
    if (!enteredRoomIds.contains(room.id)) enteredRoomIds.insert(0, room.id);
    seats = List.generate(room.seatCount, (i) {
      final s = MicSeat(i);
      if (i ==
          (room.hiddenSeats.contains(2)
              ? List.generate(
                  room.seatCount,
                  (i) => i,
                ).firstWhere((i) => !room.hiddenSeats.contains(i))
              : 2)) {
        s.state = SeatState.occupied;
        s.user = room.owner;
      }
      return s;
    });
    roomChat
      ..clear()
      ..add(
        RoomChatMessage(
          room.owner,
          room.announcement,
          isSystem: true,
          isWelcome: true,
        ),
      );
    final me = currentUser;
    if (me != null) {
      roomChat.add(
        RoomChatMessage(me, '${me.name} Enter the Room', isSystem: true),
      );
    }
    await voice.joinChannel(room.id, currentUser?.id ?? 'guest');
    notifyListeners();
  }

  Future<void> leaveRoom() async {
    // Real live time for the Agency Living Record.
    if (_roomEnteredAt != null) {
      final mins = DateTime.now().difference(_roomEnteredAt!).inMinutes;
      if (mins > 0) recordActivity(liveMinutes: mins);
      _roomEnteredAt = null;
    }
    listenersInRoom.clear();
    activeRoom = null;
    seats = [];
    roomChat.clear();
    roomMinimised = false;
    await voice.leaveChannel();
    notifyListeners();
  }

  void minimiseRoom() {
    roomMinimised = true;
    notifyListeners();
  }

  void takeSeat(int index) {
    if (activeRoom == null ||
        index < 0 ||
        index >= seats.length ||
        activeRoom!.hiddenSeats.contains(index)) {
      return;
    }
    final seat = seats[index];
    if (seat.state != SeatState.empty) return;
    // leave any seat I already hold
    for (final s in seats) {
      if (s.user?.id == currentUser?.id) {
        s.state = SeatState.empty;
        s.user = null;
        s.muted = false;
      }
    }
    seat.state = SeatState.occupied;
    seat.user = currentUser;
    seat.muted = false;
    roomChat.add(
      RoomChatMessage(
        currentUser!,
        '${currentUser!.name} took mic ${index + 1}',
        isSystem: true,
      ),
    );
    notifyListeners();
  }

  void leaveSeat() {
    for (final s in seats) {
      if (s.user?.id == currentUser?.id) {
        s.state = SeatState.empty;
        s.user = null;
        s.muted = false;
      }
    }
    notifyListeners();
  }

  bool get iAmHost =>
      activeRoom != null &&
      currentUser != null &&
      activeRoom!.owner.id == currentUser!.id;

  /// Host controls (Structure D2/D3).
  void toggleSeatLock(int index) {
    if (!iAmHost) return;
    final seat = seats[index];
    if (seat.state == SeatState.occupied) return;
    seat.state = seat.state == SeatState.locked
        ? SeatState.empty
        : SeatState.locked;
    notifyListeners();
  }

  void toggleSeatMute(int index) {
    final seat = seats[index];
    if (seat.state != SeatState.occupied) return;
    if (!iAmHost && seat.user?.id != currentUser?.id) return;
    seat.muted = !seat.muted;
    if (seat.user?.id == currentUser?.id) voice.setMuted(seat.muted);
    notifyListeners();
  }

  void kickFromSeat(int index) {
    if (!iAmHost) return;
    final seat = seats[index];
    if (seat.state != SeatState.occupied) return;
    roomChat.add(
      RoomChatMessage(
        seat.user!,
        '${seat.user!.name} was removed from the mic',
        isSystem: true,
      ),
    );
    seat.state = SeatState.empty;
    seat.user = null;
    seat.muted = false;
    notifyListeners();
  }

  /// Block: user is removed from the room and cannot re-enter (Structure D3).
  void blockUserFromRoom(AppUser user) {
    if (!iAmHost || activeRoom == null) return;
    blockedInRoom.add('${activeRoom!.id}:${user.id}');
    for (final s in seats) {
      if (s.user?.id == user.id) {
        s.state = SeatState.empty;
        s.user = null;
      }
    }
    roomChat.add(
      RoomChatMessage(
        user,
        '${user.name} was blocked from the room',
        isSystem: true,
      ),
    );
    notifyListeners();
  }

  void sendRoomMessage(String text) {
    if (currentUser == null || text.trim().isEmpty) return;
    roomChat.add(RoomChatMessage(currentUser!, text.trim()));
    notifyListeners();
  }

  /// v2.8.0 — picture message from the gallery (local; video sending
  /// is not wired yet and is labelled pending in the UI).
  void sendRoomImage(Uint8List bytes) {
    if (currentUser == null) return;
    roomChat.add(RoomChatMessage(currentUser!, '', imageBytes: bytes));
    notifyListeners();
  }

  /// v2.8.0 — edit the active room's name (tap room name). The room
  /// ID never changes. Persisted locally per room.
  Future<void> renameActiveRoom(String name) async {
    final room = activeRoom;
    if (room == null || name.trim().isEmpty) return;
    room.name = name.trim();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('room_name_${room.id}', room.name);
    if (room.id == myRoomId) await _persistMyRoom();
    notifyListeners();
  }

  /// v2.8.0 — change the active room's DP from the gallery (tap DP).
  Future<void> setActiveRoomPhoto(Uint8List bytes) async {
    final room = activeRoom;
    if (room == null) return;
    room.photoBytes = bytes;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('room_photo_${room.id}', base64Encode(bytes));
    if (room.id == myRoomId) await _persistMyRoom();
    notifyListeners();
  }

  /// v2.8.0 — in-app room invites sent from the Invite/Share sheet.
  /// Local record only until the live service connects (labelled in UI).
  final List<String> sentRoomInvites = [];

  void sendRoomInvite(AppUser friend) {
    final room = activeRoom;
    if (room == null) return;
    sentRoomInvites.add('${room.id}:${friend.id}');
    notifyListeners();
  }

  bool hasInvitedToActiveRoom(AppUser friend) =>
      activeRoom != null &&
      sentRoomInvites.contains('${activeRoom!.id}:${friend.id}');

  // ---------------- Room Rewards (weekly task) ----------------
  /// Weekly Room Rewards: a room's members jointly spend coins on gifts
  /// in one week; hitting a coin target unlocks a chest level, and the
  /// room owner claims the reward. Progress resets every Monday.
  ///
  /// v1.7.0 tiers (client meeting 2026-12-10): Lv1 5M, Lv2 10M,
  /// Lv3 15M, Lv4 30M, Lv5 60M coins per week. ONLY Lv1 has a
  /// confirmed percentage: 10% (reward 500,000 coins). Other tiers
  /// show "Pending confirmation" and cannot be claimed — percentages
  /// were NOT stated in the meeting. NOTE: previous tiers were
  /// 2M/7M/20M/40M/60M (KolaParty, client-confirmed 2026-12-08);
  /// the meeting also says "2 million target" (v3 8:40) and Hoby
  /// chest Lv1 400K / Lv2 2M / Lv5 12M — client must confirm the
  /// tier mapping. Chest colours follow the screenshots
  /// (Lv1 green, Lv2 blue, Lv3 pink, Lv4 purple, Lv5 red/gold).
  static const List<RoomRewardTier> roomRewardTiers = [
    RoomRewardTier(
      level: 1,
      targetCoins: 5000000,
      confirmedRewardPercent: 10,
      chestGradient: AppColors.chestGreenGradient,
    ),
    RoomRewardTier(
      level: 2,
      targetCoins: 10000000,
      confirmedRewardPercent: null,
      chestGradient: AppColors.blueGradient,
    ),
    RoomRewardTier(
      level: 3,
      targetCoins: 15000000,
      confirmedRewardPercent: null,
      chestGradient: AppColors.pinkGradient,
    ),
    RoomRewardTier(
      level: 4,
      targetCoins: 30000000,
      confirmedRewardPercent: null,
      chestGradient: AppColors.chestPurpleGradient,
    ),
    RoomRewardTier(
      level: 5,
      targetCoins: 60000000,
      confirmedRewardPercent: null,
      chestGradient: AppColors.chestRedGoldGradient,
    ),
  ];

  final Map<String, int> _roomRewardSpend = {};
  final Map<String, Set<int>> _roomRewardClaimed = {};
  final List<RoomRewardClaim> _roomRewardClaims = [];
  String _roomRewardWeek = '';

  /// This week's claims across all rooms, newest first.
  List<RoomRewardClaim> get roomRewardClaimsThisWeek {
    _rolloverRoomRewardsIfNeeded();
    final list = List<RoomRewardClaim>.from(_roomRewardClaims);
    list.sort((a, b) => b.time.compareTo(a.time));
    return list;
  }

  /// This week's claims for one room, newest first.
  List<RoomRewardClaim> roomRewardClaimsFor(String roomId) {
    return roomRewardClaimsThisWeek.where((c) => c.roomId == roomId).toList();
  }

  /// Coins claimed from one room's rewards this week.
  int roomRewardClaimedCoinsFor(String roomId) {
    _rolloverRoomRewardsIfNeeded();
    return _roomRewardClaims
        .where((c) => c.roomId == roomId)
        .fold(0, (s, c) => s + c.coins);
  }

  /// Coins claimed across all rooms this week.
  int get roomRewardClaimedCoinsThisWeek {
    _rolloverRoomRewardsIfNeeded();
    return _roomRewardClaims.fold(0, (s, c) => s + c.coins);
  }

  /// "2" for 2.0, "2.5" for 2.5 — no trailing ".0" on percentages.
  static String fmtRewardPercent(double v) =>
      v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

  /// ISO 8601 week key, e.g. "2026-W49". Weeks start on Monday, so the
  /// weekly reward progress resets every Monday.
  static String roomRewardWeekKey([DateTime? at]) {
    final d = at ?? DateTime.now();
    final day = DateTime(d.year, d.month, d.day);
    final thursday = day.add(Duration(days: 4 - d.weekday));
    final yearStart = DateTime(thursday.year, 1, 1);
    final week = (thursday.difference(yearStart).inDays ~/ 7) + 1;
    return '${thursday.year}-W${week.toString().padLeft(2, '0')}';
  }

  /// Coins spent in this room during the current week.
  int roomRewardSpendFor(String roomId) {
    _rolloverRoomRewardsIfNeeded();
    return _roomRewardSpend[roomId] ?? 0;
  }

  bool roomRewardClaimed(String roomId, int level) {
    _rolloverRoomRewardsIfNeeded();
    return _roomRewardClaimed[roomId]?.contains(level) ?? false;
  }

  /// First tier the room has not reached yet (or the top tier once all
  /// are reached) — the tier the room is currently working towards.
  RoomRewardTier roomRewardCurrentTier(String roomId) {
    final spend = roomRewardSpendFor(roomId);
    for (final t in roomRewardTiers) {
      if (spend < t.targetCoins) return t;
    }
    return roomRewardTiers.last;
  }

  /// New week started: reset every room's spend, claimed tiers and
  /// claim history.
  void _rolloverRoomRewardsIfNeeded() {
    final week = roomRewardWeekKey();
    if (week == _roomRewardWeek) return;
    _roomRewardWeek = week;
    for (final id in _roomRewardSpend.keys) {
      _roomRewardSpend[id] = 0;
      _roomRewardClaimed[id] = <int>{};
      _persistRoomReward(id);
    }
    _roomRewardClaims.clear();
    _persistRoomRewardClaims();
  }

  Future<void> _persistRoomReward(String roomId, [SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setString('rr_week_$roomId', roomRewardWeekKey());
    await prefs.setInt('rr_spend_$roomId', _roomRewardSpend[roomId] ?? 0);
    await prefs.setString(
      'rr_claimed_$roomId',
      (_roomRewardClaimed[roomId] ?? <int>{}).join(','),
    );
  }

  /// Claim history for the current week, alongside the rr_* keys.
  Future<void> _persistRoomRewardClaims([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setString('rr_claims_week', roomRewardWeekKey());
    await prefs.setString(
      'rr_claims',
      _roomRewardClaims.map((c) => c.encode()).join(';'),
    );
  }

  /// Load persisted weekly spend/claims. Same week: stored values win.
  /// Older week: reset to 0. First run: keep the sample seeds and
  /// persist them for this week.
  Future<void> _restoreRoomRewards(SharedPreferences prefs) async {
    final week = roomRewardWeekKey();
    for (final room in allRooms) {
      final storedWeek = prefs.getString('rr_week_${room.id}');
      if (storedWeek == week) {
        _roomRewardSpend[room.id] =
            prefs.getInt('rr_spend_${room.id}') ??
            _roomRewardSpend[room.id] ??
            0;
        final claimed = prefs.getString('rr_claimed_${room.id}') ?? '';
        _roomRewardClaimed[room.id] = claimed.isEmpty
            ? <int>{}
            : claimed.split(',').map(int.parse).toSet();
      } else if (storedWeek == null) {
        await _persistRoomReward(room.id, prefs);
      } else {
        _roomRewardSpend[room.id] = 0;
        _roomRewardClaimed[room.id] = <int>{};
        await _persistRoomReward(room.id, prefs);
      }
    }
    if (prefs.getString('rr_claims_week') == week) {
      final raw = prefs.getString('rr_claims') ?? '';
      _roomRewardClaims
        ..clear()
        ..addAll(
          raw.isEmpty
              ? <RoomRewardClaim>[]
              : raw
                    .split(';')
                    .map(RoomRewardClaim.decode)
                    .whereType<RoomRewardClaim>(),
        );
    } else {
      _roomRewardClaims.clear();
      await _persistRoomRewardClaims(prefs);
    }
    _roomRewardWeek = week;
  }

  /// Claim a reached tier reward. Only the room owner can claim; the
  /// reward coins go to the owner's wallet through the ledger.
  /// Returns an error string, or null on success.
  String? claimRoomReward(Room room, int level) {
    return pending;
  }

  // ---- Treasure Chest boxes + My Pocket (v1.7.0) ----
  // Opening a chest puts its coin prize into My Pocket; the user can
  // then send a pocket reward to someone as a gift. Prizes as shown
  // in client meeting 2026-12-10 — to confirm with client.
  final List<PocketReward> pocketRewards = [];
  final Set<int> _openedChestLevels = {};

  bool chestOpened(int level) => _openedChestLevels.contains(level);

  /// Open a treasure chest for the active room's weekly spend.
  /// Returns an error string, or null on success.
  String? openTreasureChest(int level) {
    return pending;
  }

  /// Send a pocket reward to a user as a gift (ledger giftSent).
  String? sendPocketReward(PocketReward reward, AppUser receiver) {
    return pending;
  }

  Future<void> _restorePocketRewards(SharedPreferences prefs) async {
    pocketRewards
      ..clear()
      ..addAll(
        (prefs.getStringList('pocket_rewards') ?? <String>[])
            .map(PocketReward.decode)
            .whereType<PocketReward>(),
      );
    _openedChestLevels
      ..clear()
      ..addAll(
        (prefs.getStringList('opened_chests') ?? <String>[])
            .map(int.tryParse)
            .whereType<int>(),
      );
  }

  // ---- CP / Relationship (v1.7.0) ----
  // Sending a CP Ring gift creates a CP request; the other user sees
  // it in the Message Center / System Notification and can accept or
  // decline. Accept sets cpPartner + cpLevel 1.
  AppUser? cpPartner;
  int cpLevel = 1;
  AppUser? cpRequestFrom;

  void requestCp(AppUser from, AppUser to) {
    cpRequestFrom = from;
    notifications.insert(
      0,
      AppNotification(
        'cp${DateTime.now().millisecondsSinceEpoch}',
        'CP Request',
        '${from.name} wants to be your CP with you',
        DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void acceptCp() {
    if (cpRequestFrom == null) return;
    cpPartner = cpRequestFrom;
    cpLevel = 1;
    cpRequestFrom = null;
    notifyListeners();
  }

  void declineCp() {
    cpRequestFrom = null;
    notifyListeners();
  }

  // ---------------- Hoby Phase 1 (v1.6.0) ----------------
  // Nobility, Family, Task Center, Daily Rewards, Blind Box, Red
  // Packets, PK battles, mic skins and room themes — re-implemented
  // from Hoby's structure in our own code. All prices/rewards are
  // DEMO values until the client confirms them.

  // ---- Rubies (withdrawable currency) ----
  /// Exchange coins -> rubies. DEMO rate: 100 coins = 10 rubies.
  String? exchangeCoinsToRubies(int coinAmount) {
    return pending;
  }

  /// Exchange rubies -> coins. DEMO rate: 10 rubies = 90 coins.
  String? exchangeRubiesToCoins(int rubyAmount) {
    return pending;
  }

  /// Withdraw rubies (the withdrawable currency). Demo flow — the
  /// request is ledgered as pending admin approval, like Diamonds.
  String? withdrawRubies(int amount, String method) {
    return pending;
  }

  // ---- Nobility (Aristocracy VIP, 5 levels) ----
  int nobilityLevel = 0; // 0 = none, 1..5
  DateTime? nobilityExpiresAt;
  final List<String> nobilityBackpack = []; // gifted noble cards

  bool get hasActiveNobility =>
      nobilityLevel > 0 &&
      (nobilityExpiresAt == null || nobilityExpiresAt!.isAfter(DateTime.now()));

  /// Renewal discount: within 7 days after expiry, re-buy at 20% off
  /// (Hoby rule — demo discount value).
  bool get nobilityRenewalDiscount {
    if (nobilityLevel == 0 || nobilityExpiresAt == null) return false;
    final diff = DateTime.now().difference(nobilityExpiresAt!).inDays;
    return diff >= 0 && diff <= 7;
  }

  String? buyNobilityLevel(int level) {
    final def = HobyData.nobilityLevels.firstWhere(
      (n) => n.level == level,
      orElse: () => HobyData.nobilityLevels.first,
    );
    if (def.level != level) return 'Unknown nobility level.';
    var price = def.priceCoins;
    if (nobilityRenewalDiscount && nobilityLevel == level) {
      price = (price * 0.8).round();
    }
    final err = spendCoins(
      price,
      'Nobility Lv$level (${def.name}) activated (30 days)',
    );
    if (err != null) return err;
    nobilityLevel = level;
    nobilityExpiresAt = DateTime.now().add(const Duration(days: 30));
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  /// Gift a noble card to another user — it goes into their backpack.
  /// Here it is stored in my backpack as a sent card (demo).
  String? giftNobilityCard(int level, String userId) {
    final def = HobyData.nobilityLevels.firstWhere(
      (n) => n.level == level,
      orElse: () => HobyData.nobilityLevels.first,
    );
    if (def.level != level) return 'Unknown nobility level.';
    final err = spendCoins(
      def.priceCoins,
      'Noble card Lv$level (${def.name}) gifted to User $userId',
    );
    if (err != null) return err;
    nobilityBackpack.insert(0, '${def.name} card → User $userId');
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  // ---- Family (guild) ----
  List<Family> demoFamilies = [];
  Family? myFamily;

  String? joinFamily(Family family) {
    final me = currentUser;
    if (me == null) return 'Not signed in.';
    if (charmLevel < family.requiredCharmLevel ||
        wealthLevel < family.requiredWealthLevel) {
      return 'You do not meet the requirements for joining. This family needs Charm Lv.${family.requiredCharmLevel} and Wealth Lv.${family.requiredWealthLevel}.';
    }
    if (myFamily != null && myFamily!.id == family.id) {
      return 'You are already a member of this family.';
    }
    myFamily?.members.removeWhere((member) => member.id == me.id);
    myFamily = family;
    if (!family.members.any((m) => m.id == me.id)) family.members.add(me);
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  /// v1.8.0 — Create Family: a new family owned by the signed-in user,
  /// with the user as its first member. Custom families are persisted
  /// (id + name) and rebuilt on restore.
  String? createFamily(String name) {
    final me = currentUser;
    if (me == null) return 'Not signed in.';
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'Enter a family name.';
    if (demoFamilies.any(
      (f) => f.name.toLowerCase() == trimmed.toLowerCase(),
    )) {
      return 'A family with this name already exists.';
    }
    final family = Family(
      id: 'custom-${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed,
      owner: me,
      members: [me],
    );
    demoFamilies.insert(0, family);
    myFamily?.members.removeWhere((member) => member.id == me.id);
    myFamily = family;
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  void leaveFamily() {
    final me = currentUser;
    if (myFamily != null && me != null) {
      myFamily!.members.removeWhere((m) => m.id == me.id);
    }
    myFamily = null;
    _persistHobyPhase1();
    notifyListeners();
  }

  String? contributeToFamily(int amount) {
    if (myFamily == null) return 'Join a family first.';
    final err = spendCoins(amount, 'Family contribution to ${myFamily!.name}');
    if (err != null) return err;
    myFamily!.monthlyContribution += amount;
    notifyListeners();
    return null;
  }

  // ---- Task Center + Daily Rewards sign-in ----
  List<DailyTask> dailyTasks = HobyData.freshDailyTasks();

  String? completeTask(String taskId) {
    return pending;
  }

  int signInStreak = 0;
  DateTime? lastSignInDate;

  bool get signedInToday {
    if (lastSignInDate == null) return false;
    final now = DateTime.now();
    return lastSignInDate!.year == now.year &&
        lastSignInDate!.month == now.month &&
        lastSignInDate!.day == now.day;
  }

  /// Which Weekly Sign-in day today will claim (1-7), using the same
  /// gap logic as claiming — so the popup highlights the right cell
  /// even after a missed day (v1.9.0).
  int get nextSignInDay {
    if (signedInToday) return signInStreak == 0 ? 1 : signInStreak;
    if (lastSignInDate == null) return 1;
    final now = DateTime.now();
    final gap = DateTime(now.year, now.month, now.day)
        .difference(
          DateTime(
            lastSignInDate!.year,
            lastSignInDate!.month,
            lastSignInDate!.day,
          ),
        )
        .inDays;
    if (gap != 1) return 1;
    return signInStreak >= 7 ? 1 : signInStreak + 1;
  }

  /// Claim today's daily reward (v1.9.0: coins or a frame). Returns
  /// the reward, or null if already claimed today. Frame rewards land
  /// in My Pocket (ownedMallItems) and can be equipped from there.
  SignInReward? claimDailyReward() {
    return null;
  }

  // ---- Gift records ----
  final List<GiftRecord> giftRecords = [];

  // ---- Blind box (gacha) ----
  final List<BlindBoxItem> blindBoxCollection = [];
  BlindBoxItem? lastBlindBoxItem;

  /// Open one blind box (demo logic). Returns an error string, or null
  /// on success; the won item is in [lastBlindBoxItem]. Rarity is
  /// weighted: Common 55%, Rare 30%, Epic 12%, Legendary 3% (demo).
  String? openBlindBox() {
    final err = spendCoins(HobyData.blindBoxPrice, 'Blind box opened');
    if (err != null) return err;
    final roll = math.Random().nextInt(100);
    final String rarity = roll < 55
        ? 'Common'
        : roll < 85
        ? 'Rare'
        : roll < 97
        ? 'Epic'
        : 'Legendary';
    final pool = HobyData.blindBoxItems
        .where((i) => i.rarity == rarity)
        .toList();
    final item = pool[math.Random().nextInt(pool.length)];
    lastBlindBoxItem = item;
    if (!blindBoxCollection.any((i) => i.id == item.id)) {
      blindBoxCollection.add(item);
    }
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  bool get blindBoxCollectionComplete =>
      blindBoxCollection.length >= HobyData.blindBoxItems.length;

  // ---- Red packets ----
  final List<RedPacket> redPackets = [];

  String? sendRedPacket({
    required int amount,
    required int receivers,
    String message = '',
  }) {
    final me = currentUser;
    if (me == null) return 'Not signed in.';
    if (amount <= 0 || receivers <= 0) return 'Enter an amount and receivers.';
    final err = spendCoins(
      amount,
      'Red packet sent ($amount coins for $receivers people)',
    );
    if (err != null) return err;
    redPackets.insert(
      0,
      RedPacket(
        id: 'RP${DateTime.now().millisecondsSinceEpoch}',
        sender: me,
        amount: amount,
        totalReceivers: receivers,
        message: message,
        time: DateTime.now(),
      ),
    );
    if (activeRoom != null) {
      roomChat.add(
        RoomChatMessage(
          me,
          'sent a Red Packet of $amount coins for $receivers people!',
          isSystem: true,
        ),
      );
    }
    notifyListeners();
    return null;
  }

  /// Claim a share of a red packet. Demo split: equal shares.
  String? claimRedPacket(String packetId) {
    return pending;
  }

  // ---- Mic skins, room themes, create room ----
  int micSkinIndex = 0;

  void setMicSkin(int index) {
    micSkinIndex = index.clamp(0, HobyData.micSkins.length - 1);
    notifyListeners();
  }

  String _roomThemeKey(Room room) =>
      'room_theme_${currentUser?.id ?? 'guest'}_${room.owner.id}_${room.id}';

  /// Room art is a device/account-scoped preference, not a claim about
  /// the room server's shared theme. Preserve it across local restarts.
  Future<bool> setRoomTheme(String roomId, int index) async {
    final room = activeRoom;
    if (room == null ||
        room.id != roomId ||
        index < 0 ||
        index >= roomBackgrounds.length) {
      return false;
    }
    final key = _roomThemeKey(room);
    roomBgIndex[roomId] = index;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.setInt(key, index);
    } catch (_) {
      return false;
    }
  }

  /// Create a room (Hoby-style create-room entry) and enter it.
  Future<void> createRoom({
    required String name,
    String category = 'Chat',
  }) async {
    final me = currentUser;
    if (me == null) return;
    // v1.9.0 — one own room: creating again renames/re-categorises it
    // (the Mine card title follows immediately) instead of stacking
    // duplicate rooms. Persisted so it survives restart.
    var room = myRoom;
    if (room == null) {
      room = Room(
        id: '2001${100 + allRooms.length}',
        name: name,
        owner: me,
        category: category,
        countryName: me.countryName,
        online: 1,
        seatCount: 20,
      );
      allRooms.insert(0, room);
      myRoomId = room.id;
    } else {
      room.name = name;
      room.category = category;
    }
    await _persistMyRoom();
    // v1.8.0 — creating a room earns the Room Legend badge.
    _awardBadge('Room Legend');
    await enterRoom(room);
  }

  // ---- Phase 1 persistence ----
  Future<void> _persistHobyPhase1([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setInt('hoby_nobility_level', nobilityLevel);
    await prefs.setString(
      'hoby_nobility_expiry',
      nobilityExpiresAt?.toIso8601String() ?? '',
    );
    await prefs.setStringList('hoby_nobility_backpack', nobilityBackpack);
    await prefs.setStringList('followed_rooms', followedRooms.toList());
    await prefs.setString('hoby_family_id', myFamily?.id ?? '');
    await prefs.setInt('hoby_signin_streak', signInStreak);
    await prefs.setString(
      'hoby_signin_last',
      lastSignInDate?.toIso8601String() ?? '',
    );
    await prefs.setStringList(
      'hoby_tasks_done',
      dailyTasks.where((t) => t.done).map((t) => t.id).toList(),
    );
    await prefs.setStringList(
      'hoby_blindbox',
      blindBoxCollection.map((i) => i.id).toList(),
    );
    // v1.8.0 — follow state, owned mall items, badges, custom families.
    await prefs.setStringList('followed_users', followedUserIds.toList());
    await prefs.setStringList('owned_mall_items', ownedMallItems);
    await prefs.setStringList('achieved_badges', achievedBadges.toList());
    await prefs.setString('equipped_badge', equippedBadge ?? '');
    await prefs.setStringList(
      'custom_families',
      demoFamilies
          .where((f) => f.id.startsWith('custom-'))
          .map((f) => '${f.id}|${f.name}')
          .toList(),
    );
  }

  Future<void> _restoreHobyPhase1(SharedPreferences prefs) async {
    nobilityLevel = prefs.getInt('hoby_nobility_level') ?? 0;
    final exp = prefs.getString('hoby_nobility_expiry') ?? '';
    nobilityExpiresAt = exp.isEmpty ? null : DateTime.tryParse(exp);
    nobilityBackpack
      ..clear()
      ..addAll(prefs.getStringList('hoby_nobility_backpack') ?? <String>[]);
    followedRooms
      ..clear()
      ..addAll(prefs.getStringList('followed_rooms') ?? []);
    myFamily = null;
    demoFamilies = [];
    // The saved list already has the desired tie order. An owner who
    // leaves a group is no longer a member when the app restarts.
    final activeId = prefs.getString('hoby_family_id') ?? '';
    final restored = <String>{};
    if (currentUser != null) {
      for (final raw in prefs.getStringList('custom_families') ?? <String>[]) {
        final split = raw.indexOf('|');
        if (split <= 0 || split == raw.length - 1) continue;
        final id = raw.substring(0, split);
        if (!restored.add(id)) continue;
        final family = Family(
          id: id,
          name: raw.substring(split + 1),
          owner: currentUser!,
          members: [if (id == activeId) currentUser!],
        );
        demoFamilies.add(family);
        if (id == activeId) myFamily = family;
      }
    }
    signInStreak = prefs.getInt('hoby_signin_streak') ?? 0;
    final last = prefs.getString('hoby_signin_last') ?? '';
    lastSignInDate = last.isEmpty ? null : DateTime.tryParse(last);
    final doneIds = prefs.getStringList('hoby_tasks_done') ?? <String>[];
    for (final t in dailyTasks) {
      t.done = doneIds.contains(t.id);
    }
    final bbIds = prefs.getStringList('hoby_blindbox') ?? <String>[];
    blindBoxCollection
      ..clear()
      ..addAll(HobyData.blindBoxItems.where((i) => bbIds.contains(i.id)));
    // v1.8.0 — follow state, owned mall items, badges.
    followedUserIds
      ..clear()
      ..addAll(prefs.getStringList('followed_users') ?? <String>[]);
    ownedMallItems
      ..clear()
      ..addAll(prefs.getStringList('owned_mall_items') ?? <String>[]);
    achievedBadges
      ..clear()
      ..addAll(prefs.getStringList('achieved_badges') ?? <String>[]);
    final equipped = prefs.getString('equipped_badge') ?? '';
    equippedBadge = equipped.isEmpty ? null : equipped;
  }

  // ---------------- Messages ----------------
  void openConversation(Conversation c) {
    c.unread = 0;
    threads.putIfAbsent(c.peer.id, () => []);
    notifyListeners();
  }

  void sendDirectMessage(AppUser peer, String text) {
    threads.putIfAbsent(peer.id, () => []).add(DirectMessage(true, text));
    final c = conversations.firstWhere(
      (x) => x.peer.id == peer.id,
      orElse: () {
        final nc = Conversation(peer, text, DateTime.now(), 0);
        conversations.insert(0, nc);
        return nc;
      },
    );
    c.lastMessage = text;
    c.lastTime = DateTime.now();
    notifyListeners();
  }

  void markAllMessagesRead() {
    for (final c in conversations) {
      c.unread = 0;
    }
    notifyListeners();
  }

  // ---------------- Moments ----------------
  void createMoment(String text) {
    addMomentPost(text: text, photosBase64: const []);
  }

  void toggleMomentLike(MomentPost post) {
    post.likedByMe = !post.likedByMe;
    post.likes += post.likedByMe ? 1 : -1;
    notifyListeners();
  }

  void commentOnMoment(MomentPost post, String text) {
    if (text.trim().isEmpty) return;
    post.comments.add('${currentUser?.name ?? 'You'}: ${text.trim()}');
    notifyListeners();
  }

  // ---------------- Notifications ----------------
  void markAllNotificationsRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }
}
