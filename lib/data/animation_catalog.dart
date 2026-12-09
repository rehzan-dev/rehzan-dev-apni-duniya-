/// Hoby animation catalog — every animation file copied from the Hoby
/// APK and where it plays in Apni Duniya (v1.6.0).
///
/// Formats: Lottie plays now (lottie package). PAG plays natively on
/// Android/iOS (pag package) and falls back to a Lottie on web.
/// SVGA files are COPIED and trigger-wired through SvgaAnim but do NOT
/// play in this build — no SVGA player works on Flutter 3.24.5 /
/// Dart 3.5.4 (see anim_widgets.dart); they play after a Flutter
/// upgrade. MP4s play via video_player, cropped to the left (color)
/// half of Hoby's side-by-side color+alpha frames.
///
/// Sizes: SVGA 60 files ~15.0 MB · PAG 14 files ~2.6 MB · Lottie 22
/// files ~7.6 MB · MP4 10 files ~8.1 MB — ~33.3 MB of animation assets
/// in total (Hoby itself is a 116 MB APK).
class AnimCatalog {
  // ---- Lottie (assets/animations/lottie/) — plays now ----
  static const lottieLoading = 'assets/animations/lottie/loading.json';
  static const lottieLoadingNew = 'assets/animations/lottie/loading_new.json';
  static const lottieCenterLoading = 'assets/animations/lottie/center_loading.json';
  static const lottieHot = 'assets/animations/lottie/hot.json';
  static const lottieHot1 = 'assets/animations/lottie/hot1.json';
  static const lottieBlindBoxNormal = 'assets/animations/lottie/blindBox_bling_box_normal.json';
  static const lottieBlindBoxComboBg = 'assets/animations/lottie/blindBox_bling_box_combo_bg.json';
  static const lottieBlindBoxSettlementWaiting = 'assets/animations/lottie/blindBox_bling_box_settlement_waiting.json';
  static const lottieBlindBoxComboClick = 'assets/animations/lottie/blindBox_combo_btn_click.json';
  static const lottieBlindBoxComboCountDown = 'assets/animations/lottie/blindBox_combo_btn_count_down.json';
  static const lottieGalleryProgress = 'assets/animations/lottie/blindBoxGallery_blind_box_bg_gallery_progress.json';
  static const lottieCannonFire = 'assets/animations/lottie/luckyGift_cannon_fire.json';
  static const lottieCannonHit = 'assets/animations/lottie/luckyGift_cannon_hit_1.json';
  static const lottieCannonButtonDown = 'assets/animations/lottie/luckyGift_cannon_button_down.json';
  static const lottieNobleBuySuccess = 'assets/animations/lottie/noble_buy_success.json';
  static const lottieOnlineBoy = 'assets/animations/lottie/online_boy.json';
  static const lottieOnlineGirl = 'assets/animations/lottie/online_girl.json';
  static const lottieLuckyNumber = 'assets/animations/lottie/Lucky_Number.json';
  // NOT wired: combine.json is an empty file (no layers) and cannot
  // play; crying.json is a crying-face animation (no-emoji rule);
  // domain/domain.json + domain/domain_ru.json are Hoby app config,
  // not animations.

