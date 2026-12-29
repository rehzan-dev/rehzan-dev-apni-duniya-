import 'package:material_ui/material_ui.dart';

import '../data/hoby_data.dart';
import '../theme/app_theme.dart';
import 'common.dart';

/// Games sheet (client 2026-12-30): game icon on the front screen and
/// in the room opens this sheet. The client has not named the games
/// yet ("woh aap ko hum batayenge konsi konsi game"), so these are the
/// existing game shells only — no invented games, labelled pending.
void showGamesSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const AssetIcon(
                  asset: 'assets/generated/icon_gamepad.webp',
                  size: 34,
                  fallback: Icons.sports_esports,
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Games',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                ),
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => Navigator.pop(ctx),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const Text(
              'Games are pending — the client will confirm which games to add.',
              style: TextStyle(color: AppColors.textMuted, fontSize: 12.5),
            ),
            const SizedBox(height: 12),
            GridView.count(
              crossAxisCount: 4,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final (name, icon, _) in HobyData.gameEntries)
                  InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () => showToast(
                      context,
                      '$name — pending client confirmation',
                    ),
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: AppColors.goldPillGradient,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.goldDeep),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(icon, size: 30, color: AppColors.textDark),
                          const SizedBox(height: 4),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: Text(
                              name,
                              textAlign: TextAlign.center,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textDark,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
