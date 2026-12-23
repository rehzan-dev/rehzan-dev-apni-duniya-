import 'package:apni_duniya/models/models.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:apni_duniya/theme/app_theme.dart';
import 'package:apni_duniya/state/app_state.dart';
import 'package:apni_duniya/data/demo_data.dart';
import 'package:apni_duniya/data/seed.dart';
import 'package:apni_duniya/screens/agency_screen.dart';
import 'package:apni_duniya/screens/auth_screens.dart';
import 'package:apni_duniya/screens/blind_box_screen.dart';
import 'package:apni_duniya/screens/chat_screen.dart';
import 'package:apni_duniya/screens/coin_seller_screen.dart';
import 'package:apni_duniya/screens/cp_screen.dart';
import 'package:apni_duniya/screens/event_detail_screen.dart';
import 'package:apni_duniya/screens/events_screen.dart';
import 'package:apni_duniya/screens/exchange_screen.dart';
import 'package:apni_duniya/screens/family_screen.dart';
import 'package:apni_duniya/screens/friend_profile_screen.dart';
import 'package:apni_duniya/screens/games_entry_screen.dart';
import 'package:apni_duniya/screens/gift_boxes_screen.dart';
import 'package:apni_duniya/screens/gift_records_screen.dart';
import 'package:apni_duniya/screens/home_screen.dart';
import 'package:apni_duniya/screens/honor_screen.dart';
import 'package:apni_duniya/screens/levels_screen.dart';
import 'package:apni_duniya/screens/mall_screen.dart';
import 'package:apni_duniya/screens/manager_screen.dart';
import 'package:apni_duniya/screens/me_screen.dart';
import 'package:apni_duniya/screens/message_center_screen.dart';
import 'package:apni_duniya/screens/messages_screen.dart';
import 'package:apni_duniya/screens/moment_detail_screen.dart';
import 'package:apni_duniya/screens/moment_screen.dart';
import 'package:apni_duniya/screens/my_pocket_screen.dart';
import 'package:apni_duniya/screens/nobility_screen.dart';
import 'package:apni_duniya/screens/notifications_screen.dart';
import 'package:apni_duniya/screens/pk_flow_screen.dart';
import 'package:apni_duniya/screens/pk_screen.dart';
import 'package:apni_duniya/screens/profile_settings_screen.dart';
import 'package:apni_duniya/screens/rankings_screen.dart';
import 'package:apni_duniya/screens/recharge_center_screen.dart';
import 'package:apni_duniya/screens/red_packet_screen.dart';
import 'package:apni_duniya/screens/room_grid_screen.dart';
import 'package:apni_duniya/screens/room_manager_screen.dart';
import 'package:apni_duniya/screens/room_members_screen.dart';
import 'package:apni_duniya/screens/room_rewards_screen.dart';
import 'package:apni_duniya/screens/room_settings_screen.dart';
import 'package:apni_duniya/screens/room_themes_screen.dart';
import 'package:apni_duniya/screens/room_tools_screen.dart';
import 'package:apni_duniya/screens/rooms_screen.dart';
import 'package:apni_duniya/screens/rooms_tab_screen.dart';
import 'package:apni_duniya/screens/salary_sheet_screen.dart';
import 'package:apni_duniya/screens/search_screen.dart';
import 'package:apni_duniya/screens/settings_screen.dart';
import 'package:apni_duniya/screens/task_center_screen.dart';
import 'package:apni_duniya/screens/vip_screen.dart';
import 'package:apni_duniya/screens/voice_room_screen.dart';
import 'package:apni_duniya/screens/wallet_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    await (FontLoader(
      'Barlow',
    )..addFont(rootBundle.load('assets/fonts/BarlowMedium.ttf'))).load();
  });
  for (final width in [390.0, 320.0]) {
    final state = AppState();
    state.users.addAll(Seed.topUsers());
    state.allRooms.addAll(Seed.rooms(state.users));
    state.moments.add(
      MomentPost(
        id: 'test',
        author: state.users.first,
        text: 'Test',
        time: DateTime.now(),
      ),
    );
    for (final screen in <Widget>[
      const AgencyScreen(),
      const SignInScreen(),
      const MobileSignInScreen(),
      const BlindBoxScreen(),
      const CoinSellerScreen(),
      const CpScreen(),
      const EventsScreen(),
      const ExchangeScreen(),
      const FamilyScreen(),
      const GuardiansScreen(),
      const GamesEntryScreen(),
      const GiftBoxesScreen(),
      const GiftRecordsScreen(),
      const HomeScreen(),
      const HonorScreen(),
      const LevelsScreen(),
      const MallScreen(),
      const ManagerScreen(),
      const MeScreen(),
      const MessagesScreen(),
      const MomentScreen(),
      const MomentPublishScreen(),
      const MyPocketScreen(),
      const NobilityScreen(),
      const NotificationsScreen(),
      const PkFlowScreen(),
      const PkScreen(),
      const ProfileSettingsScreen(),
      const RankingsScreen(),
      const RechargeCenterScreen(),
      const RedPacketScreen(),
      const RoomManagerScreen(),
      const RoomMembersScreen(),
      const RoomSettingsScreen(),
      const RoomThemesScreen(),
      const RoomToolsScreen(),
      const LuckyBagScreen(),
      const EffectsScreen(),
      const RoomsScreen(),
      const RoomsTabScreen(),
      const SalarySheetScreen(),
      const SearchScreen(),
      const SettingsScreen(),
      const TaskCenterScreen(),
      const VipScreen(),
      const VoiceRoomScreen(),
      const WalletScreen(),
      ChatScreen(peer: state.users.first),
      FriendProfileScreen(peer: state.users.first),
      RoomRewardsScreen(room: state.allRooms.first),
      const RoomGridScreen(title: 'Popular', rooms: hotRooms),
      const MessageCenterScreen(),
      MomentDetailScreen(post: state.moments.first),
      EventDetailScreen(event: eventCatalog.first),
      EventDetailScreen(
        event: eventCatalog.firstWhere((e) => e.key == 'lucky_star'),
      ),
      OtpScreen(country: Seed.countries.first, number: '3012345678'),
      ProfileSetupScreen(country: Seed.countries.first),
    ]) {
      testWidgets(
        '$width / ${screen.runtimeType} / ${screen is EventDetailScreen ? screen.event.key : ""}',
        (tester) async {
          SharedPreferences.setMockInitialValues({
            'user_name': 'Amber',
            'user_id': '111',
          });
          if (!state.isSignedIn) {
            await state.restoreSession();
            await state.enterRoom(state.allRooms.first);
          }
          tester.view.devicePixelRatio = 1;
          tester.view.physicalSize = Size(width, width == 320 ? 568 : 844);
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            ChangeNotifierProvider.value(
              value: state,
              child: MaterialApp(
                theme: AppTheme.light(),
                home: Scaffold(body: screen),
              ),
            ),
          );
          await tester.pump(const Duration(milliseconds: 350));
          await tester.pumpWidget(const SizedBox.shrink());
          await tester.pump(const Duration(seconds: 4));
        },
      );
    }
  }
}