  // ---- SVGA (assets/animations/svga/) — staged, plays after upgrade ----
  static const svgaTabRoom = 'assets/animations/svga/ani_tabbar_home_in.svga';
  static const svgaTabMoment = 'assets/animations/svga/ani_tabbar_moment_in.svga';
  static const svgaTabMessage = 'assets/animations/svga/ani_tabbar_message_in.svga';
  static const svgaTabMe = 'assets/animations/svga/ani_tabbar_me_in.svga';
  static const svgaGiftLevel1 = 'assets/animations/svga/broadcast_gift_level1_new.svga';
  static const svgaGiftLevel2 = 'assets/animations/svga/broadcast_gift_level2_new.svga';
  static const svgaGiftLevel3 = 'assets/animations/svga/broadcast_gift_level3_new.svga';
  static const svgaBigBonus = 'assets/animations/svga/broadcast_big_bonus.svga';
  static const svgaTop1 = 'assets/animations/svga/broadcast_top1.svga';
  static const svgaLuckyGift = 'assets/animations/svga/broadcast_lucky_gift.svga';
  static const svgaGiftCp = 'assets/animations/svga/broadcast_gift_cp.svga';
  static const svgaMvip7 = 'assets/animations/svga/broadcast_mvip7.svga';
  static const svgaLuckyBag1 = 'assets/animations/svga/luckyBag_lucky_bag_lv1.svga';
  static const svgaLuckyBag2 = 'assets/animations/svga/luckyBag_lucky_bag_lv2.svga';
  static const svgaLuckyBag3 = 'assets/animations/svga/luckyBag_lucky_bag_lv3.svga';
  static const svgaLuckyBag4 = 'assets/animations/svga/luckyBag_lucky_bag_lv4.svga';
  static const svgaCannonFire = 'assets/animations/svga/luckyGift_cannon_fire.svga';
  static const svgaCannonButtonDown = 'assets/animations/svga/luckyGift_cannon_button_down.svga';
  static const svgaCannonHit1 = 'assets/animations/svga/luckyGift_cannon_hit_1.svga';
  static const svgaSignEnter = 'assets/animations/svga/main_sign_enter.svga';
  static const svgaDailyEnter = 'assets/animations/svga/main_daliy_enter.svga';
  static const svgaRedPacket = 'assets/animations/svga/redPacket_red_packet_normal.svga';
  static const svgaMusicEffect = 'assets/animations/svga/music_music_effect.svga';
  static const svgaMoneyFly = 'assets/animations/svga/money_fly.svga';
  static const svgaRoomGiftIcon = 'assets/animations/svga/ani_icon_room_gift.svga';
  static const svgaBlindBoxBroadcast = 'assets/animations/svga/blindBox_blind_box_broadcast.svga';
  static const svgaBombGameOut = 'assets/animations/svga/bomb_bomb_game_out.svga';
  static const svgaDice = 'assets/animations/svga/game_dice.svga';
  static const svgaLuckyNumber = 'assets/animations/svga/game_lucky_number.svga';
  static const svgaLuckyNumberMic = 'assets/animations/svga/game_lucky_number_mic.svga';
  static const svgaSeedBeanBroadcast = 'assets/animations/svga/game_seed_bean_broadcast.svga';
  static const svgaCommonBroadcast = 'assets/animations/svga/game_common_broadcast.svga';
  static const svgaGameLoading = 'assets/animations/svga/gameLoading_gameloading.svga';
  static const svgaGameMatching = 'assets/animations/svga/ani_game_matching.svga';
  static const svgaRankBg = 'assets/animations/svga/recommend_rankBg.svga';
  static const svgaFamilyBg = 'assets/animations/svga/recommend_familyBg.svga';
  static const svgaFlashCash = 'assets/animations/svga/profile_FlashCash.svga';
  static const svgaProfileCp = 'assets/animations/svga/profile_center_cp.svga';
  static const svgaBankCp = 'assets/animations/svga/bank_cp.svga';
  static const svgaBankTop1 = 'assets/animations/svga/bank_top1.svga';
  static const svgaChibang = 'assets/animations/svga/chibang.svga';
  static const svgaWebLoading = 'assets/animations/svga/ani_web_loading.svga';
  static const svgaLuckyBroadcastCustomize = 'assets/animations/svga/luckyGift_lucky_broadcast_customize.svga';
  static const svgaFirstRechargeBannerEn = 'assets/animations/svga/firstRecharge_banner_first_recharge_en.svga';
  static String svgaNobleMedal(int level) => 'assets/animations/svga/vip_ani_medal_aristocracy_lv$level.svga';
  // _ar / _rtl / _low variants are locale/quality variants of the same
  // effect and are staged in assets (not wired to a separate trigger):
  // blindBox_blind_box_broadcast_ar, broadcast_big_bonus_ar,
  // broadcast_lucky_gift_ar,
  // firstRecharge_banner_first_recharge_{ar,in,pt,tr} (_en is wired),
  // game_common_broadcast_ar, game_seed_bean_broadcast_ar,
  // luckyGift_lucky_broadcast_customize_ar, redPacket_red_packet_rtl.

  // ---- PAG (assets/animations/pag/) — plays natively, Lottie on web ----
  static const pagLuckyGiftRes = 'assets/animations/pag/broadcast_pag_lucky_gift_res.pag';
  static const pagRewardCircle = 'assets/animations/pag/luckyReward_lucky_reward_circle.pag';
  static const pagRewardCoin = 'assets/animations/pag/luckyReward_pag_gift_reward_coin.pag';
  static const pagRewardStart = 'assets/animations/pag/luckyReward_pag_gift_reward_start.pag';
  static const pagRewardEnd = 'assets/animations/pag/luckyReward_pag_gift_reward_end.pag';
  // _low variants are low-quality fallbacks, _ar are Arabic variants —
  // staged in assets, not wired to a separate trigger.

  // ---- MP4 videos (assets/animations/videos/) — plays via video_player ----
  static const videoGalleryTop = 'assets/animations/videos/blindBoxGallery_blind_box_bg_gallery_top.mp4';
  static const videoBlindBoxSettlement = 'assets/animations/videos/blindBox_bling_box_settlement.mp4';
  static const videoBlindBoxCombo = 'assets/animations/videos/blindBox_bling_box_combo.mp4';
  static const videoMagicBox = 'assets/animations/videos/magicBox_magic_box_level_1.mp4';
  static const videoSignSurprise = 'assets/animations/videos/sign_suprice.mp4';
  static const videoFirstRechargeBg = 'assets/animations/videos/firstRecharge_bg.mp4';
  static const videoFirstRechargeTop01 = 'assets/animations/videos/firstRecharge_bg_top_01.mp4';
  static const videoFirstRechargeTop02 = 'assets/animations/videos/firstRecharge_bg_top_02.mp4';
  // NOT wired to a visible trigger: blindBox_bling_box_enter.mp4 shows
  // a "PLEASE RECHARGE" prompt inside the video (wrong message for our
  // flow), and login.mp4 carries the Hoby wordmark in its floor
  // reflection (brand rule). Both files are copied in assets for later.
}
