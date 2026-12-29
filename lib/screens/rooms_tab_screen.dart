import '../widgets/weekly_rooms.dart';
import '../widgets/games_sheet.dart';
import '../data/flag_names.dart';

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../data/demo_data.dart';
import '../data/hoby_data.dart';
import '../widgets/common.dart';
import '../widgets/brand_interaction.dart';
import '../widgets/popups.dart';
import 'voice_room_screen.dart';
import 'search_screen.dart';
import 'events_screen.dart';
import 'rankings_screen.dart';
import '../services/photo_picker.dart';
import 'family_screen.dart';
import 'vip_screen.dart';
import 'manager_screen.dart';
import 'agency_screen.dart';
import 'recharge_center_screen.dart';
import 'event_detail_screen.dart';

/// Room tab / Home (v1.8.0 redesign per the client's HTML demo +
/// screenshots). Top tabs: Mine / Popular / Events (default Popular).
/// Popular: data-driven auto-scrolling banner carousel (Coin Seller,
/// Asia Faisal, Mr. Ali PK Manager, Join Our Team, events),
/// Wealth / Family tiles, Hot / New / Country segments, ranked room
/// cards with a gold rank corner + crown. No lucky-gift ticker and no
/// Weekly Reward / balance pills row (the reference has none); the
/// Daily Rewards popup on app open stays. Mine: Your Room card,
/// CREATE MY ROOM, Recently / Following / Joined. Events: the
/// EventsScreen content (Official / Room switch + banners).
class RoomsTabScreen extends StatefulWidget {
  const RoomsTabScreen({super.key});
  @override
  State<RoomsTabScreen> createState() => _RoomsTabScreenState();
}

class _RoomsTabScreenState extends State<RoomsTabScreen> {
  int _tab = 1; // 0 Mine, 1 Popular (default), 2 Events
  String? _selectedCode;
  int _segment = 0; // 0 Hot, 1 New, 2 Country
  int _mineFilter = 0; // 0 Recently, 1 Following, 2 Joined
  Timer? _bannerTimer;
  static const _slides = HobyData.popularBanners;
  final PageController _bannerCtrl = PageController(
    keepPage: false,
    initialPage: _slides.length * 100,
  );
  bool _active = false;

