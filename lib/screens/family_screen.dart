import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../widgets/common.dart';

class FamilyScreen extends StatefulWidget {
  final int initialTab;
  const FamilyScreen({super.key, this.initialTab = 0});
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late int _tab; // 0 Create Family, 1 Join Family, 2 Total Families
  // v1.9.0 — controllers live in State so typed text survives rebuilds.
  final _nameCtrl = TextEditingController();
  final _contributeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab.clamp(0, 2);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _contributeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Family',
      body: ListView(
        padding: const EdgeInsets.only(bottom: 22),
        children: [
          _podium(context, state),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 15),
            child: Row(
              children: [
                for (final (i, title) in [
                  'Create Family',
                  'Join Family',
                  'Total Families',
                ].indexed)
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2),
                      child: _tabChip(i, title),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_tab == 0) ...[
                  ..._createFamilySection(context, state),
                  const SizedBox(height: 16),
                  _topFamiliesTable(context, state),
                ] else if (_tab == 1)
                  ..._joinFamilySection(context, state)
                else
                  ..._totalFamiliesSection(context, state),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Family> _ranked(AppState state) {
    final list = List.of(state.demoFamilies);
    list.sort((a, b) {
      final score = b.monthlyContribution.compareTo(a.monthlyContribution);
      // Preserve the supplied order on ties.
      return score != 0
          ? score
          : state.demoFamilies
                .indexOf(a)
                .compareTo(state.demoFamilies.indexOf(b));
    });
    return list;
  }

  Widget _podium(BuildContext context, AppState state) {
    final list = _ranked(state);
    return Container(
      key: const Key('podium'),
      padding: const EdgeInsets.fromLTRB(7, 7, 7, 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const RadialGradient(
          center: Alignment(0, -.8),
          radius: 1.38,
          colors: [Color(0xff83ffed), Color(0xff0ecbab), Color(0xff00895e)],
        ),
        border: Border.all(color: const Color(0xff75fdd8), width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (final rank in [2, 1, 3])
            Expanded(
              child: Builder(
                builder: (context) {
                  final fam = list.elementAtOrNull(rank - 1);
                  final winner = rank == 1;
                  return InkWell(
                    onTap: fam == null
                        ? null
                        : () => _membersSheet(context, fam),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 3),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Stack(
                            alignment: Alignment.topCenter,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(top: 19),
                                child: Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xff026d59),
                                    border: Border.all(
                                      color: const Color(0xffffd358),
                                      width: 2.6,
                                    ),
                                  ),
                                  child: fam == null
                                      ? SizedBox.square(
                                          dimension: winner ? 54 : 44,
                                          child: Center(
                                            child: Text(
                                              '$rank',
                                              style: const TextStyle(
                                                color: Color(0xffffedaa),
                                                fontSize: 22,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        )
                                      : UserAvatar(
                                          user: fam.owner,
                                          size: winner ? 54 : 44,
                                        ),
                                ),
                              ),
                              Image.asset(
                                'assets/generated/icon_crown_gold2.webp',
                                width: 30,
                                height: 26,
                                fit: BoxFit.contain,
                              ),
                            ],
                          ),
                          Container(
                            width: double.infinity,
                            margin: const EdgeInsets.only(top: 1),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              gradient: AppColors.goldPillGradient,
                              borderRadius: BorderRadius.circular(13),
                              border: Border.all(
                                color: const Color(0xfffff8c0),
                              ),
                              boxShadow: const [
                                BoxShadow(
                                  blurRadius: 5,
                                  color: Color(0x50083723),
                                  offset: Offset(0, 3),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'Top $rank',
                                  style: const TextStyle(
                                    color: Color(0xff412000),
                                    fontWeight: FontWeight.w900,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  fam?.name ?? 'Unranked',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Color(0xff271600),
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (fam != null)
                                  FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      'ID: ${fam.owner.id}',
                                      style: const TextStyle(
                                        color: Color(0xff492300),
                                        fontSize: 11,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          Container(
                            height: winner ? 20 : 9,
                            decoration: const BoxDecoration(
                              borderRadius: BorderRadius.vertical(
                                bottom: Radius.elliptical(55, 10),
                              ),
                              gradient: LinearGradient(
                                colors: [
                                  Color(0xff00845c),
                                  Color(0xff51f9ac),
                                  Color(0xff00b780),
                                  Color(0xff037555),
                                ],
                              ),
                            ),
                          ),
                          if (winner) const SizedBox(height: 6),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  Widget _tabChip(int index, String label) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? Colors.transparent
                : AppColors.gold.withValues(alpha: 0.6),
          ),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 12.5,
              color: selected ? Colors.white : AppColors.textDark,
            ),
          ),
        ),
      ),
    );
  }

  /// v1.8.0 — Create Family (first option): name the family, create it,
  /// and become its owner and first member.
  List<Widget> _createFamilySection(BuildContext context, AppState state) {
    final ctrl = _nameCtrl;
    final fam = state.myFamily;
    return [
      const Text(
        'Create Family',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      const SizedBox(height: 4),
      const Text(
        'Start your own family — you become its owner and first member.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      TextField(
        controller: ctrl,
        decoration: const InputDecoration(
          hintText: 'Family name',
          prefixIcon: Icon(Icons.family_restroom),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        child: GoldButton(
          label: 'Create Family',
          onPressed: () {
            final err = state.createFamily(ctrl.text);
            showToast(
              context,
              err ?? 'Family "${ctrl.text.trim()}" created — welcome, owner!',
            );
            if (err == null) setState(() => _tab = 1);
          },
        ),
      ),
      if (fam != null) ...[
        const SizedBox(height: 16),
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
              Text(
                fam.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              Text(
                'Owner: ${fam.owner.name} · ${fam.members.length} members',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Monthly contribution: ${formatCount(fam.monthlyContribution)} coins',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
        ),
      ],
    ];
  }

  List<Widget> _joinFamilySection(BuildContext context, AppState state) {
    final fam = state.myFamily;
    final ctrl = _contributeCtrl;
    return [
      if (fam != null) ...[
        const Text(
          'My Family',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 8),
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
              Text(
                fam.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 17,
                ),
              ),
              Text(
                'Owner: ${fam.owner.name} · ${fam.members.length} members',
                style: const TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 12.5,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Monthly contribution: ${formatCount(fam.monthlyContribution)} coins',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.goldDark,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: ctrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(hintText: 'Coins amount'),
              ),
            ),
            const SizedBox(width: 10),
            GoldButton(
              label: 'Contribute',
              compact: true,
              onPressed: () {
                final amount = int.tryParse(ctrl.text) ?? 0;
                final err = state.contributeToFamily(amount);
                showToast(
                  context,
                  err ?? 'Thank you for contributing $amount coins!',
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GoldButton(
                label: 'Family Chat',
                compact: true,
                onPressed: () =>
                    showToast(context, 'Family chat opens in the Message tab'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: GoldButton(
                label: 'Leave Family',
                compact: true,
                onPressed: () {
                  state.leaveFamily();
                  showToast(context, 'You left the family');
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
      ],
      const Text(
        'Join a Family',
        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
      ),
      const SizedBox(height: 4),
      const Text(
        'Families need a minimum Charm and Wealth level to join — tap a family to see its rules.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      ...state.demoFamilies.map((f) {
        final joined = state.myFamily?.id == f.id;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    UserAvatar(user: f.owner, size: 46, showFrame: true),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            f.name,
                            style: const TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 15,
                            ),
                          ),
                          Text(
                            'Owner: ${f.owner.name} · ${f.members.length} members',
                            style: const TextStyle(
                              color: AppColors.textMuted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (joined)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.success,
                          borderRadius: BorderRadius.circular(9),
                        ),
                        child: const Text(
                          'JOINED',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                Wrap(
                  runSpacing: 4,
                  children: [
                    _ruleChip('Charm Lv.${f.requiredCharmLevel}+'),
                    const SizedBox(width: 6),
                    _ruleChip('Wealth Lv.${f.requiredWealthLevel}+'),
                    const SizedBox(width: 6),
                    _ruleChip(
                      '${formatCount(f.monthlyContribution)} contributed',
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: GoldButton(
                        label: joined ? 'Joined' : 'Apply to Join',
                        compact: true,
                        onPressed: joined
                            ? null
                            : () {
                                final err = state.joinFamily(f);
                                showToast(
                                  context,
                                  err ?? 'Welcome to ${f.name}!',
                                );
                              },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: GoldButton(
                        label: 'View Members',
                        compact: true,
                        onPressed: () => _membersSheet(context, f),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      }),
    ];
  }

  Widget _ruleChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.lavender,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          color: AppColors.deepPurple,
        ),
      ),
    );
  }

  void _membersSheet(BuildContext context, Family family) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${family.name} — Members',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 10),
                ...family.members.map(
                  (m) => ListTile(
                    leading: UserAvatar(user: m, size: 40),
                    title: Text(
                      m.name,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      'Lv.${m.level} · ${formatCount(m.points)} points${m.id == family.owner.id ? ' · Owner' : ''}',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// v1.8.0 — Total Families: ALL family names, Top 1 / 2 / 3 on top
  /// (gold / silver / bronze), the rest sequence-wise below.
  List<Widget> _totalFamiliesSection(BuildContext context, AppState state) {
    final fams = _ranked(state);
    final medalColors = [
      AppColors.gold,
      const Color(0xFFBDBDBD),
      const Color(0xFFBCAAA4),
    ];
    return [
      Row(
        children: [
          const Text(
            'Total Families',
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              gradient: AppColors.goldGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${fams.length} families',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: AppColors.goldText,
              ),
            ),
          ),
        ],
      ),
      const SizedBox(height: 4),
      const Text(
        'Top families by monthly contribution — Top 1 / 2 / 3 first, then the rest in order.',
        style: TextStyle(color: AppColors.textMuted, fontSize: 12),
      ),
      const SizedBox(height: 12),
      ...fams.asMap().entries.map((en) {
        final rank = en.key + 1;
        final isTop3 = rank <= 3;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isTop3
                  ? medalColors[rank - 1]
                  : AppColors.purple,
              child: Text(
                isTop3 ? 'Top $rank' : '$rank',
                style: TextStyle(
                  color: isTop3 ? AppColors.goldText : Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: isTop3 ? 10 : 14,
                ),
              ),
            ),
            title: Text(
              en.value.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text(
              'Owner: ${en.value.owner.name} · ${en.value.members.length} members',
            ),
            trailing: Text(
              '${formatCount(en.value.monthlyContribution)} coins',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.goldDark,
              ),
            ),
            onTap: () => _membersSheet(context, en.value),
          ),
        );
      }),
    ];
  }

  /// Top 1/2/3 families table (v1.9.0) — always below the options.
  Widget _topFamiliesTable(BuildContext context, AppState state) {
    final top = _ranked(state);
    final medals = [
      AppColors.gold,
      const Color(0xFFBDBDBD),
      const Color(0xFFBCAAA4),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF6D8), Color(0xFFF6D58A)],
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.goldDark, width: 1.6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              AssetIcon(
                asset: 'assets/generated/icon_family.webp',
                size: 34,
                fallback: Icons.family_restroom,
              ),
              SizedBox(width: 8),
              Text(
                'Top Families',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (top.isEmpty)
            const Text(
              'No families yet.',
              style: TextStyle(color: AppColors.goldText),
            ),
          for (var i = 0; i < top.length; i++)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 5),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor:
                        medals.elementAtOrNull(i) ?? Colors.white70,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.goldText,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  UserAvatar(user: top[i].owner, size: 36, showFrame: i == 0),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Top ${i + 1} · ${top[i].name}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 13.5,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          '${top[i].members.length} members · Owner: ${top[i].owner.name} · ID: ${top[i].owner.id}',
                          style: const TextStyle(
                            color: AppColors.textMuted,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${formatCount(top[i].monthlyContribution)} coins',
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      color: AppColors.goldDark,
                      fontSize: 12.5,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Guardians rank — the top supporters/guardians of hosts.
class GuardiansScreen extends StatelessWidget {
  const GuardiansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final guardians = List<AppUser>.of(state.users)
      ..sort((a, b) => b.points.compareTo(a.points));
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Guardians Rank',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        const SizedBox(height: 4),
        const Text(
          'Top guardians protect and support their hosts with gifts.',
          style: TextStyle(color: AppColors.textMuted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        ...guardians.asMap().entries.map(
          (en) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Stack(
                children: [
                  UserAvatar(user: en.value, size: 44, showFrame: en.key == 0),
                  if (en.key < 3)
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        padding: const EdgeInsets.all(3),
                        decoration: const BoxDecoration(
                          color: AppColors.gold,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${en.key + 1}',
                          style: const TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                            color: AppColors.deepPurple,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              title: Text(
                en.value.name,
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                'Guardian Lv.${en.value.level} · ${formatCount(en.value.points)} points',
              ),
              trailing: const Icon(Icons.shield, color: AppColors.goldDark),
            ),
          ),
        ),
      ],
    );
  }
}
