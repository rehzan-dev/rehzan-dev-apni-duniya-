import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../models/models.dart';
import '../data/animation_catalog.dart';
import '../widgets/common.dart';
import '../widgets/anim_widgets.dart';

/// Family (guild) system (Hoby-style, v1.6.0) — join rules by charm and
/// wealth level, monthly contribution, Global / Honor / Star ranks,
/// family chat entry and Guardians rank. All values are demo data.
class FamilyScreen extends StatefulWidget {
  final int initialTab;
  const FamilyScreen({super.key, this.initialTab = 0});
  @override
  State<FamilyScreen> createState() => _FamilyScreenState();
}

class _FamilyScreenState extends State<FamilyScreen> {
  late int _tab; // 0 Families, 1 My Family, 2 Ranks, 3 Guardians

  @override
  void initState() {
    super.initState();
    _tab = widget.initialTab;
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    return GradientScaffold(
      title: 'Family',
      // Family background effect (Hoby familyBg SVGA, staged).
      body: Stack(children: [
        const Positioned.fill(child: SvgaAnim(asset: AnimCatalog.svgaFamilyBg, size: 200, fallbackIcon: null)),
        Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              _tabChip(0, 'Families'),
              _tabChip(1, 'My Family'),
              _tabChip(2, 'Ranks'),
              _tabChip(3, 'Guardians'),
            ]),
          ),
          Expanded(child: [
            _familiesTab(context, state),
            _myFamilyTab(context, state),
            _ranksTab(context, state),
            const GuardiansScreen(),
          ][_tab]),
        ]),
      ]),
    );
  }

  Widget _tabChip(int index, String label) {
    final selected = _tab == index;
    return InkWell(
      onTap: () => setState(() => _tab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected ? AppColors.pinkGradient : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? Colors.transparent : AppColors.gold.withValues(alpha: 0.6)),
        ),
        child: Text(label, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: selected ? Colors.white : AppColors.textDark)),
      ),
    );
  }

  Widget _familiesTab(BuildContext context, AppState state) {
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Join a Family', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 4),
      const Text('Families need a minimum Charm and Wealth level to join — tap a family to see its rules.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      ...state.demoFamilies.map((f) {
        final joined = state.myFamily?.id == f.id;
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                UserAvatar(user: f.owner, size: 46, showFrame: true),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(f.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  Text('Owner: ${f.owner.name} · ${f.members.length} members', style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
                ])),
                if (joined)
                  Container(padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3), decoration: BoxDecoration(color: AppColors.success, borderRadius: BorderRadius.circular(9)),
                      child: const Text('JOINED', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800))),
              ]),
              const SizedBox(height: 8),
              Row(children: [
                _ruleChip('Charm Lv.${f.requiredCharmLevel}+'),
                const SizedBox(width: 6),
                _ruleChip('Wealth Lv.${f.requiredWealthLevel}+'),
                const SizedBox(width: 6),
                _ruleChip('${formatCount(f.monthlyContribution)} contributed'),
              ]),
              const SizedBox(height: 10),
              Row(children: [
                Expanded(child: GoldButton(label: joined ? 'Joined' : 'Apply to Join', compact: true, onPressed: joined ? null : () {
                  final err = state.joinFamily(f);
                  showToast(context, err ?? 'Welcome to ${f.name}!');
                })),
                const SizedBox(width: 10),
                Expanded(child: GoldButton(label: 'View Members', compact: true, onPressed: () => _membersSheet(context, f))),
              ]),
            ]),
          ),
        );
      }),
    ]);
  }

  Widget _ruleChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(color: AppColors.lavender, borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: AppColors.deepPurple)),
    );
  }

  void _membersSheet(BuildContext context, Family family) {
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('${family.name} — Members', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        ...family.members.map((m) => ListTile(
              leading: UserAvatar(user: m, size: 40),
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Lv.${m.level} · ${formatCount(m.points)} points${m.id == family.owner.id ? ' · Owner' : ''}'),
            )),
      ]),
    )));
  }

  Widget _myFamilyTab(BuildContext context, AppState state) {
    final fam = state.myFamily;
    if (fam == null) {
      return ListView(padding: const EdgeInsets.all(16), children: const [
        Card(child: Padding(padding: EdgeInsets.all(22), child: Center(child: Text('You have not joined a family yet.\nPick one from the Families tab.', textAlign: TextAlign.center, style: TextStyle(color: AppColors.textMuted))))),
      ]);
    }
    final ctrl = TextEditingController();
    return ListView(padding: const EdgeInsets.all(16), children: [
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(18), border: Border.all(color: AppColors.gold.withValues(alpha: 0.7))),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(fam.name, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
          Text('Owner: ${fam.owner.name} · ${fam.members.length} members', style: const TextStyle(color: AppColors.textMuted, fontSize: 12.5)),
          const SizedBox(height: 6),
          Text('Monthly contribution: ${formatCount(fam.monthlyContribution)} coins', style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.goldDark)),
        ]),
      ),
      const SizedBox(height: 14),
      const Text('Contribute', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      Row(children: [
        Expanded(child: TextField(controller: ctrl, keyboardType: TextInputType.number, decoration: const InputDecoration(hintText: 'Coins amount'))),
        const SizedBox(width: 10),
        GoldButton(label: 'Contribute', compact: true, onPressed: () {
          final amount = int.tryParse(ctrl.text) ?? 0;
          final err = state.contributeToFamily(amount);
          showToast(context, err ?? 'Thank you for contributing $amount coins!');
        }),
      ]),
      const SizedBox(height: 14),
      const Text('Members', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
      const SizedBox(height: 8),
      ...fam.members.map((m) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: UserAvatar(user: m, size: 42),
              title: Text(m.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Lv.${m.level} · ${formatCount(m.points)} points${m.id == fam.owner.id ? ' · Owner' : ''}'),
            ),
          )),
      const SizedBox(height: 10),
      Row(children: [
        Expanded(child: GoldButton(label: 'Family Chat', compact: true, onPressed: () => showToast(context, 'Family chat opens in the Message tab'))),
        const SizedBox(width: 10),
        Expanded(child: GoldButton(label: 'Leave Family', compact: true, onPressed: () {
          state.leaveFamily();
          showToast(context, 'You left the family');
        })),
      ]),
    ]);
  }

  Widget _ranksTab(BuildContext context, AppState state) {
    final fams = List<Family>.of(state.demoFamilies)..sort((a, b) => b.monthlyContribution.compareTo(a.monthlyContribution));
    Widget rankList(String title, String subtitle) {
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
        Text(subtitle, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)),
        const SizedBox(height: 8),
        ...fams.asMap().entries.map((en) => Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: CircleAvatar(backgroundColor: en.key == 0 ? AppColors.gold : AppColors.purple, child: Text('${en.key + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800))),
                title: Text(en.value.name, style: const TextStyle(fontWeight: FontWeight.w700)),
                trailing: Text('${formatCount(en.value.monthlyContribution)} coins', style: const TextStyle(fontWeight: FontWeight.w800, color: AppColors.goldDark)),
              ),
            )),
        const SizedBox(height: 14),
      ]);
    }

    return ListView(padding: const EdgeInsets.all(16), children: [
      rankList('Global Rank', 'Top families by monthly contribution'),
      rankList('Honor Rank', 'Most honorable families of the month'),
      rankList('Star Rank', 'Rising star families this week'),
    ]);
  }
}

/// Guardians rank — the top supporters/guardians of hosts.
class GuardiansScreen extends StatelessWidget {
  const GuardiansScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final guardians = List<AppUser>.of(state.users)..sort((a, b) => b.points.compareTo(a.points));
    return ListView(padding: const EdgeInsets.all(16), children: [
      const Text('Guardians Rank', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
      const SizedBox(height: 4),
      const Text('Top guardians protect and support their hosts with gifts.', style: TextStyle(color: AppColors.textMuted, fontSize: 12)),
      const SizedBox(height: 12),
      ...guardians.asMap().entries.map((en) => Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: Stack(children: [
                UserAvatar(user: en.value, size: 44, showFrame: en.key == 0),
                if (en.key < 3)
                  Positioned(right: 0, bottom: 0, child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(color: AppColors.gold, shape: BoxShape.circle),
                    child: Text('${en.key + 1}', style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: AppColors.deepPurple)),
                  )),
              ]),
              title: Text(en.value.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('Guardian Lv.${en.value.level} · ${formatCount(en.value.points)} points'),
              trailing: const Icon(Icons.shield, color: AppColors.goldDark),
            ),
          )),
    ]);
  }
}
