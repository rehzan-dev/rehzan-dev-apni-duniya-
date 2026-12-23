import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../data/hoby_data.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Task Center + Daily Rewards (Hoby-style, v1.6.0) — daily tasks with
/// coin rewards and a 7-day sign-in strip ("Sign in 7 days to get a
/// surprise"). Rewards are DEMO values until the client confirms them.
class TaskCenterScreen extends StatelessWidget {
  const TaskCenterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Task Center',
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 7-day Daily Rewards
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: AppColors.headerGradient,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: AppColors.gold.withValues(alpha: 0.7)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_month,
                      color: AppColors.goldDark,
                      size: 24,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Daily Rewards',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                    ),
                    // Hoby daily-enter effect (SVGA, staged).
                    const SvgaAnim(
                      asset: AnimCatalog.svgaDailyEnter,
                      size: 28,
                      fallbackIcon: Icons.celebration,
                      fallbackColor: AppColors.goldDark,
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        gradient: AppColors.goldGradient,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        'Streak: ${state.signInStreak} day${state.signInStreak == 1 ? '' : 's'}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 11.5,
                          color: AppColors.deepPurple,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                const Text(
                  'Daily rewards are pending verification. No coins will be added.',
                  style: TextStyle(color: AppColors.textMuted, fontSize: 12),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (int i = 0; i < 7; i++)
                      Expanded(child: _dayBox(context, state, i + 1)),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: GoldButton(
                    label: state.signedInToday
                        ? 'Claimed for today'
                        : 'Claim Today\'s Reward',
                    onPressed: state.signedInToday
                        ? null
                        : () {
                            final reward = state.claimDailyReward();
                            if (reward == null) {
                              showToast(
                                context,
                                'Reward verification pending. No coins added.',
                              );
                            } else {
                              // Daily sign-in surprise video (Hoby sign_suprice).
                              showDialog(
                                context: context,
                                builder: (ctx) => Dialog(
                                  backgroundColor: Colors.black,
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const AlphaVideo(
                                        asset: AnimCatalog.videoSignSurprise,
                                      ),
                                      Padding(
                                        padding: const EdgeInsets.all(14),
                                        child: Column(
                                          children: [
                                            Text(
                                              reward.isFrame
                                                  ? 'Daily reward claimed: ${reward.frameName} — in My Pocket!'
                                                  : 'Daily reward claimed: +${reward.coins} coins!',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w800,
                                                fontSize: 15,
                                              ),
                                            ),
                                            const SizedBox(height: 10),
                                            GoldButton(
                                              label: 'Awesome',
                                              onPressed: () =>
                                                  Navigator.pop(ctx),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'Daily Tasks',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const SizedBox(height: 4),
          const Text(
            'Task rewards are pending approval.',
            style: TextStyle(color: AppColors.textMuted, fontSize: 12),
          ),
          const SizedBox(height: 10),
          ...state.dailyTasks.map(
            (task) => Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(13),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: task.done
                            ? AppColors.success.withValues(alpha: 0.15)
                            : AppColors.purple.withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        task.done ? Icons.check_circle : Icons.task_alt,
                        color: task.done ? AppColors.success : AppColors.purple,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                          Text(
                            task.description,
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Row(
                            children: [
                              AssetIcon(
                                asset: 'assets/generated/icon_coins.webp',
                                size: 16,
                                fallback: Icons.monetization_on,
                              ),
                              Text(
                                ' Pending',
                                style: TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  color: AppColors.goldDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    GoldButton(
                      label: task.done ? 'Done' : 'Claim',
                      compact: true,
                      onPressed: task.done
                          ? null
                          : () {
                              final err = state.completeTask(task.id);
                              showToast(
                                context,
                                err ??
                                    'Task complete: +${task.rewardCoins} coins!',
                              );
                            },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dayBox(BuildContext context, AppState state, int day) {
    final claimed = state.signedInToday
        ? state.signInStreak >= day
        : day < state.nextSignInDay;
    final isToday = !state.signedInToday && state.nextSignInDay == day;
    final reward = HobyData.signInRewardDays[day - 1];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
      decoration: BoxDecoration(
        gradient: claimed
            ? AppColors.goldGradient
            : (isToday ? AppColors.pinkGradient : null),
        color: claimed || isToday ? null : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Column(
        children: [
          if (reward.isFrame)
            AssetIcon(
              asset: reward.frameAsset!,
              size: 30,
              fallback: Icons.crop_square,
            )
          else
            const AssetIcon(
              asset: 'assets/generated/icon_coins.webp',
              size: 30,
              fallback: Icons.monetization_on,
            ),
          const SizedBox(height: 3),
          Text(
            'Day $day',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: isToday ? Colors.white : AppColors.textDark,
            ),
          ),
          Text(
            reward.isFrame ? 'Frame' : 'Coins',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w700,
              color: isToday ? Colors.white : AppColors.textMuted,
            ),
          ),
        ],
      ),
    );
  }
}