  void _showTopRooms() {
    _bannerIndex = 0;
    if (_bannerCtrl.hasClients) _bannerCtrl.jumpToPage(_slides.length * 100);
    _startBannerTimer();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active = TickerMode.valuesOf(context).enabled;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    if (active && !_active && _tab == 1 && _bannerCtrl.hasClients) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _active && _tab == 1) _showTopRooms();
      });
    }
    _active = active;
  }

  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    _startBannerTimer();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _warmNeighbours();
      precacheImage(
        const AssetImage('assets/generated/event_popup.webp'),
        context,
      );
    });
  }

  ImageProvider _slideProvider(PopularBanner b) {
    final image = AssetImage(b.asset);
    if (!b.isClientSlide) return image;
    final pixels =
        ((MediaQuery.sizeOf(context).width - 32) *
                MediaQuery.devicePixelRatioOf(context))
            .ceil()
            .clamp(780, 1600);
    return ResizeImage(image, width: pixels, allowUpscaling: false);
  }

  void _warmNeighbours() {
    for (final offset in [-1, 1]) {
      precacheImage(
        _slideProvider(_slides[(_bannerIndex + offset) % _slides.length]),
        context,
      );
    }
  }

  Widget _slidePosition() => Center(
    child: Semantics(
      label: 'Banner ${_bannerIndex + 1} of ${_slides.length}',
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (int i = 0; i < _slides.length; i++)
            AnimatedContainer(
              duration: AppMotion.duration(context),
              margin: const EdgeInsets.symmetric(horizontal: 1),
              width: i == _bannerIndex ? 12 : 3,
              height: 4,
              decoration: BoxDecoration(
                color: i == _bannerIndex
                    ? AppColors.primary
                    : AppColors.divider,
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          const SizedBox(width: 8),
          Text(
            '${_bannerIndex + 1} / ${_slides.length}',
            key: const ValueKey('slidePosition'),
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              color: AppColors.textDark,
            ),
          ),
        ],
      ),
    ),
  );

  void _startBannerTimer() {
    _bannerTimer?.cancel();
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted ||
          _tab != 1 ||
          !_bannerCtrl.hasClients ||
          MediaQuery.disableAnimationsOf(context) ||
          !TickerMode.valuesOf(context).enabled ||
          ModalRoute.of(context)?.isCurrent != true ||
          _bannerCtrl.position.isScrollingNotifier.value) {
        return;
      }
      _bannerCtrl.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    // v1.8.0 — a requested top tab (e.g. the launch Event popup asks for
    // Events) is applied once, then cleared.
    final requested = state.requestedRoomTab;
    if (requested != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        setState(() => _tab = requested);
        if (requested == 1) _showTopRooms();
        state.clearRequestedRoomTab();
      });
    }
    final rooms = List<Room>.of(state.allRooms)
      ..sort((a, b) {
        final byOnline = b.online.compareTo(a.online);
        return byOnline != 0 ? byOnline : a.id.compareTo(b.id);
      });
    final myRooms = state.allRooms.where((r) => r.owner.id == me.id).toList();

    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Header (v2.0.0 golden ref): Mine / Popular / Events bold,
            // purple search, "+" in a golden gradient circle.
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _topTab(
                            'Mine',
                            _tab == 0,
                            () => setState(() => _tab = 0),
                          ),
                          const SizedBox(width: 16),
                          _topTab('Popular', _tab == 1, () {
                            setState(() => _tab = 1);
                            _showTopRooms();
                          }),
                          const SizedBox(width: 16),
                          _topTab(
                            'Events',
                            _tab == 2,
                            () => setState(() => _tab = 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.search,
                      color: AppColors.deepPurple,
                      size: 28,
                    ),
                    tooltip: 'Search',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SearchScreen()),
                    ),
                  ),
                  // v1.9.0 — "+" enters MY OWN room (client: three separate
                  // functions). No own room yet -> create dialog.
                  InkWell(
                    borderRadius: BorderRadius.circular(20),
                    onTap: () => _openMyRoom(context, state, myRooms),
                    child: Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: AppColors.goldPillGradient,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.goldDeep,
                          width: 1.6,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.goldBorder.withValues(alpha: 0.4),
                            blurRadius: 6,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.add,
                        color: AppColors.textDark,
                        size: 24,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                color: AppColors.pearl,
                child: _tab == 2
                    ? const EventsContent()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                        children: [
                          if (_tab == 1) ...[
                            // Banner carousel — auto-scrolling + swipeable,
                            // 16:9 so the client banners show uncropped.
                            AspectRatio(
                              aspectRatio: 16 / 9,
                              child: PageView.builder(
                                controller: _bannerCtrl,
                                key: const ValueKey('popular-slider'),
                                onPageChanged: (i) {
                                  setState(
                                    () => _bannerIndex = i % _slides.length,
                                  );
                                  _warmNeighbours();
                                  _startBannerTimer();
                                },
                                itemBuilder: (_, i) {
                                  final banner = _slides[i % _slides.length];
                                  if (banner.kind == 'weekly') {
                                    return const WeeklyRooms();
                                  }
                                  if (banner.isClientSlide) {
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 4),
                                      child: Semantics(
                                        label: banner.title,
                                        button: true,
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            Image(
                                              image: _slideProvider(banner),
                                              fit: BoxFit.contain,
                                              excludeFromSemantics: true,
                                            ),
                                            Material(
                                              type: MaterialType.transparency,
                                              child: InkWell(
                                                key: ValueKey(banner.asset),
                                                borderRadius:
                                                    BorderRadius.circular(18),
                                                hoverColor: const Color(
                                                  0x14ffffff,
                                                ),
                                                highlightColor: const Color(
                                                  0x20ffcc70,
                                                ),
                                                onTap: () => _onBannerTap(
                                                  context,
                                                  state,
                                                  banner,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                  return InkWell(
                                    onTap: () =>
                                        _onBannerTap(context, state, banner),
                                    child: Container(
                                      margin: const EdgeInsets.only(right: 4),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        border: AppColors.goldCardBorder(
                                          width: 2.5,
                                        ),
                                      ),
                                      child: ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Stack(
                                          fit: StackFit.expand,
                                          children: [
                                            // v2.1.0 QA fix (client point 1): wide
                                            // 16:9 AD logo banner artwork fills the
                                            // FULL card edge to edge (BoxFit.cover,
                                            // no empty pink sides, nothing cut).
                                            // The square logo asset stays for
                                            // login/Mine and other uses.
                                            if (banner.kind == 'coins')
                                              Image.asset(
                                                banner.asset,
                                                fit: BoxFit.contain,
                                              )
                                            else
                                              GeneratedImage(
                                                asset: banner.asset,
                                                fallbackIcon: Icons.celebration,
                                              ),
                                            // Label only on the generated banners
                                            // — the three client banners already
                                            // carry their own names/text.
                                            if (banner.showLabel)
                                              Container(
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    begin: Alignment.topCenter,
                                                    end: Alignment.bottomCenter,
                                                    colors: [
                                                      Colors.transparent,
                                                      Colors.black.withValues(
                                                        alpha: 0.55,
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            if (banner.showLabel)
                                              Positioned(
                                                left: 14,
                                                right: 14,
                                                bottom: 12,
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      banner.title,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 19,
                                                        fontWeight:
                                                            FontWeight.w900,
                                                        shadows: [
                                                          Shadow(
                                                            color:
                                                                Colors.black54,
                                                            blurRadius: 6,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                    Text(
                                                      banner.subtitle,
                                                      style: const TextStyle(
                                                        color: Colors.white70,
                                                        fontSize: 12,
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        shadows: [
                                                          Shadow(
                                                            color:
                                                                Colors.black54,
                                                            blurRadius: 4,
                                                          ),
                                                        ],
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 8),
                            _slidePosition(),
                            const SizedBox(height: 14),
                            // Wealth / Family tiles
                            // v1.9.0 — Wealth = top senders ranking (NOT wallet).
                            Row(
                              children: [
                                Expanded(
                                  child: _featureTile(
                                    context,
                                    'assets/generated/icon_wealth.webp',
                                    Icons.workspace_premium,
                                    'Wealth',
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const RankingsScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _featureTile(
                                    context,
                                    'assets/generated/icon_gamepad.webp',
                                    Icons.sports_esports,
                                    'Games',
                                    () => showGamesSheet(context),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: _featureTile(
                                    context,
                                    'assets/generated/icon_family.webp',
                                    Icons.groups,
                                    'Family',
                                    () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const FamilyScreen(),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 16),
                            // Segments: Hot / New / Country
                            Row(
                              children: [
                                _segmentTab('Hot', 0, showFlame: true),
                                _segmentTab('New', 1),
                                _segmentTab('Country', 2),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_segment == 0)
                              _roomGrid(
                                context,
                                rooms,
                                ranked: true,
                                starBadge: true,
                              ),
                            if (_segment == 1)
                              _roomGrid(
                                context,
                                List<Room>.of(state.allRooms)
                                  ..sort((a, b) => b.id.compareTo(a.id)),
                                ranked: true,
                              ),
                            if (_segment == 2)
                              ..._countrySection(
                                context,
                                rooms,
                                me.countryCode.toLowerCase(),
                              ),
                          ] else ...[
                            // Mine tab (v1.9.0): Your Agency Room card +
                            // Your Room card + CREATE MY ROOM — three
                            // separate functions (client 2026-12-13).
                            if (state.agencyRoom != null)
                              _agencyRoomCard(context, state),
                            const SizedBox(height: 12),
                            _myRoomCard(context, state, myRooms),
                            const SizedBox(height: 12),
                            // CREATE MY ROOM golden bar (v2.0.0 ref).
                            InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () => _createRoomDialog(context, state),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 13,
                                ),
                                decoration: BoxDecoration(
                                  gradient: AppColors.goldPillGradient,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.goldDeep,
                                    width: 1.6,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.goldBorder.withValues(
                                        alpha: 0.35,
                                      ),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Row(
                                  children: [
                                    Text(
                                      'CREATE MY ROOM',
                                      style: TextStyle(
                                        color: AppColors.textDark,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 15,
                                        letterSpacing: 0.4,
                                      ),
                                    ),
                                    Spacer(),
                                    Icon(
                                      Icons.chevron_right,
                                      color: AppColors.textDark,
                                      size: 24,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Recently / Following / Joined — big golden 3D
                            // icons (v2.0.0 ref).
                            Row(
                              children: [
                                _mineTab(
                                  'assets/generated/icon_clock_gold.webp',
                                  Icons.history,
                                  'Recently',
                                  0,
                                ),
                                _mineTab(
                                  'assets/generated/icon_heart_gold.webp',
                                  Icons.favorite,
                                  'Following',
                                  1,
                                ),
                                _mineTab(
                                  'assets/generated/icon_people_coins.webp',
                                  Icons.group_add,
                                  'Joined',
                                  2,
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (_mineFilter == 0)
                              _roomGrid(context, rooms.take(6).toList()),
                            if (_mineFilter == 1)
                              _roomGrid(
                                context,
                                rooms
                                    .where(
                                      (room) =>
                                          state.followedRooms.contains(room.id),
                                    )
                                    .toList(),
                              ),
                            if (_mineFilter == 2)
                              () {
                                final joined = state.enteredRoomIds
                                    .map(
                                      (id) => state.allRooms
                                          .where((r) => r.id == id)
                                          .firstOrNull,
                                    )
                                    .whereType<Room>()
                                    .toList();
                                if (joined.isEmpty) {
                                  return const GoldCard(
                                    padding: EdgeInsets.all(18),
                                    child: Center(
                                      child: Text(
                                        'No rooms joined yet — tap a room to join!',
                                        style: TextStyle(
                                          color: AppColors.textMuted,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                  );
                                }
                                return _roomGrid(context, joined);
                              }(),
                          ],
                          const SizedBox(height: 84),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Your Agency Room (v1.9.0, restyled v2.0.0 to the client's LEFT
  /// golden design): laurel-framed agency DP, agency name + golden
  /// verified badge, ID + copy chip, white "Your Agency Room" pill
  /// with a golden chevron circle; tap enters the agency room.
  Widget _agencyRoomCard(BuildContext context, AppState state) {
    final agency = state.myAgency;
    final agencyId = state.joinedAgencyId ?? agency?.id ?? '';
    Future<void> enterAgencyRoom() async {
      final room = state.agencyRoom;
      if (room == null) return;
      await state.enterRoom(room);
      if (context.mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VoiceRoomScreen()),
        );
      }
    }

    return GoldCard(
      padding: const EdgeInsets.fromLTRB(10, 12, 14, 12),
      child: Row(
        children: [
          // Laurel frame around the agency DP (logo inside).
          const SizedBox(
            width: 88,
            height: 88,
            child: Stack(
              alignment: Alignment.center,
              children: [
                ClipOval(
                  child: GeneratedImage(
                    asset: 'assets/generated/apni_duniya_logo.webp',
                    width: 60,
                    height: 60,
                    fit: BoxFit.cover,
                    fallbackIcon: Icons.groups,
                  ),
                ),
                IgnorePointer(
                  child: AssetIcon(
                    asset: 'assets/generated/laurel_frame.webp',
                    size: 88,
                    fallback: Icons.emoji_events,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        state.joinedAgencyName,
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w900,
                          fontSize: 16.5,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 5),
                    const AssetIcon(
                      asset: 'assets/generated/icon_verified_gold.webp',
                      size: 21,
                      fallback: Icons.verified,
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(
                      Icons.person,
                      size: 15,
                      color: AppColors.goldDeep,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      'ID: $agencyId',
                      style: const TextStyle(
                        color: AppColors.textDark,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(width: 7),
                    // Copy chip — copies the agency ID.
                    InkWell(
                      borderRadius: BorderRadius.circular(9),
                      onTap: () async {
                        await Clipboard.setData(ClipboardData(text: agencyId));
                        if (context.mounted) {
                          showToast(context, 'Agency ID copied');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.creamBg,
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: AppColors.goldBorder,
                            width: 1.4,
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.content_copy,
                              size: 13,
                              color: AppColors.textDark,
                            ),
                            SizedBox(width: 3),
                            Text(
                              'Copy',
                              style: TextStyle(
                                color: AppColors.textDark,
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                // White pill + golden chevron circle — enters agency room.
                InkWell(
                  borderRadius: BorderRadius.circular(24),
                  onTap: enterAgencyRoom,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 4, 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      border: AppColors.goldCardBorder(width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.goldBorder.withValues(alpha: 0.22),
                          blurRadius: 6,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Your Agency Room',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w900,
                              fontSize: 14.5,
                            ),
                          ),
                        ),
                        AssetIcon(
                          asset: 'assets/generated/icon_chevron_gold.webp',
                          size: 34,
                          fallback: Icons.chevron_right,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Your Room card (v1.9.0): title = own room name (tap title to
  /// rename), icon/PK area tap sets room DP, arrow enters own room.
  Widget _myRoomCard(BuildContext context, AppState state, List<Room> myRooms) {
    final me = state.currentUser!;
    final room = state.myRoom;
    // v2.0.0 — white card, thick golden border (client ref); rename /
    // DP / enter functions unchanged.
    return GoldCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Icon / PK area — tap to set room DP.
          InkWell(
            onTap: room == null
                ? () => _createRoomDialog(context, state)
                : () async {
                    final bytes = await pickPhotoBytes();
                    if (bytes != null) {
                      await state.setMyRoomPhoto(bytes);
                      if (context.mounted) {
                        showToast(context, 'Room DP updated');
                      }
                    }
                  },
            child: Stack(
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFB74D), Color(0xFFF57C00)],
                    ),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: room?.photoBytes != null
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(14),
                          child: Image.memory(
                            room!.photoBytes!,
                            width: 58,
                            height: 58,
                            fit: BoxFit.cover,
                          ),
                        )
                      : const Center(
                          child: AssetIcon(
                            asset: 'assets/generated/icon_room.webp',
                            size: 46,
                            fallback: Icons.home_filled,
                          ),
                        ),
                ),
                Positioned(
                  right: 4,
                  bottom: 4,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(7),
                    ),
                    child: Text(
                      me.countryCode,
                      style: const TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        color: AppColors.textDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title — tap to rename the room.
                InkWell(
                  onTap: room == null
                      ? () => _createRoomDialog(context, state)
                      : () => _renameRoomDialog(context, state),
                  child: Row(
                    children: [
                      Flexible(
                        child: Text(
                          room?.name ?? 'Your Room',
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w900,
                            fontSize: 15.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.edit,
                        size: 14,
                        color: AppColors.goldDeep,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  room == null
                      ? "Let's party with friends now!"
                      : 'Tap name to rename · tap icon for DP',
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Golden chevron circle — enter own room.
          InkWell(
            borderRadius: BorderRadius.circular(22),
            onTap: () => _openMyRoom(context, state, myRooms),
            child: const AssetIcon(
              asset: 'assets/generated/icon_chevron_gold.webp',
              size: 40,
              fallback: Icons.arrow_forward,
            ),
          ),
        ],
      ),
    );
  }

  void _renameRoomDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController(text: state.myRoom?.name ?? '');
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Room Name'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(labelText: 'Room name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          GoldButton(
            label: 'Save',
            compact: true,
            onPressed: () async {
              await state.renameMyRoom(ctrl.text);
              if (ctx.mounted) Navigator.pop(ctx);
              if (context.mounted) showToast(context, 'Room name updated');
            },
          ),
        ],
      ),
    );
  }

  Future<void> _openMyRoom(
    BuildContext context,
    AppState state,
    List<Room> myRooms,
  ) async {
    final room = state.myRoom ?? (myRooms.isEmpty ? null : myRooms.first);
    if (room == null) {
      _createRoomDialog(context, state);
      return;
    }
    await state.enterRoom(room);
    if (context.mounted) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const VoiceRoomScreen()),
      );
    }
  }

  void _onBannerTap(
    BuildContext context,
    AppState state,
    PopularBanner banner,
  ) {
    switch (banner.kind) {
      case 'logo':
        break; // Apni Duniya logo banner — brand strip, no destination
      case 'coins':
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => const RechargeCenterScreen(openRechargePage: true),
          ),
        );
      case 'asia':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const VipScreen()),
        );
      case 'pk':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const ManagerScreen()),
        );
      case 'join':
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AgencyScreen()),
        );
      case 'event':
        if (banner.payload.isNotEmpty) {
          final event = eventCatalog
              .where((e) => e.key == banner.payload)
              .firstOrNull;
          if (event != null) {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => EventDetailScreen(event: event),
              ),
            );
            return;
          }
        }
        setState(() => _tab = 2);
    }
  }

  Widget _topTab(String label, bool active, VoidCallback onTap) {
    return BrandInteraction(
      selected: active,
      onTap: onTap,
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontWeight: FontWeight.w900,
              fontSize: 17.5,
              color: active ? AppColors.primary : AppColors.textMuted,
            ),
          ),
          const SizedBox(height: 3),
          AnimatedContainer(
            duration: AppMotion.duration(context),
            height: 3.5,
            width: active ? 36 : 12,
            decoration: BoxDecoration(
              color: active ? AppColors.goldBorder : Colors.transparent,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ],
      ),
    );
  }

  /// Hot / New / Country (v2.0.0 client fix): the golden underline is
  /// centered under the LABEL TEXT only — the Hot flame icon sits
  /// outside the text column, so it cannot shift the underline.
  Widget _segmentTab(String label, int index, {bool showFlame = false}) {
    final selected = _segment == index;
    return Expanded(
      child: BrandInteraction(
        selected: selected,
        onTap: () => setState(() => _segment = index),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (showFlame) ...[
              const LottieAnim(asset: AnimCatalog.lottieHot, size: 20),
              const SizedBox(width: 2),
            ],
            Column(
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 15,
                    color: selected ? AppColors.primary : AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 3),
                AnimatedContainer(
                  duration: AppMotion.duration(context),
                  height: 3.5,
                  width: selected ? 32 : 12,
                  decoration: BoxDecoration(
                    color: selected ? AppColors.goldBorder : Colors.transparent,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Recently / Following / Joined (v2.0.0 ref): big golden 3D icon +
  /// bold label, golden underline when selected.
  Widget _mineTab(String asset, IconData fallback, String label, int index) {
    final selected = _mineFilter == index;
    return Expanded(
      child: BrandInteraction(
        selected: selected,
        onTap: () => setState(() => _mineFilter = index),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AssetIcon(asset: asset, size: 30, fallback: fallback),
                const SizedBox(width: 5),
                Flexible(
                  child: Text(
                    label,
                    style: TextStyle(
                      fontWeight: FontWeight.w900,
                      fontSize: 14,
                      color: selected ? AppColors.primary : AppColors.textMuted,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 3),
            AnimatedContainer(
              duration: AppMotion.duration(context),
              height: 3.5,
              width: selected ? 38 : 12,
              decoration: BoxDecoration(
                color: selected ? AppColors.goldBorder : Colors.transparent,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Wealth / Family tile (v2.0.0 ref): white, thick golden border,
  /// big icon, bold black text, chevron.
  Widget _featureTile(
    BuildContext context,
    String asset,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    // v2.1.0 (client point 2): 'Wealth' must stay on ONE line like
    // 'Family' (it wrapped as Wealt/h). Slightly smaller icon/padding
    // plus a scale-down FittedBox + no-wrap text guarantee one line
    // on narrow phones for both tiles.
    return GoldCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
      onTap: onTap,
      child: Row(
        children: [
          AssetIcon(asset: asset, size: 30, fallback: icon),
          const SizedBox(width: 4),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.center,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                style: const TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 16.5,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ),
          const Icon(Icons.chevron_right, color: AppColors.textMuted, size: 18),
        ],
      ),
    );
  }

  List<Widget> _countrySection(
    BuildContext context,
    List<Room> rooms,
    String home,
  ) {
    final selected =
        _selectedCode ?? (flagNames.containsKey(home) ? home : 'pk');
    final filtered = rooms
        .where((r) => r.owner.countryCode.toLowerCase() == selected)
        .toList();
    final codes = <String>{
      if (flagNames.containsKey(home)) home,
      'pk',
      'in',
      selected,
      for (final room in rooms) room.owner.countryCode.toLowerCase(),
      ...flagNames.keys,
    };
    return [
      Row(
        children: [
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final code in codes.where(flagNames.containsKey).take(8))
                    Padding(
                      padding: const EdgeInsets.only(right: 6),
                      child: ChoiceChip(
                        key: ValueKey('country-$code'),
                        selected: selected == code,
                        showCheckmark: false,
                        selectedColor: const Color(0xffffde85),
                        backgroundColor: Colors.white,
                        avatar: CountryBadge(code: code, size: 21),
                        label: Text(
                          flagNames[code]!,
                          style: const TextStyle(
                            color: AppColors.textDark,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        side: BorderSide(
                          color: selected == code
                              ? AppColors.goldDark
                              : AppColors.goldBorder,
                        ),
                        onSelected: (_) => setState(() => _selectedCode = code),
                      ),
                    ),
                ],
              ),
            ),
          ),
          TextButton(
            onPressed: _pickCountry,
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [Text('More'), Icon(Icons.chevron_right, size: 16)],
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          CountryBadge(code: selected, size: 25),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '${flagNames[selected]} · ${filtered.length} ${filtered.length == 1 ? "room" : "rooms"}',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
      const SizedBox(height: 10),
      if (filtered.isEmpty)
        Padding(
          padding: const EdgeInsets.all(18),
          child: Text(
            'No rooms available in ${flagNames[selected]}.',
            textAlign: TextAlign.center,
          ),
        )
      else
        _roomGrid(context, filtered, ranked: true),
    ];
  }

  Future<void> _pickCountry() async {
    var query = '';
    final code = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, update) {
          final matches = flagNames.entries
              .where(
                (e) => e.value.toLowerCase().contains(query) || e.key == query,
              )
              .toList();
          return Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: FractionallySizedBox(
              heightFactor: .84,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      decoration: const InputDecoration(
                        prefixIcon: Icon(Icons.search),
                        hintText: 'Find a country',
                      ),
                      onChanged: (v) =>
                          update(() => query = v.trim().toLowerCase()),
                    ),
                  ),
                  Expanded(
                    child: matches.isEmpty
                        ? const Center(child: Text('No matching country'))
                        : ListView.builder(
                            key: ValueKey(query),
                            itemCount: matches.length,
                            itemBuilder: (_, i) {
                              final item = matches[i];
                              return ListTile(
                                leading: CountryBadge(code: item.key, size: 32),
                                title: Text(item.value),
                                trailing: Text(item.key.toUpperCase()),
                                onTap: () => Navigator.pop(ctx, item.key),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
    if (mounted && code != null) setState(() => _selectedCode = code);
  }

  /// 2-column gold-frame room card (v1.7.0): cover art, name in white
  /// bold with shadow, country text chip, avatar row + online count.
  /// v1.8.0: on the ranked (Hot) grid a gold rank corner + crown are
  /// added, matching the client's Popular design.
  Widget _roomGrid(
    BuildContext context,
    List<Room> rooms, {
    bool ranked = false,
    bool starBadge = false,
  }) {
    if (rooms.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(18),
        child: Text(
          'No rooms available. Tap + to create your room.',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.textDark),
        ),
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 0.82,
      ),
      itemCount: rooms.length,
      itemBuilder: (_, i) {
        final room = rooms[i];
        final state = context.read<AppState>();
        final seated = [
          room.owner,
          if (state.activeRoom?.id == room.id)
            ...state.seats
                .map((x) => x.user)
                .whereType<AppUser>()
                .where((u) => u.id != room.owner.id)
                .take(3),
        ];
        return InkWell(
          onTap: () async {
            await state.enterRoom(room);
            if (context.mounted) {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const VoiceRoomScreen()),
              );
            }
          },
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              // v2.0.0 — thick golden border (client ref).
              border: Border.all(color: AppColors.goldBorder, width: 3),
              boxShadow: [
                BoxShadow(
                  color: AppColors.goldBorder.withValues(alpha: 0.25),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  GeneratedImage(
                    asset: HobyData.coverAssetForRoom(room.id),
                    fallbackIcon: Icons.music_note,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.65),
                        ],
                      ),
                    ),
                  ),
                  // v2.1.0 (client point 3): rank number badge ONLY on
                  // Top 1, 2, 3 — no numbers on any other room.
                  if (ranked && i < 3)
                    Positioned(
                      left: 0,
                      top: 0,
                      child: ClipPath(
                        clipper: _RankCornerClipper(),
                        child: Container(
                          width: 46,
                          height: 46,
                          decoration: const BoxDecoration(
                            gradient: AppColors.goldGradient,
                          ),
                        ),
                      ),
                    ),
                  if (ranked && i < 3)
                    Positioned(
                      left: 6,
                      top: 3,
                      child: Text(
                        '${i + 1}',
                        style: const TextStyle(
                          color: AppColors.goldText,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  // v2.0.0: Popular (ranked) keeps the golden star badge
                  // top-right; Mine/other grids show the pink heart in a
                  // white circle, exactly like the client's LEFT refs.
                  if (starBadge)
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          gradient: AppColors.goldPillGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.goldDeep,
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.star,
                          color: AppColors.goldText,
                          size: 18,
                        ),
                      ),
                    )
                  else
                    Positioned(
                      right: 8,
                      top: 8,
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black38,
                              blurRadius: 4,
                              offset: Offset(0, 2),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.favorite,
                          color: AppColors.pink,
                          size: 18,
                        ),
                      ),
                    ),
                  Positioned(
                    left: 10,
                    right: 10,
                    bottom: 10,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          room.name,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 12.5,
                            shadows: [
                              Shadow(color: Colors.black54, blurRadius: 4),
                            ],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 7,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.9),
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: Text(
                                room.owner.countryCode,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.textDark,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: SizedBox(
                                height: 20,
                                child: Stack(
                                  children: [
                                    for (
                                      var j = 0;
                                      j < seated.length && j < 4;
                                      j++
                                    )
                                      Positioned(
                                        left: j * 14,
                                        child: UserAvatar(
                                          user: seated[j],
                                          size: 20,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const Icon(
                              Icons.group,
                              size: 13,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              formatCount(room.online),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _createRoomDialog(BuildContext context, AppState state) {
    final ctrl = TextEditingController(
      text:
          state.myRoom?.name ??
          "${state.currentUser!.name.split(' ').first}'s Room",
    );
    String category = 'Chat';
    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setD) => AlertDialog(
          title: const Text('Create Room'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: ctrl,
                decoration: const InputDecoration(labelText: 'Room name'),
              ),
              const SizedBox(height: 12),
              DropdownButton<String>(
                value: category,
                isExpanded: true,
                items: ['Chat', 'Music', 'Games', 'Love']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setD(() => category = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                final name = ctrl.text.trim();
                Navigator.pop(ctx);
                if (name.isEmpty) return;
                await state.createRoom(name: name, category: category);
                if (context.mounted) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const VoiceRoomScreen()),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Gold rank corner (v1.8.0): a right-triangle clipped from the
/// top-left corner of a room card, like the client's .rank style.
class _RankCornerClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    return Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, 0)
      ..lineTo(0, size.height)
      ..close();
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
