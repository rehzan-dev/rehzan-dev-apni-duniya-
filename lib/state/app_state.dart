import 'dart:convert';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../theme/app_theme.dart';
import '../data/seed.dart';
import '../data/hoby_data.dart';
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
  static const double exchangeRate = 0.20; // gift value -> host points ("Exchange" on the Salary Sheet)
  // v1.9.0 — salary amounts come from the client's new sheet tiers
  // (lib/data/salary.dart, printed values verbatim).

  final VoiceService voice = LocalVoiceService();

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
  final List<AppUser> users = Seed.topUsers();
  final List<Room> allRooms = [];
  final List<AppEvent> events = Seed.events();
  final List<AppNotification> notifications = [];
  final List<Conversation> conversations = [];
  final Map<String, List<DirectMessage>> threads = {};
  final List<MomentPost> moments = [];

  // Room session
  Room? activeRoom;
  List<MicSeat> seats = [];
  final List<RoomChatMessage> roomChat = [];
  final Set<String> blockedInRoom = {};
  bool roomMinimised = false;

  // Agency
  Agency? myAgency;
  HostRecord? myHostRecord;

  // ---- PK Manager (client request, 2026-12-08; KolaParty operator page) ----
  // The Manager page is visible ONLY to a user with PK Manager access.
  // DEMO ONLY: there are no real manager accounts yet, so a switch in
  // Settings ("Demo: PK Manager access") turns this on for testing.
  // Real accounts must control this flag once the backend exists.
  bool isPkManager = false;

  /// Agencies the manager oversees (demo: the single seeded agency).
  List<Agency> get managerAgencies => myAgency == null ? <Agency>[] : <Agency>[myAgency!];

  Future<void> setPkManager(bool v) async {
    isPkManager = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('pk_manager', v);
    notifyListeners();
  }

  // ---- Coin Seller role (v1.9.0, client 2026-12-14) ----
  // The Manager / Coin Seller / Agency options show ONLY to users who
  // achieve the role / are officially permitted — never to ordinary
  // users. Until the backend assigns roles, Settings Demo switches
  // simulate the official permission (same pattern as PK Manager).
  bool isCoinSeller = false;

  Future<void> setCoinSeller(bool v) async {
    isCoinSeller = v;
    if (currentUser != null) currentUser!.isCoinSeller = v;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('coin_seller', v);
    notifyListeners();
  }

  /// Agency option visibility: agency owners and joined hosts only.
  bool get canSeeAgency =>
      currentUser != null && (currentUser!.isAgencyOwner || joinedAgencyId != null);

  // ---- Joined agency (v1.9.0 Your Agency Room) ----
  // Demo: the signed-in host persona has joined Mahwish Agency, so the
  // Your Agency Room card has a real destination. Joining another
  // agency (Me → Join Agency → Apply) updates this and persists.
  String? joinedAgencyId = 'AG-501';
  String joinedAgencyName = 'Mahwish Agency';

  Future<void> joinAgency(String id, String name) async {
    joinedAgencyId = id;
    joinedAgencyName = name;
    if (currentUser != null) {
      currentUser!.agencyId = id;
      currentUser!.agencyName = name;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('joined_agency_id', id);
    await prefs.setString('joined_agency_name', name);
    notifyListeners();
  }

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
    await prefs.setString('my_room_photo',
        room?.photoBytes == null ? '' : base64Encode(room!.photoBytes!));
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
  // Demo ledger for the seller persona; reference-image numbers are
  // sample data, so these start from the sample and every transfer /
  // top-up the seller makes is recorded here for real.
  int sellerBalance = 100000;
  int sellerTotalPurchase = 230000;
  int sellerTotalSell = 130000;
  int sellerTotalIncome = 19500;
  final List<({DateTime time, String userId, int coins})> sellerTransfers = [];

  /// v2.0.0 — reference record rows from the client's Coin Seller
  /// Dashboard image (sample data until the backend exists).
  static final List<({DateTime time, String userId, int coins})>
      sellerSampleTransfers = [
    (time: DateTime(2026, 6, 29, 14, 25, 36), userId: '6898', coins: 300000),
    (time: DateTime(2026, 6, 24, 11, 18, 50), userId: '6460', coins: 500010),
    (time: DateTime(2026, 6, 24, 10, 45, 20), userId: '6460', coins: 1000000),
    (time: DateTime(2026, 6, 24, 9, 32, 17), userId: '6460', coins: 500000),
    (time: DateTime(2026, 6, 24, 8, 20, 10), userId: '6460', coins: 500000),
    (time: DateTime(2026, 6, 23, 16, 15, 22), userId: '6460', coins: 300000),
    (time: DateTime(2026, 6, 23, 13, 50, 11), userId: '6460', coins: 1000000),
    (time: DateTime(2026, 6, 23, 12, 30, 5), userId: '6460', coins: 500000),
    (time: DateTime(2026, 6, 22, 11, 20, 36), userId: '6460', coins: 500000),
    (time: DateTime(2026, 6, 22, 9, 10, 24), userId: '6460', coins: 300000),
  ];

  String? sellerTransfer(String userId, int amount) {
    if (userId.trim().isEmpty) return 'Enter the user ID.';
    if (amount <= 0) return 'Enter a valid coin amount.';
    if (amount > sellerBalance) return 'Not enough balance.';
    sellerBalance -= amount;
    sellerTotalSell += amount;
    sellerTransfers.insert(0, (time: DateTime.now(), userId: userId.trim(), coins: amount));
    _persistSeller();
    notifyListeners();
    return null;
  }

  void sellerTopUp(int amount) {
    if (amount <= 0) return;
    sellerBalance += amount;
    sellerTotalPurchase += amount;
    _persistSeller();
    notifyListeners();
  }

  Future<void> _persistSeller() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('seller_balance', sellerBalance);
    await prefs.setInt('seller_purchase', sellerTotalPurchase);
    await prefs.setInt('seller_sell', sellerTotalSell);
    await prefs.setInt('seller_income', sellerTotalIncome);
    await prefs.setStringList('seller_transfers',
        sellerTransfers.map((t) => '${t.time.toIso8601String()}|${t.userId}|${t.coins}').toList());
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
    await prefs.setStringList('manager_resolved_complaints', resolvedComplaintIds.toList());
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
    await prefs.setString('manager_agency_requests', jsonEncode(managerAgencyRequests));
    await prefs.setString('manager_complaints', jsonEncode(managerComplaints));
  }

  void _restoreManagerDashboard(SharedPreferences prefs) {
    try {
      final a = prefs.getString('manager_agency_requests');
      if (a != null) {
        managerAgencyRequests
          ..clear()
          ..addAll((jsonDecode(a) as List).map((e) => Map<String, dynamic>.from(e as Map)));
      }
      final c = prefs.getString('manager_complaints');
      if (c != null) {
        managerComplaints
          ..clear()
          ..addAll((jsonDecode(c) as List).map((e) => Map<String, dynamic>.from(e as Map)));
      }
    } catch (_) {}
  }

  // Account deletion (7-day permanent rule — Structure Q4)
  DateTime? deletionRequestedAt;

  AppState() {
    allRooms.addAll(Seed.rooms(users));
    _seedSocial();
    // Room Rewards start from the sample progress below; persisted
    // values (same week) replace them in restoreSession().
    _roomRewardSpend.addAll(_roomRewardSampleSpend);
    _roomRewardWeek = roomRewardWeekKey();
  }

  void _seedSocial() {
    // v2.0.0 (client): Apni Duniya Official shows ONLY at the top of
    // the Message tab — the duplicate Official conversation at the
    // bottom of the list is removed.
    conversations.addAll([
      Conversation(users[1], 'Hey, want to join the room tonight?', DateTime.now().subtract(const Duration(minutes: 2)), 3),
      Conversation(users[2], 'Sent you a voice message', DateTime.now().subtract(const Duration(minutes: 15)), 1),
      Conversation(users[3], 'Thanks for the gift!', DateTime.now().subtract(const Duration(hours: 1)), 0),
    ]);
    threads[users[1].id] = [DirectMessage(false, 'Assalam o Alaikum!'), DirectMessage(false, 'Hey, want to join the room tonight?')];
    moments.addAll([
      MomentPost(id: 'm1', author: users[2], text: 'Just hosted an amazing voice chat session! Thank you to everyone who joined #nightchat #music', likes: 1200, gifts: 124, time: DateTime.now().subtract(const Duration(hours: 2)), comments: ['Amazing session!', 'Loved it']),
      MomentPost(id: 'm2', author: users[3], text: 'New gaming room is live now! Join me for PUBG chat', likes: 340, gifts: 18, time: DateTime.now().subtract(const Duration(hours: 5))),
    ]);
    notifications.addAll([
      AppNotification('n1', 'Weekly CP is live', 'Weekly CP ranking has started. Join a room and find your CP!', DateTime.now().subtract(const Duration(hours: 1))),
      AppNotification('n2', 'Recharge bonus', 'Recharge today and get up to 30% bonus coins.', DateTime.now().subtract(const Duration(hours: 3))),
      AppNotification('n3', 'Welcome to Apni Duniya', 'Complete your profile and join your first voice room.', DateTime.now().subtract(const Duration(days: 1)), read: true),
    ]);
    // Demo agency for the signed-in host persona (data visibility rules in Agency Center)
    final owner = users[0];
    myAgency = Agency(id: 'AG-501', name: 'Mahwish Agency', owner: owner, monthlyTarget: 60000000, hosts: [
      HostRecord(users[0], hoursLive: 132, giftsReceived: 24000000, targetGoal: 20000000, salaryCoins: 4800000),
      HostRecord(users[4], hoursLive: 98, giftsReceived: 15000000, targetGoal: 20000000, salaryCoins: 3000000),
      HostRecord(users[6], hoursLive: 76, giftsReceived: 8600000, targetGoal: 20000000, salaryCoins: 1720000),
    ]);
  }

  int get unreadNotifications => notifications.where((n) => !n.read).length;
  int get unreadMessages => conversations.fold(0, (s, c) => s + c.unread);

  // ---------------- v1.8.0 — follow state, joined rooms, Room tab requests ----
  /// Users the signed-in user follows (v1.8.0 — friend profile
  /// Follow/Unfollow, Friends tab). Persisted.
  final Set<String> followedUserIds = {};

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
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('user_name');
    final id = prefs.getString('user_id');
    if (name != null && id != null) {
      currentUser = AppUser(id: id, name: name, avatarSeed: name, level: 12, points: 12560, isHost: true, isAgencyOwner: true, verified: true, charmLevel: 5, wealthLevel: 5);
      coins = prefs.getInt('wallet_coins') ?? 1250;
      diamonds = prefs.getInt('wallet_diamonds') ?? 12400;
      rubies = prefs.getInt('wallet_rubies') ?? 0;
      notifyListeners();
    }
    await _restoreHobyPhase1(prefs);
    isPkManager = prefs.getBool('pk_manager') ?? false;
    isCoinSeller = prefs.getBool('coin_seller') ?? false;
    if (currentUser != null) {
      currentUser!.isCoinSeller = isCoinSeller;
      final photo = prefs.getString('user_photo') ?? '';
      if (photo.isNotEmpty) {
        try { currentUser!.photoBytes = base64Decode(photo); } catch (_) {}
      }
      final jaId = prefs.getString('joined_agency_id');
      if (jaId != null && jaId.isNotEmpty) {
        joinedAgencyId = jaId;
        joinedAgencyName = prefs.getString('joined_agency_name') ?? joinedAgencyName;
        currentUser!.agencyId = joinedAgencyId;
        currentUser!.agencyName = joinedAgencyName;
      }
      // Restore own room (v1.9.0) so Mine card title/DP survive restart.
      final mrName = prefs.getString('my_room_name') ?? '';
      if (mrName.isNotEmpty) {
        final room = Room(
          id: prefs.getString('my_room_id') ?? '2001999',
          name: mrName, owner: currentUser!,
          category: prefs.getString('my_room_category') ?? 'Chat',
          countryName: currentUser!.countryName, online: 1, seatCount: 20,
        );
        final rp = prefs.getString('my_room_photo') ?? '';
        if (rp.isNotEmpty) {
          try { room.photoBytes = base64Decode(rp); } catch (_) {}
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
    sellerTotalPurchase = prefs.getInt('seller_purchase') ?? sellerTotalPurchase;
    sellerTotalSell = prefs.getInt('seller_sell') ?? sellerTotalSell;
    sellerTotalIncome = prefs.getInt('seller_income') ?? sellerTotalIncome;
    sellerTransfers
      ..clear()
      ..addAll((prefs.getStringList('seller_transfers') ?? <String>[]).map((raw) {
        final parts = raw.split('|');
        return (
          time: DateTime.tryParse(parts[0]) ?? DateTime.now(),
          userId: parts.length > 1 ? parts[1] : '',
          coins: parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0,
        );
      }));
    // v2.0.0 — first run: seed the client's reference record rows
    // (sample data, exactly as his Coin Seller Dashboard image) so the
    // complete date/time record shows; real transfers prepend above.
    if (sellerTransfers.isEmpty) {
      sellerTransfers.addAll(sellerSampleTransfers);
    }
    _bannedUserIds
      ..clear()
      ..addAll(prefs.getStringList('banned_users') ?? <String>[]);
    resolvedComplaintIds
      ..clear()
      ..addAll(prefs.getStringList('manager_resolved_complaints') ?? <String>[]);
    _restoreManagerDashboard(prefs);
    await _restoreRoomRewards(prefs);
    await _restorePocketRewards(prefs);
  }

  Future<void> signIn({required String name, String countryName = 'Pakistan', String countryCode = 'PK', Uint8List? photoBytes}) async {
    final id = (1000000 + DateTime.now().millisecondsSinceEpoch % 8999999).toString();
    currentUser = AppUser(
      id: id, name: name, avatarSeed: name, countryName: countryName, countryCode: countryCode,
      level: 1, points: 0, isHost: true, isAgencyOwner: true, charmLevel: 5, wealthLevel: 5,
      photoBytes: photoBytes,
    );
    coins = 1250; // welcome balance so first-run flows (gifts/recharge) work
    diamonds = 0;
    rubies = 0;
    _addLedger(LedgerType.bonus, coinsDelta: 1250, note: 'Welcome bonus');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_name', name);
    if (photoBytes != null) await prefs.setString('user_photo', base64Encode(photoBytes));
    await prefs.setString('user_id', id);
    await _persistWallet(prefs);
    notifyListeners();
  }

  /// Real Google Sign-In (free OAuth). Returns an error message on
  /// failure, or null on success. On Android the OAuth client is found by
  /// package name + upload-keystore SHA-1; on web it needs the Web client
  /// ID in lib/services/google_signin.dart.
  Future<String?> signInWithGoogle() async {
    if (kIsWeb && googleWebClientId.isEmpty) {
      return 'Google sign-in is not set up for web yet — the Web OAuth client ID is missing. Use mobile sign-in for now.';
    }
    try {
      final googleUser = await buildGoogleSignIn().signIn();
      if (googleUser == null) return 'cancelled';
      final name = (googleUser.displayName ?? '').trim();
      final email = googleUser.email;
      final id = (1000000 + DateTime.now().millisecondsSinceEpoch % 8999999).toString();
      currentUser = AppUser(
        id: id, name: name.isEmpty ? email.split('@').first : name, avatarSeed: name,
        countryName: 'Pakistan', countryCode: 'PK', level: 1, points: 0,
        isHost: true, isAgencyOwner: true, charmLevel: 5, wealthLevel: 5,
      );
      coins = 1250; // welcome balance so first-run flows (gifts/recharge) work
      diamonds = 0;
      rubies = 0;
      _addLedger(LedgerType.bonus, coinsDelta: 1250, note: 'Welcome bonus');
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
    currentUser = null;
    await leaveRoom();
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

  void updateProfile({required String name, required String countryName, required String countryCode, required String gender, required String bio, required String birthday}) {
    final me = currentUser;
    if (me == null) return;
    if (name.trim().isNotEmpty) me.name = name.trim();
    me.countryName = countryName;
    me.countryCode = countryCode;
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
    if (currentUser == null) return 'Not signed in.';
    if (coins < costCoins) return 'Not enough coins — please recharge';
    coins -= costCoins;
    currentUser!.vipLevel = level;
    _addLedger(LedgerType.adjustment, coinsDelta: -costCoins, note: 'VIP $level activated (30 days)');
    _persistWallet();
    notifyListeners();
    return null;
  }

  // ---------------- Wallet / ledger ----------------
  Future<void> _persistWallet([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setInt('wallet_coins', coins);
    await prefs.setInt('wallet_diamonds', diamonds);
    await prefs.setInt('wallet_rubies', rubies);
  }

  void _addLedger(LedgerType type, {int coinsDelta = 0, int diamondsDelta = 0, int rubiesDelta = 0, required String note}) {
    ledger.insert(0, LedgerEntry(
      id: 'TX${ledger.length + 1}'.padLeft(8, '0'),
      type: type, coinsDelta: coinsDelta, diamondsDelta: diamondsDelta, rubiesDelta: rubiesDelta,
      note: note, time: DateTime.now(),
    ));
  }

  void recharge(int packageCoins, int rs) {
    coins += packageCoins;
    _addLedger(LedgerType.recharge, coinsDelta: packageCoins, note: 'Recharge $packageCoins coins (Rs $rs)');
    // v1.8.0 — recharging earns the Recharge King badge.
    _awardBadge('Recharge King');
    _persistWallet();
    notifyListeners();
  }

  /// Send a gift. Enforces: balance check (never negative), ledger entries,
  /// host earnings conversion and agency split (Section 22 money flow).
  /// Returns an error string, or null on success.
  String? sendGift({required Gift gift, required AppUser receiver, int quantity = 1}) {
    final cost = gift.coinPrice * quantity;
    if (coins < cost) return 'Not enough coins. Please recharge.';
    coins -= cost;
    _addLedger(LedgerType.giftSent, coinsDelta: -cost, note: 'Sent ${gift.name} x$quantity to ${receiver.name}');
    giftRecords.insert(0, GiftRecord(
      id: 'GR${DateTime.now().millisecondsSinceEpoch}',
      giftName: quantity > 1 ? '${gift.name} x$quantity' : gift.name,
      otherParty: receiver.name, coins: cost, time: DateTime.now(), sent: true,
    ));
    // v1.8.0 — sending a gift earns the Gift King / Sender Star badges
    // (shown in Honor "My Pocket").
    _awardBadge('Gift King');
    _awardBadge('Sender Star');
    // A gift sent while inside a voice room counts towards that room's
    // weekly Room Rewards spend (CP gifts sent outside a room do not).
    if (activeRoom != null && !roomMinimised) {
      _addRoomRewardSpend(activeRoom!.id, cost);
    }
    // CP Ring: sending it creates a CP request for the receiver
    // (client meeting 2026-12-10 — CP request in System Notification).
    if (gift.id == 'cp_ring' && currentUser != null) {
      requestCp(currentUser!, receiver);
    }
    if (receiver.isHost) {
      final earned = (cost * exchangeRate).round();
      _addLedger(LedgerType.giftReceived, diamondsDelta: earned, note: '${receiver.name} earned diamonds from ${gift.name} (20% exchange)');
    }
    _persistWallet();
    notifyListeners();
    return null;
  }

  String? withdraw(int diamondsAmount, String method) {
    if (diamondsAmount <= 0) return 'Enter an amount.';
    if (diamondsAmount > diamonds) return 'Amount is more than your balance.';
    diamonds -= diamondsAmount;
    _addLedger(LedgerType.withdrawal, diamondsDelta: -diamondsAmount, note: 'Withdrawal requested via $method — pending admin approval');
    _persistWallet();
    notifyListeners();
    return null;
  }

  /// VIP items the user owns (demo §6.4 "My Pocket").
  final List<String> myPocket = [];

  String? buyVipItem(String label, int price) {
    final err = spendCoins(price, 'VIP purchase: $label');
    if (err != null) return err;
    myPocket.insert(0, label);
    notifyListeners();
    return null;
  }

  /// Mall items the user owns (v1.8.0 — Mall "My Pocket"). Purchases land
  /// here so the user can see them; entries are "Category: Name".
  final List<String> ownedMallItems = [];

  String? buyMallItem(String category, String name, int price) {
    final err = spendCoins(price, 'Mall purchase: $name');
    if (err != null) return err;
    ownedMallItems.insert(0, '$category: $name');
    _persistHobyPhase1();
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
  String? spendCoins(int amount, String note) {
    if (amount <= 0) return 'Invalid amount.';
    if (coins < amount) return 'Not enough coins. You need ${amount - coins} more coins.';
    coins -= amount;
    _addLedger(LedgerType.adjustment, coinsDelta: -amount, note: note);
    _persistWallet();
    notifyListeners();
    return null;
  }

  // Exchange (demo §6.2.1): 130 Diamonds = 100 Coins, floored both ways.
  String? exchangeDiamondsToCoins(int diamondAmount) {
    if (diamondAmount <= 0) return 'Please enter an amount to exchange.';
    if (diamondAmount > diamonds) return 'Insufficient balance.';
    final get = (diamondAmount * 100 / 130).floor();
    if (get <= 0) return 'Amount is too small to exchange.';
    diamonds -= diamondAmount;
    coins += get;
    _addLedger(LedgerType.adjustment, coinsDelta: get, diamondsDelta: -diamondAmount, note: 'Exchange $diamondAmount diamonds to $get coins');
    _persistWallet();
    notifyListeners();
    return null;
  }

  String? exchangeCoinsToDiamonds(int coinAmount) {
    if (coinAmount <= 0) return 'Please enter an amount to exchange.';
    if (coinAmount > coins) return 'Insufficient balance.';
    final get = (coinAmount * 130 / 100).floor();
    if (get <= 0) return 'Amount is too small to exchange.';
    coins -= coinAmount;
    diamonds += get;
    _addLedger(LedgerType.adjustment, coinsDelta: -coinAmount, diamondsDelta: get, note: 'Exchange $coinAmount coins to $get diamonds');
    _persistWallet();
    notifyListeners();
    return null;
  }

  // ---------------- Room tools / settings ----------------
  /// Room effect toggles (demo §3.7.3), all default ON.
  final Map<String, bool> roomEffects = {
    'Entry Effect': true, 'Gift Effect': true, 'Sound Effect': true, 'Gift Message': true,
    'Noise Reduction': true, 'Lucky Bag Effects': true, 'PK Effects': true, 'Lucky Play Effects': true,
    'Entrance Effect Sound': false, 'Entrance Effect Animation': false, 'Gift Sounds': true, 'Crystal Boom Message': false,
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

  /// Change the mic count (demo options 5/10/15/20/25/30); seats rebuild,
  /// the owner keeps seat 3.
  void setSeatCount(int n) {
    final room = activeRoom;
    if (room == null) return;
    room.seatCount = n;
    seats = List.generate(n, (i) {
      final s = MicSeat(i);
      if (i == 2) {
        s.state = SeatState.occupied;
        s.user = room.owner;
      }
      return s;
    });
    notifyListeners();
  }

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
    final err = spendCoins(amount, 'Lucky Bag $amount coins for $receivers receivers');
    if (err != null) return err;
    if (activeRoom != null && currentUser != null) {
      roomChat.add(RoomChatMessage(currentUser!, 'sent a Lucky Bag of $amount coins for $receivers people!', isSystem: true));
      notifyListeners();
    }
    return null;
  }

  // ---------------- Rooms ----------------
  Future<void> enterRoom(Room room) async {
    if (blockedInRoom.contains('${room.id}:${currentUser?.id}')) return;
    activeRoom = room;
    roomMinimised = false;
    // v1.8.0 — remember rooms the user joined (Mine "Joined" row).
    if (!enteredRoomIds.contains(room.id)) enteredRoomIds.insert(0, room.id);
    seats = List.generate(room.seatCount, (i) {
      final s = MicSeat(i);
      if (i == 2) { // owner seat
        s.state = SeatState.occupied;
        s.user = room.owner;
      }
      return s;
    });
    roomChat
      ..clear()
      ..add(RoomChatMessage(room.owner, 'Welcome to Apni Duniya, please obey the platform rules', isSystem: true))
      ..add(RoomChatMessage(users[1], 'Assalam o Alaikum everyone!'));
    await voice.joinChannel(room.id, currentUser?.id ?? 'guest');
    notifyListeners();
  }

  Future<void> leaveRoom() async {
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
    roomChat.add(RoomChatMessage(currentUser!, '${currentUser!.name} took mic ${index + 1}', isSystem: true));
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

  bool get iAmHost => activeRoom != null && currentUser != null && activeRoom!.owner.id == currentUser!.id;

  /// Host controls (Structure D2/D3).
  void toggleSeatLock(int index) {
    if (!iAmHost) return;
    final seat = seats[index];
    if (seat.state == SeatState.occupied) return;
    seat.state = seat.state == SeatState.locked ? SeatState.empty : SeatState.locked;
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
    roomChat.add(RoomChatMessage(seat.user!, '${seat.user!.name} was removed from the mic', isSystem: true));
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
    roomChat.add(RoomChatMessage(user, '${user.name} was blocked from the room', isSystem: true));
    notifyListeners();
  }

  void sendRoomMessage(String text) {
    if (currentUser == null || text.trim().isEmpty) return;
    roomChat.add(RoomChatMessage(currentUser!, text.trim()));
    notifyListeners();
  }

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
    RoomRewardTier(level: 1, targetCoins: 5000000, confirmedRewardPercent: 10, chestGradient: AppColors.chestGreenGradient),
    RoomRewardTier(level: 2, targetCoins: 10000000, confirmedRewardPercent: null, chestGradient: AppColors.blueGradient),
    RoomRewardTier(level: 3, targetCoins: 15000000, confirmedRewardPercent: null, chestGradient: AppColors.pinkGradient),
    RoomRewardTier(level: 4, targetCoins: 30000000, confirmedRewardPercent: null, chestGradient: AppColors.chestPurpleGradient),
    RoomRewardTier(level: 5, targetCoins: 60000000, confirmedRewardPercent: null, chestGradient: AppColors.chestRedGoldGradient),
  ];

  /// SAMPLE starting progress (demo data only, so the screen is not
  /// empty). Mahwish's room matches the client's own screenshot
  /// (11,586); the other rooms have varied small sample amounts.
  static const Map<String, int> _roomRewardSampleSpend = {
    '2001001': 11586,
    '2001002': 4820,
    '2001003': 91340,
    '2001004': 2750,
    '2001005': 150,
    '2001006': 62000,
  };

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
    return _roomRewardClaims.where((c) => c.roomId == roomId).fold(0, (s, c) => s + c.coins);
  }

  /// Coins claimed across all rooms this week.
  int get roomRewardClaimedCoinsThisWeek {
    _rolloverRoomRewardsIfNeeded();
    return _roomRewardClaims.fold(0, (s, c) => s + c.coins);
  }

  /// "2" for 2.0, "2.5" for 2.5 — no trailing ".0" on percentages.
  static String fmtRewardPercent(double v) => v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);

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

  void _addRoomRewardSpend(String roomId, int amount) {
    _rolloverRoomRewardsIfNeeded();
    _roomRewardSpend[roomId] = (_roomRewardSpend[roomId] ?? 0) + amount;
    _persistRoomReward(roomId);
  }

  Future<void> _persistRoomReward(String roomId, [SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setString('rr_week_$roomId', roomRewardWeekKey());
    await prefs.setInt('rr_spend_$roomId', _roomRewardSpend[roomId] ?? 0);
    await prefs.setString('rr_claimed_$roomId', (_roomRewardClaimed[roomId] ?? <int>{}).join(','));
  }

  /// Claim history for the current week, alongside the rr_* keys.
  Future<void> _persistRoomRewardClaims([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setString('rr_claims_week', roomRewardWeekKey());
    await prefs.setString('rr_claims', _roomRewardClaims.map((c) => c.encode()).join(';'));
  }

  /// Load persisted weekly spend/claims. Same week: stored values win.
  /// Older week: reset to 0. First run: keep the sample seeds and
  /// persist them for this week.
  Future<void> _restoreRoomRewards(SharedPreferences prefs) async {
    final week = roomRewardWeekKey();
    for (final room in allRooms) {
      final storedWeek = prefs.getString('rr_week_${room.id}');
      if (storedWeek == week) {
        _roomRewardSpend[room.id] = prefs.getInt('rr_spend_${room.id}') ?? _roomRewardSpend[room.id] ?? 0;
        final claimed = prefs.getString('rr_claimed_${room.id}') ?? '';
        _roomRewardClaimed[room.id] = claimed.isEmpty ? <int>{} : claimed.split(',').map(int.parse).toSet();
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
        ..addAll(raw.isEmpty ? <RoomRewardClaim>[] : raw.split(';').map(RoomRewardClaim.decode).whereType<RoomRewardClaim>());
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
    final me = currentUser;
    if (me == null) return 'Not signed in.';
    if (room.owner.id != me.id) return 'Only the room owner can claim this reward.';
    final tier = roomRewardTiers.firstWhere((t) => t.level == level, orElse: () => roomRewardTiers.first);
    if (tier.level != level) return 'Unknown reward level.';
    _rolloverRoomRewardsIfNeeded();
    if (roomRewardClaimed(room.id, level)) return 'Already claimed this week.';
    final spend = roomRewardSpendFor(room.id);
    if (spend < tier.targetCoins) return 'Target not reached yet.';
    // Only tiers with a confirmed percentage can be claimed.
    final reward = tier.confirmedRewardCoins;
    if (reward == null || tier.confirmedRewardPercent == null) {
      return 'Pending confirmation — the reward percentage for this tier is not confirmed yet.';
    }
    coins += reward;
    _addLedger(LedgerType.bonus, coinsDelta: reward, note: 'Room Rewards Lv$level claimed — ${room.name} (confirmed ${fmtRewardPercent(tier.confirmedRewardPercent!)}% of target)');
    _roomRewardClaimed.putIfAbsent(room.id, () => <int>{}).add(level);
    _roomRewardClaims.add(RoomRewardClaim(roomId: room.id, roomName: room.name, level: level, percent: tier.confirmedRewardPercent!, coins: reward, time: DateTime.now()));
    notifications.insert(0, AppNotification('rr${DateTime.now().millisecondsSinceEpoch}', 'Room Reward', 'Room Reward ke coins aapke wallet mein aagaye hain', DateTime.now()));
    _persistRoomReward(room.id);
    _persistRoomRewardClaims();
    _persistWallet();
    notifyListeners();
    return null;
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
    final room = activeRoom;
    if (room == null) return 'Join a room first.';
    final box = HobyData.treasureChestBoxes.firstWhere((b) => b.level == level, orElse: () => HobyData.treasureChestBoxes.first);
    if (box.level != level) return 'Unknown chest level.';
    if (box.targetCoins == null || box.prizeCoins == null) return 'Target to be confirmed — this chest cannot be opened yet.';
    if (_openedChestLevels.contains(level)) return 'This chest is already opened.';
    if (roomRewardSpendFor(room.id) < box.targetCoins!) return 'Room weekly spend has not reached this chest target yet.';
    _openedChestLevels.add(level);
    pocketRewards.insert(0, PocketReward(label: 'Treasure Chest Lv$level', coins: box.prizeCoins!, time: DateTime.now()));
    _persistPocketRewards();
    notifyListeners();
    return null;
  }

  /// Send a pocket reward to a user as a gift (ledger giftSent).
  String? sendPocketReward(PocketReward reward, AppUser receiver) {
    if (!pocketRewards.contains(reward)) return 'Reward not found in your pocket.';
    pocketRewards.remove(reward);
    _addLedger(LedgerType.giftSent, coinsDelta: -reward.coins, note: 'Sent ${reward.label} (${reward.coins} coins) to ${receiver.name} from My Pocket');
    giftRecords.insert(0, GiftRecord(id: 'GR${DateTime.now().millisecondsSinceEpoch}', giftName: reward.label, otherParty: receiver.name, coins: reward.coins, time: DateTime.now(), sent: true));
    _persistPocketRewards();
    notifyListeners();
    return null;
  }

  Future<void> _persistPocketRewards([SharedPreferences? p]) async {
    final prefs = p ?? await SharedPreferences.getInstance();
    await prefs.setStringList('pocket_rewards', pocketRewards.map((r) => r.encode()).toList());
    await prefs.setStringList('opened_chests', _openedChestLevels.map((l) => '$l').toList());
  }

  Future<void> _restorePocketRewards(SharedPreferences prefs) async {
    pocketRewards
      ..clear()
      ..addAll((prefs.getStringList('pocket_rewards') ?? <String>[]).map(PocketReward.decode).whereType<PocketReward>());
    _openedChestLevels
      ..clear()
      ..addAll((prefs.getStringList('opened_chests') ?? <String>[]).map(int.tryParse).whereType<int>());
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
    notifications.insert(0, AppNotification('cp${DateTime.now().millisecondsSinceEpoch}', 'CP Request', '${from.name} wants to be your CP with you', DateTime.now()));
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
    if (coinAmount < HobyData.coinsPerRubyPack) return 'Minimum ${HobyData.coinsPerRubyPack} coins per exchange.';
    if (coinAmount > coins) return 'Insufficient balance.';
    final packs = coinAmount ~/ HobyData.coinsPerRubyPack;
    final got = packs * HobyData.rubiesPerPack;
    final spent = packs * HobyData.coinsPerRubyPack;
    coins -= spent;
    rubies += got;
    _addLedger(LedgerType.adjustment, coinsDelta: -spent, rubiesDelta: got, note: 'Exchange $spent coins to $got rubies (demo rate)');
    _persistWallet();
    notifyListeners();
    return null;
  }

  /// Exchange rubies -> coins. DEMO rate: 10 rubies = 90 coins.
  String? exchangeRubiesToCoins(int rubyAmount) {
    if (rubyAmount < HobyData.rubiesPerPack) return 'Minimum ${HobyData.rubiesPerPack} rubies per exchange.';
    if (rubyAmount > rubies) return 'Insufficient balance.';
    final packs = rubyAmount ~/ HobyData.rubiesPerPack;
    final got = packs * 90;
    final spent = packs * HobyData.rubiesPerPack;
    rubies -= spent;
    coins += got;
    _addLedger(LedgerType.adjustment, coinsDelta: got, rubiesDelta: -spent, note: 'Exchange $spent rubies to $got coins (demo rate)');
    _persistWallet();
    notifyListeners();
    return null;
  }

  /// Withdraw rubies (the withdrawable currency). Demo flow — the
  /// request is ledgered as pending admin approval, like Diamonds.
  String? withdrawRubies(int amount, String method) {
    if (amount <= 0) return 'Enter an amount.';
    if (amount > rubies) return 'Amount is more than your balance.';
    rubies -= amount;
    _addLedger(LedgerType.withdrawal, rubiesDelta: -amount, note: 'Ruby withdrawal requested via $method — pending admin approval');
    _persistWallet();
    notifyListeners();
    return null;
  }

  // ---- Nobility (Aristocracy VIP, 5 levels) ----
  int nobilityLevel = 0; // 0 = none, 1..5
  DateTime? nobilityExpiresAt;
  final List<String> nobilityBackpack = []; // gifted noble cards

  bool get hasActiveNobility => nobilityLevel > 0 && (nobilityExpiresAt == null || nobilityExpiresAt!.isAfter(DateTime.now()));

  /// Renewal discount: within 7 days after expiry, re-buy at 20% off
  /// (Hoby rule — demo discount value).
  bool get nobilityRenewalDiscount {
    if (nobilityLevel == 0 || nobilityExpiresAt == null) return false;
    final diff = DateTime.now().difference(nobilityExpiresAt!).inDays;
    return diff >= 0 && diff <= 7;
  }

  String? buyNobilityLevel(int level) {
    final def = HobyData.nobilityLevels.firstWhere((n) => n.level == level, orElse: () => HobyData.nobilityLevels.first);
    if (def.level != level) return 'Unknown nobility level.';
    var price = def.priceCoins;
    if (nobilityRenewalDiscount && nobilityLevel == level) price = (price * 0.8).round();
    final err = spendCoins(price, 'Nobility Lv$level (${def.name}) activated (30 days)');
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
    final def = HobyData.nobilityLevels.firstWhere((n) => n.level == level, orElse: () => HobyData.nobilityLevels.first);
    if (def.level != level) return 'Unknown nobility level.';
    final err = spendCoins(def.priceCoins, 'Noble card Lv$level (${def.name}) gifted to User $userId');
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
    if (me.charmLevel < family.requiredCharmLevel || me.wealthLevel < family.requiredWealthLevel) {
      return 'You do not meet the requirements for joining. This family needs Charm Lv.${family.requiredCharmLevel} and Wealth Lv.${family.requiredWealthLevel}.';
    }
    if (myFamily != null && myFamily!.id == family.id) return 'You are already a member of this family.';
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
    if (demoFamilies.any((f) => f.name.toLowerCase() == trimmed.toLowerCase())) {
      return 'A family with this name already exists.';
    }
    final family = Family(id: 'custom-${DateTime.now().millisecondsSinceEpoch}', name: trimmed, owner: me, members: [me]);
    demoFamilies.insert(0, family);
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
    final task = dailyTasks.firstWhere((t) => t.id == taskId, orElse: () => dailyTasks.first);
    if (task.id != taskId) return 'Unknown task.';
    if (task.done) return 'Task already completed today.';
    task.done = true;
    coins += task.rewardCoins;
    _addLedger(LedgerType.bonus, coinsDelta: task.rewardCoins, note: 'Task reward: ${task.title}');
    _persistWallet();
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  int signInStreak = 0;
  DateTime? lastSignInDate;

  bool get signedInToday {
    if (lastSignInDate == null) return false;
    final now = DateTime.now();
    return lastSignInDate!.year == now.year && lastSignInDate!.month == now.month && lastSignInDate!.day == now.day;
  }

  /// Which Weekly Sign-in day today will claim (1-7), using the same
  /// gap logic as claiming — so the popup highlights the right cell
  /// even after a missed day (v1.9.0).
  int get nextSignInDay {
    if (signedInToday) return signInStreak == 0 ? 1 : signInStreak;
    if (lastSignInDate == null) return 1;
    final now = DateTime.now();
    final gap = DateTime(now.year, now.month, now.day)
        .difference(DateTime(lastSignInDate!.year, lastSignInDate!.month, lastSignInDate!.day))
        .inDays;
    if (gap != 1) return 1;
    return signInStreak >= 7 ? 1 : signInStreak + 1;
  }

  /// Claim today's daily reward (v1.9.0: coins or a frame). Returns
  /// the reward, or null if already claimed today. Frame rewards land
  /// in My Pocket (ownedMallItems) and can be equipped from there.
  SignInReward? claimDailyReward() {
    if (signedInToday) return null;
    final now = DateTime.now();
    if (lastSignInDate != null) {
      final gap = DateTime(now.year, now.month, now.day).difference(DateTime(lastSignInDate!.year, lastSignInDate!.month, lastSignInDate!.day)).inDays;
      signInStreak = gap == 1 ? signInStreak + 1 : 1;
    } else {
      signInStreak = 1;
    }
    if (signInStreak > 7) signInStreak = 1;
    lastSignInDate = now;
    final reward = HobyData.signInRewardDays[signInStreak - 1];
    if (reward.isFrame) {
      final entry = 'Frame: ${reward.frameName}';
      if (!ownedMallItems.contains(entry)) ownedMallItems.insert(0, entry);
      _addLedger(LedgerType.bonus, coinsDelta: 0, note: 'Daily sign-in reward — Day $signInStreak: ${reward.frameName}');
    } else {
      coins += reward.coins;
      _addLedger(LedgerType.bonus, coinsDelta: reward.coins, note: 'Daily sign-in reward — Day $signInStreak');
    }
    _persistWallet();
    _persistHobyPhase1();
    notifyListeners();
    return reward;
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
    final String rarity = roll < 55 ? 'Common' : roll < 85 ? 'Rare' : roll < 97 ? 'Epic' : 'Legendary';
    final pool = HobyData.blindBoxItems.where((i) => i.rarity == rarity).toList();
    final item = pool[math.Random().nextInt(pool.length)];
    lastBlindBoxItem = item;
    if (!blindBoxCollection.any((i) => i.id == item.id)) blindBoxCollection.add(item);
    _persistHobyPhase1();
    notifyListeners();
    return null;
  }

  bool get blindBoxCollectionComplete => blindBoxCollection.length >= HobyData.blindBoxItems.length;

  // ---- Red packets ----
  final List<RedPacket> redPackets = [];

  String? sendRedPacket({required int amount, required int receivers, String message = ''}) {
    final me = currentUser;
    if (me == null) return 'Not signed in.';
    if (amount <= 0 || receivers <= 0) return 'Enter an amount and receivers.';
    final err = spendCoins(amount, 'Red packet sent ($amount coins for $receivers people)');
    if (err != null) return err;
    redPackets.insert(0, RedPacket(
      id: 'RP${DateTime.now().millisecondsSinceEpoch}',
      sender: me, amount: amount, totalReceivers: receivers,
      message: message, time: DateTime.now(),
    ));
    if (activeRoom != null) {
      roomChat.add(RoomChatMessage(me, 'sent a Red Packet of $amount coins for $receivers people!', isSystem: true));
    }
    notifyListeners();
    return null;
  }

  /// Claim a share of a red packet. Demo split: equal shares.
  String? claimRedPacket(String packetId) {
    final packet = redPackets.firstWhere((p) => p.id == packetId, orElse: () => redPackets.first);
    if (packet.id != packetId) return 'Red packet not found.';
    if (packet.claimedByMe) return 'You already claimed this red packet.';
    if (packet.claimedCount >= packet.totalReceivers) return 'This red packet is finished.';
    final share = packet.amount ~/ packet.totalReceivers;
    packet.claimedByMe = true;
    packet.claimedCount += 1;
    coins += share;
    _addLedger(LedgerType.bonus, coinsDelta: share, note: 'Red packet from ${packet.sender.name} (+$share coins)');
    _persistWallet();
    notifyListeners();
    return null;
  }

  // ---- PK battles (demo logic) ----
  PkBattle? activePk;

  void startPk({required String kind, required String opponentName, required String stakeGift}) {
    activePk = PkBattle(
      id: 'PK${DateTime.now().millisecondsSinceEpoch}',
      kind: kind, opponentName: opponentName, stakeGift: stakeGift,
      endsAt: DateTime.now().add(const Duration(minutes: 5)),
    );
    notifyListeners();
  }

  /// Add to my PK score by sending gifts during the battle.
  void pkAddMyScore(int amount) {
    if (activePk == null) return;
    activePk!.myScore += amount;
    notifyListeners();
  }

  /// Simulated opponent score growth (demo — no real opponent).
  void pkOpponentTick() {
    if (activePk == null) return;
    activePk!.oppScore += 50 + math.Random().nextInt(400);
    notifyListeners();
  }

  /// End the battle. Returns the winner's name.
  String endPk() {
    final pk = activePk;
    activePk = null;
    notifyListeners();
    if (pk == null) return 'No PK';
    return pk.myScore >= pk.oppScore ? (currentUser?.name ?? 'You') : pk.opponentName;
  }

  // ---- Mic skins, room themes, create room ----
  int micSkinIndex = 0;

  void setMicSkin(int index) {
    micSkinIndex = index.clamp(0, HobyData.micSkins.length - 1);
    notifyListeners();
  }

  void setRoomTheme(String roomId, int index) {
    roomBgIndex[roomId] = index;
    notifyListeners();
  }

  /// Create a room (Hoby-style create-room entry) and enter it.
  Future<void> createRoom({required String name, String category = 'Chat'}) async {
    final me = currentUser;
    if (me == null) return;
    // v1.9.0 — one own room: creating again renames/re-categorises it
    // (the Mine card title follows immediately) instead of stacking
    // duplicate rooms. Persisted so it survives restart.
    var room = myRoom;
    if (room == null) {
      room = Room(
        id: '2001${100 + allRooms.length}',
        name: name, owner: me, category: category,
        countryName: me.countryName, online: 1, seatCount: 20,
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
    await prefs.setString('hoby_nobility_expiry', nobilityExpiresAt?.toIso8601String() ?? '');
    await prefs.setStringList('hoby_nobility_backpack', nobilityBackpack);
    await prefs.setString('hoby_family_id', myFamily?.id ?? '');
    await prefs.setInt('hoby_signin_streak', signInStreak);
    await prefs.setString('hoby_signin_last', lastSignInDate?.toIso8601String() ?? '');
    await prefs.setStringList('hoby_tasks_done', dailyTasks.where((t) => t.done).map((t) => t.id).toList());
    await prefs.setStringList('hoby_blindbox', blindBoxCollection.map((i) => i.id).toList());
    // v1.8.0 — follow state, owned mall items, badges, custom families.
    await prefs.setStringList('followed_users', followedUserIds.toList());
    await prefs.setStringList('owned_mall_items', ownedMallItems);
    await prefs.setStringList('achieved_badges', achievedBadges.toList());
    await prefs.setString('equipped_badge', equippedBadge ?? '');
    await prefs.setStringList('custom_families', demoFamilies.where((f) => f.id.startsWith('custom-')).map((f) => '${f.id}|${f.name}').toList());
  }

  Future<void> _restoreHobyPhase1(SharedPreferences prefs) async {
    nobilityLevel = prefs.getInt('hoby_nobility_level') ?? 0;
    final exp = prefs.getString('hoby_nobility_expiry') ?? '';
    nobilityExpiresAt = exp.isEmpty ? null : DateTime.tryParse(exp);
    nobilityBackpack
      ..clear()
      ..addAll(prefs.getStringList('hoby_nobility_backpack') ?? <String>[]);
    demoFamilies = HobyData.demoFamilies(users);
    // v1.8.0 — rebuild families the user created (persisted as id|name),
    // before the myFamily lookup below so a created family restores.
    if (currentUser != null) {
      for (final raw in prefs.getStringList('custom_families') ?? <String>[]) {
        final parts = raw.split('|');
        if (parts.length == 2 && !demoFamilies.any((f) => f.id == parts[0])) {
          demoFamilies.insert(0, Family(id: parts[0], name: parts[1], owner: currentUser!, members: [currentUser!]));
        }
      }
    }
    final famId = prefs.getString('hoby_family_id') ?? '';
    if (famId.isNotEmpty) {
      myFamily = demoFamilies.where((f) => f.id == famId).firstOrNull;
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
    // Demo gift history so Gift Records is not empty on first run.
    if (giftRecords.isEmpty) {
      final now = DateTime.now();
      giftRecords.addAll([
        GiftRecord(id: 'GR-seed-1', giftName: 'Rose', otherParty: 'Mahwish', coins: 10, time: now.subtract(const Duration(hours: 2)), sent: true),
        GiftRecord(id: 'GR-seed-2', giftName: 'Crown', otherParty: 'Ayesha Noor', coins: 1888, time: now.subtract(const Duration(days: 1)), sent: true),
        GiftRecord(id: 'GR-seed-3', giftName: 'Heart', otherParty: 'Ali Khan', coins: 25, time: now.subtract(const Duration(days: 1)), sent: false),
      ]);
    }
    // Demo red packets so the screen is not empty on first run.
    if (redPackets.isEmpty) {
      redPackets.add(RedPacket(
        id: 'RP-seed-1', sender: users[0], amount: 1000, totalReceivers: 10,
        claimedCount: 6, message: 'Welcome to my room!', time: DateTime.now().subtract(const Duration(hours: 3)),
      ));
    }
    // v1.8.0 — seed achieved badges from the demo gift history above
    // (the seeded records show gifts were sent).
    if (achievedBadges.isEmpty && giftRecords.any((r) => r.sent)) {
      achievedBadges.addAll({'Gift King', 'Sender Star'});
    }
  }

  // ---------------- Messages ----------------
  void openConversation(Conversation c) {
    c.unread = 0;
    threads.putIfAbsent(c.peer.id, () => []);
    notifyListeners();
  }

  void sendDirectMessage(AppUser peer, String text) {
    threads.putIfAbsent(peer.id, () => []).add(DirectMessage(true, text));
    final c = conversations.firstWhere((x) => x.peer.id == peer.id, orElse: () {
      final nc = Conversation(peer, text, DateTime.now(), 0);
      conversations.insert(0, nc);
      return nc;
    });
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
    if (currentUser == null || text.trim().isEmpty) return;
    moments.insert(0, MomentPost(id: 'm${DateTime.now().millisecondsSinceEpoch}', author: currentUser!, text: text.trim(), time: DateTime.now()));
    notifyListeners();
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
