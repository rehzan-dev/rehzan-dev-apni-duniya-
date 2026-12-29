import 'seed.dart';
import 'flag_names.dart';
import 'hoby_data.dart';

String art(String file) => 'assets/generated/$file.webp';
const eventIcons = {
  'lucky_star': 'lucky_star_big',
  'customized_gift_battle': 'client_custom',
  'royal_glory': 'gift_crown',
  'weekly_star': 'regal_00',
  'global_star': 'regal_01',
  'weekly_cp': 'client_cp',
  'recharge_activity': 'regal_04',
  'pk_battle': 'regal_02',
  'ramadan': 'event_gift_ramadan',
  'eid': 'event_gift_eid',
  'christmas': 'fest_05',
  'diwali': 'fest_06',
  'new_year': 'fest_09',
  'world_festivals': 'fest_10',
  'chest': 'fest_12',
  'spin': 'fest_13',
  'game_winner': 'regal_03',
  'premium_id': 'regal_07',
  'room_activities': 'cover_party_framed',
  'room_party': 'regal_10',
  'room_star': 'regal_14',
  'hall': 'fest_14',
};
String eventArt(String key) => art(eventIcons[key]!);
const weeklyStars = ['crown_gold', 'golden_apple', 'ice_sword'];
const eventGiftIds = <String, List<String>>{
  'lucky_star': ['lucky_star', 'golden_microphone'],
  'customized_gift_battle': ['client_custom', 'regal_06', 'regal_13'],
  'royal_glory': ['crown_gold', 'regal_07', 'regal_05', 'regal_12'],
  'weekly_star': weeklyStars,
  'weekly_cp': ['client_cp', 'regal_08', 'regal_11'],
  'ramadan': ['event_gift_ramadan', 'fest_00', 'fest_01'],
  'eid': ['event_gift_eid', 'fest_03', 'regal_12'],
  'christmas': ['fest_04', 'fest_05', 'winter_tree'],
  'diwali': ['fest_06', 'fest_07', 'fest_09'],
  'new_year': ['fest_08', 'fest_09', 'fest_11'],
  'world_festivals': ['fest_10', 'fest_11', 'fest_03'],
  'hall': ['fest_14', 'regal_00', 'regal_09'],
  'chest': ['fest_12', 'fest_15', 'diamond_gift'],
  'spin': ['fest_13', 'regal_15', 'regal_04'],
  'room_party': ['regal_09', 'regal_10', 'regal_14'],
  'room_star': ['regal_14', 'regal_09', 'regal_00'],
};
const _names = {
  'lucky_star': 'Lucky Star',
  'golden_microphone': 'Golden Microphone',
  'client_cp': 'Weekly CP',
  'client_custom': 'Custom Gift',
  'event_gift_ramadan': 'Ramadan Lantern',
  'event_gift_eid': 'Eid Crescent',
  'regal_00': 'Weekly Star',
  'regal_04': 'Coins',
  'regal_05': 'Royal Sword',
  'regal_06': 'Ruby Crest',
  'regal_07': 'Royal Crown',
  'regal_08': 'Ruby Heart',
  'regal_09': 'Gold Mic',
  'regal_10': 'Music',
  'regal_11': 'Twin Swans',
  'regal_12': 'Palace',
  'regal_13': 'Violet Crest',
  'regal_14': 'Melody',
  'regal_15': 'Hourglass',
  'fest_00': 'Mosque',
  'fest_01': 'Teapot',
  'fest_03': 'Gift Box',
  'fest_04': 'Sleigh',
  'fest_05': 'Bell',
  'fest_06': 'Diya',
  'fest_07': 'Lotus',
  'fest_08': 'Clock',
  'fest_09': 'Fireworks',
  'fest_10': 'Carnival',
  'fest_11': 'Balloon',
  'fest_12': 'Treasure Chest',
  'fest_13': 'Lucky Spin',
  'fest_14': 'Star Trophy',
  'fest_15': 'Golden Key',
};

class GalleryItem {
  final String id, name, asset;
  final int? price;
  const GalleryItem(this.id, this.name, this.asset, this.price);
  bool get star => weeklyStars.contains(id);
}

String flag(String c) => 'assets/generated/flag_$c.webp';
final gallery = {
  for (final g in Seed.gifts.where((g) => g.imageAsset != null))
    g.id: GalleryItem(g.id, g.name, g.imageAsset!, g.coinPrice),
  for (final (i, box) in HobyData.blindBoxItems.indexed)
    box.id: GalleryItem(
      box.id,
      box.name,
      art('jewel_${i.toString().padLeft(2, '0')}'),
      null,
    ),
  for (final e in _names.entries.where(
    (e) => !Seed.gifts.any((g) => g.id == e.key),
  ))
    e.key: GalleryItem(
      e.key,
      e.value,
      art(switch (e.key) {
        'lucky_star' => 'lucky_star_big',
        'golden_microphone' => 'gift_microphone',
        _ => e.key,
      }),
      null,
    ),
  for (final e in flagNames.entries)
    'flag_${e.key}': GalleryItem('flag_${e.key}', e.value, flag(e.key), 50000),
};
final giftGroups = <String, List<String>>{
  ...HobyData.giftCategories,
  'Gift': [...HobyData.giftCategories['Gift']!, 'ice_sword'],
  'Activity': {
    'microphone',
    ...HobyData.giftCategories['Activity']!,
    ...eventGiftIds.entries
        .where(
          (e) => ![
            'customized_gift_battle',
            'weekly_cp',
            'weekly_star',
            'lucky_star',
          ].contains(e.key),
        )
        .expand((e) => e.value),
  }.toList(),
  'Lucky': HobyData.giftCategories['Lucky']!,
  'Relationship': [
    ...eventGiftIds['weekly_cp']!,
    ...HobyData.giftCategories['Relationship']!,
  ],
  'BlindBox': [for (final item in HobyData.blindBoxItems) item.id],
  'Custom': eventGiftIds['customized_gift_battle']!,
  'Country': [for (final c in flagNames.keys) 'flag_$c'],
  'CP': eventGiftIds['weekly_cp']!,
};
const rewardKinds = {
  'frame': 'Frame',
  'entry': 'Entry',
  'effect': 'Entry Effect',
  'message': 'Room Card',
};
const rewardLevels = [5, 3, 1];
const designs = {
  'lucky_star': 0,
  'customized_gift_battle': 1,
  'royal_glory': 2,
  'weekly_star': 3,
  'global_star': 4,
  'weekly_cp': 5,
  'recharge_activity': 6,
  'pk_battle': 7,
  'ramadan': 8,
  'eid': 9,
  'christmas': 10,
  'diwali': 11,
  'new_year': 12,
  'world_festivals': 13,
  'chest': 14,
  'spin': 15,
  'game_winner': 7,
  'premium_id': 2,
  'room_activities': 1,
  'room_party': 12,
  'room_star': 0,
  'hall': 3,
};
String rewardArt(String event, int vip, String kind) {
  final n = designs[event]!.toString().padLeft(2, '0');
  return art(switch (kind) {
    'frame' => 'ring_$n',
    'entry' => 'gate_$n',
    'vip' => 'vip_hero_$vip',
    _ => 'vip_priv_${vip}_$kind',
  });
}

String numberText(int n) => n.toString().replaceAllMapped(
  RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
  (m) => '${m[1]},',
);
