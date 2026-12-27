import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';
import 'recharge_center_screen.dart';
import 'agency_screen.dart';
import 'settings_screen.dart';
import 'vip_screen.dart';
import 'auth_screens.dart';
import 'mall_screen.dart';
import 'honor_screen.dart';
import 'levels_screen.dart';
import 'cp_screen.dart';
import 'profile_settings_screen.dart';
import 'manager_screen.dart';
import 'wallet_screen.dart';
import 'nobility_screen.dart';
import 'family_screen.dart';
import 'task_center_screen.dart';
import '../widgets/popups.dart';
import 'gift_records_screen.dart';
import 'coin_seller_screen.dart';
import '../services/photo_picker.dart';

/// Me / Profile section — v2.0.0 client golden design (thick golden
/// border on EVERY card, big golden 3D icons, bold black titles),
/// v2.1.0 points 12–14: small shining Sending/Receiving badges +
/// role tags beside them + achieved-tags line below. Menu order +
/// role gating exactly as before.
class MeScreen extends StatelessWidget {
  const MeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final me = state.currentUser;
    if (me == null) return const SizedBox();
    return Container(
      decoration: const BoxDecoration(gradient: AppColors.headerGradient),
      child: SafeArea(
        child: Column(
          children: [
            // Profile header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Row(
                children: [
                  // v1.9.0 — tapping DP changes the DP; equipped frame shows.
                  InkWell(
                    onTap: () async {
                      final bytes = await pickPhotoBytes();
                      if (bytes != null) {
                        await state.setProfilePhoto(bytes);
                        if (context.mounted) {
                          showToast(context, 'Profile photo updated');
                        }
                      }
                    },
                    child: Stack(
                      children: [
                        UserAvatar(
                          user: me,
                          size: 64,
                          showFrame: true,
                          frameAsset: state.equippedFrameAsset,
                        ),
                        Positioned(
                          right: 0,
                          bottom: 0,
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              gradient: AppColors.goldGradient,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: Colors.white,
                                width: 1.5,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt,
                              size: 12,
                              color: AppColors.goldText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                me.name,
                                style: const TextStyle(
                                  color: AppColors.textDark,
                                  fontSize: 19,
                                  fontWeight: FontWeight.w900,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (me.verified)
                              const Icon(
                                Icons.verified,
                                color: AppColors.goldDark,
                                size: 17,
                              ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                gradient: AppColors.goldGradient,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CountryBadge(code: me.countryCode, size: 18),
                                  const SizedBox(width: 4),
                                  Text(
                                    me.countryCode.toUpperCase(),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w900,
                                      color: AppColors.goldText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          key: const Key('profile_identity'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              InkWell(
                                onTap: () async {
                                  await Clipboard.setData(
                                    ClipboardData(text: me.id),
                                  );
                                  if (context.mounted) {
                                    showToast(context, 'ID copied: ${me.id}');
                                  }
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Flexible(
                                        child: Text(
                                          'ID: ${me.id} · ${me.countryName}',
                                          style: const TextStyle(
                                            color: AppColors.textMuted,
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      const Icon(
                                        Icons.copy_rounded,
                                        size: 16,
                                        color: AppColors.goldDark,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              if (state.myFamily != null)
                                InkWell(
                                  onTap: () => Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const FamilyScreen(initialTab: 1),
                                    ),
                                  ),
                                  child: RoleTagChip(
                                    label: state.myFamily!.name,
                                  ),
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 3),
                        // v2.1.0 points 12/13 (client) — SMALL glossy shining
                        // Sending + Receiving badges (Hoby size; the old 5/5
                        // buttons were far too big), with the real role tag(s)
                        // beside them (Agency / Coin Seller / Manager /
                        // Official — only when the user actually holds the
                        // role). Tap opens the Level page on the matching tab.
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          key: const Key('profile_roles'),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            spacing: 5,
                            children: [
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        const LevelsScreen(initialWealth: true),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: SmallLevelBadge(
                                    level: state.wealthLevel,
                                    sending: true,
                                  ),
                                ),
                              ),
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const LevelsScreen(
                                      initialWealth: false,
                                    ),
                                  ),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 3,
                                  ),
                                  child: SmallLevelBadge(
                                    level: state.charmLevel,
                                    sending: false,
                                  ),
                                ),
                              ),
                              ...state.roleTags.map(
                                (t) => RoleTagChip(label: t),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        HonorIcons(state.profileHonors),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit, color: AppColors.deepPurple),
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProfileSettingsScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _stat('Followings', '${me.following}'),
                _stat('Follower', '${me.followers}'),
                _stat('Visitor', '—'),
                _stat(
                  'Gifts',
                  '${state.ledger.where((e) => e.type.name == 'giftSent').length}',
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // VIP banner (generated art, own crest — no Hoby logo),
                  // thick golden border (v2.0.0).
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const VipScreen()),
                    ),
                    child: Container(
                      height: 84,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: AppColors.goldCardBorder(width: 2.5),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            const GeneratedImage(
                              asset: 'assets/generated/vip_banner.webp',
                              fallbackIcon: Icons.workspace_premium,
                            ),
                            Container(
                              color: Colors.black.withValues(alpha: 0.25),
                            ),
                            const Positioned(
                              left: 16,
                              top: 14,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'VIP',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900,
                                      shadows: [
                                        Shadow(
                                          color: Colors.black54,
                                          blurRadius: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                  Text(
                                    'Unlock exclusive privileges',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Positioned(
                              right: 14,
                              top: 30,
                              child: Text(
                                'Unlock Now >',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  // Wallet card — two currencies (Coins + Diamonds),
                  // thick golden border (v2.0.0 client).
                  GoldCard(
                    padding: const EdgeInsets.all(16),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const WalletScreen()),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: _walletMini(
                            'assets/generated/icon_coins.webp',
                            Icons.monetization_on,
                            'Coins',
                            formatCount(state.coins),
                          ),
                        ),
                        Expanded(
                          child: _walletMini(
                            'assets/generated/icon_diamond.webp',
                            Icons.diamond,
                            'Diamonds',
                            formatCount(state.diamonds),
                          ),
                        ),
                        const Icon(
                          Icons.chevron_right,
                          color: AppColors.textMuted,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Shortcuts — golden border card (v2.0.0); Recharge
                  // icon is the new prettier golden wallet+coins.
                  GoldCard(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        _shortcutImage(
                          context,
                          'assets/generated/icon_recharge_new.webp',
                          Icons.monetization_on,
                          'Recharge',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const RechargeCenterScreen(),
                            ),
                          ),
                        ),
                        _shortcutImage(
                          context,
                          'assets/generated/icon_mall2.webp',
                          Icons.storefront,
                          'Mall',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const MallScreen(),
                            ),
                          ),
                        ),
                        _shortcutImage(
                          context,
                          'assets/generated/icon_task2.webp',
                          Icons.task_alt,
                          'Task',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TaskCenterScreen(),
                            ),
                          ),
                        ),
                        _shortcutImage(
                          context,
                          'assets/generated/icon_honor2.webp',
                          Icons.emoji_events,
                          'Honor',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const HonorScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Menu order (client): Manager → Coin Seller → Agency
                  // → Level → Family → Relationship → Invite Friends →
                  // Nobility → Daily Rewards → Join Agency (if not
                  // agency) → Host Center (if host) → Gift Records.
                  // Role gating exactly as before. Golden border card,
                  // big golden 3D icon on EVERY row (v2.0.0).
                  GoldCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        if (state.isPkManager)
                          _menuAsset(
                            context,
                            'assets/generated/icon_crown_gold2.webp',
                            Icons.admin_panel_settings,
                            'Manager',
                            'Manager dashboard — agencies, bans, complaints',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const ManagerScreen(),
                              ),
                            ),
                          ),
                        if (state.isCoinSeller)
                          _menuAsset(
                            context,
                            'assets/generated/icon_star_coin.webp',
                            Icons.monetization_on,
                            'Coin Seller',
                            'Coin Seller Dashboard — balance & transfers',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const CoinSellerScreen(),
                              ),
                            ),
                          ),
                        if (state.canSeeAgency)
                          _menuAsset(
                            context,
                            'assets/generated/icon_agency.webp',
                            Icons.groups,
                            'Agency',
                            me.isAgencyOwner
                                ? 'My agency dashboard'
                                : 'Joined: ${state.joinedAgencyName}',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => const AgencyScreen(),
                              ),
                            ),
                          ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_level.webp',
                          Icons.bar_chart,
                          'Level',
                          'Wealth Lv.${state.wealthLevel} · Charm Lv.${state.charmLevel}',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const LevelsScreen(),
                            ),
                          ),
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_family.webp',
                          Icons.family_restroom,
                          'Family',
                          state.myFamily == null
                              ? 'Create or join a family'
                              : state.myFamily!.name,
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const FamilyScreen(),
                            ),
                          ),
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_cp.webp',
                          Icons.favorite,
                          'Relationship',
                          state.cpPartner == null
                              ? 'My CP & relationship'
                              : 'CP: ${state.cpPartner!.name} · Level ${state.cpLevel}',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const CpScreen()),
                          ),
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_invite.webp',
                          Icons.person_add,
                          'Invite Friends',
                          'Earn rewards for invites',
                          () async {
                            await Clipboard.setData(
                              ClipboardData(
                                text: 'Join me on Apni Duniya! My ID: ${me.id}',
                              ),
                            );
                            if (context.mounted) {
                              showToast(
                                context,
                                'Your invite link has been copied',
                              );
                            }
                          },
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_nobility.webp',
                          Icons.workspace_premium,
                          'Nobility',
                          state.hasActiveNobility
                              ? 'Lv.${state.nobilityLevel} Noble — active'
                              : 'Become a Noble (5 levels)',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const NobilityScreen(),
                            ),
                          ),
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_daily_rewards.webp',
                          Icons.calendar_month,
                          'Daily Rewards',
                          state.signedInToday
                              ? 'Claimed today · Streak ${state.signInStreak} days'
                              : 'Claim today\'s reward',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const TaskCenterScreen(),
                            ),
                          ),
                        ),
                        if (!state.canSeeAgency)
                          _menuAsset(
                            context,
                            'assets/generated/icon_people_coins.webp',
                            Icons.group_add,
                            'Join Agency',
                            'Apply to join an agency',
                            () => _joinAgencyDialog(context, state),
                          ),
                        if (me.isHost ||
                            state.joinedAgencyId != null ||
                            state.myHostRecord != null)
                          _menuAsset(
                            context,
                            'assets/generated/icon_host_center.webp',
                            Icons.mic,
                            'Host Center',
                            'My host record & earnings',
                            () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const AgencyScreen(hostOnly: true),
                              ),
                            ),
                          ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_gift_records.webp',
                          Icons.receipt_long,
                          'Gift Records',
                          'Sent & received gifts',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const GiftRecordsScreen(),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Settings / Logout — golden border card (v2.0.0).
                  GoldCard(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: Column(
                      children: [
                        _menuAsset(
                          context,
                          'assets/generated/icon_settings_gold.webp',
                          Icons.settings,
                          'Settings',
                          'Account, privacy, language',
                          () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const SettingsScreen(),
                            ),
                          ),
                        ),
                        _menuAsset(
                          context,
                          'assets/generated/icon_logout_gold.webp',
                          Icons.logout,
                          'Logout',
                          '',
                          () async {
                            await state.signOut();
                            if (context.mounted) {
                              Navigator.pushAndRemoveUntil(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => const SignInScreen(),
                                ),
                                (_) => false,
                              );
                            }
                          },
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
    );
  }

  Widget _stat(String label, String value) => Column(
    children: [
      Text(
        value,
        style: const TextStyle(
          color: AppColors.textDark,
          fontWeight: FontWeight.w900,
          fontSize: 15,
        ),
      ),
      Text(
        label,
        style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
      ),
    ],
  );

  Widget _shortcutImage(
    BuildContext context,
    String asset,
    IconData fallback,
    String label,
    VoidCallback onTap,
  ) => InkWell(
    onTap: onTap,
    child: Column(
      children: [
        AssetIcon(asset: asset, size: 48, fallback: fallback),
        const SizedBox(height: 5),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w700,
            color: AppColors.textDark,
          ),
        ),
      ],
    ),
  );

  Widget _walletMini(String asset, IconData icon, String label, String value) {
    return Column(
      children: [
        AssetIcon(asset: asset, size: 48, fallback: icon),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.w900,
            fontSize: 14,
            color: AppColors.textDark,
          ),
        ),
        Text(
          label,
          style: const TextStyle(color: AppColors.textMuted, fontSize: 11),
        ),
      ],
    );
  }

  void _joinAgencyDialog(BuildContext context, AppState state) {
    showToast(context, 'Agency registration pending. No application sent.');
  }

  Widget _menuAsset(
    BuildContext context,
    String asset,
    IconData fallback,
    String title,
    String sub,
    VoidCallback onTap,
  ) => ListTile(
    leading: AssetIcon(asset: asset, size: 44, fallback: fallback),
    title: Text(
      title,
      textAlign: TextAlign.center,
      style: const TextStyle(
        fontWeight: FontWeight.w900,
        fontSize: 15.5,
        color: AppColors.textDark,
      ),
    ),
    subtitle: sub.isEmpty
        ? null
        : Text(
            sub,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12, color: Color(0xFF666666)),
          ),
    trailing: const Icon(
      Icons.chevron_right,
      size: 20,
      color: AppColors.textMuted,
    ),
    onTap: onTap,
  );
}
