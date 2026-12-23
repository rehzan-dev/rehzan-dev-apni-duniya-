import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../data/demo_data.dart';
import '../data/event_art.dart';
import '../data/flag_names.dart';
import '../state/app_state.dart';
import '../widgets/regal_motion.dart';
import 'wallet_screen.dart';

/// Inject server-confirmed results above the navigator. A missing feed
/// never implies an empty wallet, a particular rank or an award.
abstract interface class EventResults {
  Stream<Standings> watch(String event, {String? country});
}

class Standing {
  final String name, score;
  final String? id, country, photo, partner, partnerPhoto;
  final int rank;
  const Standing(
    this.rank,
    this.name,
    this.score, {
    this.id,
    this.country,
    this.photo,
    this.partner,
    this.partnerPhoto,
  });
}

class Standings {
  final List<Standing> leaders;
  final Standing? self;
  final String? monthlyRecharge;
  const Standings(this.leaders, {this.self, this.monthlyRecharge});
}

const _labels = TextStyle(
  color: gold,
  fontSize: 13,
  fontWeight: FontWeight.w800,
  letterSpacing: 1.3,
);
const _rules = {
  'pk_battle':
      'Weekly standings are based on PK matches won. Gifts do not count.',
  'game_winner': 'Weekly standings are based on games won. Gifts do not count.',
  'premium_id': 'Reach level 25 to request a four-digit ID. Weekly rankings track level growth.',
  'room_activities': 'Room activity includes participation and gifting. Scoring rules are pending.',
  'weekly_cp': 'Both partners rank together through CP gifts.',
  'global_star':
      'Compare countries worldwide or view the top members in your country.',
  'recharge_activity': 'Only verified monthly recharges count.',
  'customized_gift_battle': 'Rankings track custom gifts sent in rooms.',
  'weekly_star':
      'Only the three gifts marked Star count towards this weekly ranking.',
  'lucky_star':
      'Lucky Star and Golden Microphone gifts count after verification.',
};

class EventDetailScreen extends StatefulWidget {
  final EventDef event;
  const EventDetailScreen({super.key, required this.event});
  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  int tab = 0;
  bool national = false;
  String get id => widget.event.key;
  String get rule =>
      _rules[id] ?? 'Send an event gift in a room to join the ranking.';
  @override
  Widget build(BuildContext context) {
    final e = widget.event;
    final state = context.watch<AppState>();
    final me = state.currentUser;
    final country = national ? me?.countryCode.toLowerCase() : null;
    final global = id == 'global_star';
    return Scaffold(
      backgroundColor: ink,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xff3e173b), Color(0xff170d1c), Color(0xff24141a)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Row(
                  children: [
                    const BackButton(color: gold),
                    Expanded(
                      child: Text(
                        e.title,
                        textAlign: TextAlign.center,
                        style: lead.copyWith(fontSize: 16),
                      ),
                    ),
                    if (me != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * .3,
                        ),
                        child: TextButton(
                          onPressed: () => Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => const WalletScreen(),
                            ),
                          ),
                          child: FittedBox(
                            child: Row(
                              children: [
                                Image.asset(art('icon_coins'), width: 22),
                                const SizedBox(width: 4),
                                Text(
                                  numberText(state.coins),
                                  style: const TextStyle(
                                    color: gold,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 48),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(15, 10, 15, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xff0b070d),
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(
                            color: const Color(0xffdaab5d),
                            width: 1.4,
                          ),
                          boxShadow: const [
                            BoxShadow(color: Color(0x26eb9c4b), blurRadius: 24),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(16, 17, 16, 18),
                        child: Column(
                          children: [
                            Text(
                              e.tag.toUpperCase(),
                              style: _labels,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            SizedBox.square(
                              dimension:
                                  MediaQuery.sizeOf(context).height
                                      .clamp(480, 880) *
                                  .208,
                              child: ArtButton(
                                e.title,
                                eventArt(id),
                                child: RegalMotion(eventArt(id)),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              e.subtitle,
                              style: lead,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 7),
                            Text(
                              rule,
                              textAlign: TextAlign.center,
                              style: soft,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      _switch(
                        e.tabs,
                        tab,
                        (index) => setState(() => tab = index),
                      ),
                      const SizedBox(height: 16),
                      if (tab == 2) ...[
                        for (int i = 1; i <= 3; i++) RewardShelf(id, i),
                        const Text(
                          'Tap an item to preview it. Awards are pending verification.',
                          style: soft,
                          textAlign: TextAlign.center,
                        ),
                      ] else if (tab == 1 && id == 'premium_id')
                        _IdPicker(level: me?.level ?? 0)
                      else if (tab == 1 && !global && id != 'recharge_activity')
                        _tasks()
                      else ...[
                        if (global) ...[
                          _switch(
                            const ['Global Star', 'National Star'],
                            national ? 1 : 0,
                            (i) => setState(() => national = i == 1),
                          ),
                          const SizedBox(height: 14),
                        ],
                        if (global && tab == 1)
                          Text(
                            national
                                ? 'National Star ranks members in your country.'
                                : 'Global Star ranks countries by verified support.',
                            style: soft,
                          ),
                        if (national && country == null)
                          const Text(
                            'Sign in to view your national ranking.',
                            style: soft,
                          )
                        else
                          _Board(
                            key: ValueKey((id, country)),
                            event: id,
                            country: country,
                            monthly: tab == 1 && id == 'recharge_activity',
                            title: global
                                ? (national
                                      ? "This Week’s National Star"
                                      : "This Week’s Global Star")
                                : tab == 1
                                ? 'My monthly recharge'
                                : e.rankingHeading == 'Worldwide Top Ranking' ||
                                      id == 'premium_id'
                                ? '${e.title} • Top 20'
                                : e.rankingHeading,
                          ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _switch(List<String> names, int current, ValueChanged<int> change) =>
      Row(
        children: [
          for (int i = 0; i < names.length; i++)
            Expanded(
              child: Semantics(
                selected: i == current,
                button: true,
                child: InkWell(
                  onTap: () => change(i),
                  borderRadius: BorderRadius.circular(16),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    constraints: const BoxConstraints(minHeight: 48),
                    alignment: Alignment.center,
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 5,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: gold),
                      gradient: current == i ? gilded : null,
                    ),
                    child: Text(
                      names[i],
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: current == i ? ink : pearl,
                        fontSize: 14,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      );
  Widget _tasks() {
    final ids = eventGiftIds[id] ?? [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(ids.isEmpty ? 'How to rank' : 'Event gifts', style: lead),
        const SizedBox(height: 10),
        if (ids.isEmpty)
          Text(rule, style: soft)
        else ...[
          for (final k in ids)
            Builder(
              builder: (context) {
                final g = gallery[k]!;
                return ArtButton(
                  g.name,
                  g.asset,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: panel(),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.asset(
                            g.asset,
                            width: 62,
                            height: 62,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(g.name, style: lead.copyWith(fontSize: 16)),
                              Text(
                                g.price == null
                                    ? 'Price pending'
                                    : '${numberText(g.price!)} coins',
                                style: soft,
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.play_circle_outline, color: gold),
                      ],
                    ),
                  ),
                );
              },
            ),
          const Text(
            'Tap to preview. Gift tracking is pending a connection to the event service.',
            style: soft,
          ),
        ],
      ],
    );
  }
}

class _Board extends StatefulWidget {
  final String event, title;
  final String? country;
  final bool monthly;
  const _Board({
    super.key,
    required this.event,
    required this.country,
    required this.monthly,
    required this.title,
  });
  @override
  State<_Board> createState() => _BoardState();
}

class _BoardState extends State<_Board> {
  Stream<Standings>? stream;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    stream = context.watch<EventResults?>()?.watch(
      widget.event,
      country: widget.country,
    );
  }

  @override
  Widget build(BuildContext context) {
    final monthly = widget.monthly;
    return StreamBuilder<Standings>(
      stream: stream,
      builder: (_, snap) {
        final data = snap.hasError ? null : snap.data;
        final rows =
            data?.leaders.where((e) => e.rank >= 1 && e.rank <= 20).toList() ??
            [];
        rows.sort((a, b) => a.rank.compareTo(b.rank));
        return Container(
          decoration: panel(),
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              Text(widget.title, style: lead, textAlign: TextAlign.center),
              const SizedBox(height: 10),
              if (monthly)
                Text(
                  data?.monthlyRecharge ?? 'Total pending verification',
                  style: _labels,
                ),
              if (data == null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.asset(
                    art(monthly ? 'regal_04' : 'fest_14'),
                    height: 76,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  stream == null
                      ? 'Live results are unavailable.'
                      : snap.hasError
                      ? 'Results could not be loaded.'
                      : 'Loading results…',
                  style: soft,
                  textAlign: TextAlign.center,
                ),
                if (stream == null)
                  Text(
                    monthly
                        ? 'No recharge has been verified.'
                        : 'Only verified results appear here.',
                    style: soft,
                    textAlign: TextAlign.center,
                  ),
              ] else if (rows.isEmpty)
                const Text('No verified results yet.', style: soft)
              else ...[
                for (final r in rows.where((x) => x.rank == 1)) _podium(r),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (final r in rows.where(
                      (x) => x.rank == 2 || x.rank == 3,
                    ))
                      Expanded(child: _podium(r)),
                  ],
                ),
                if (!monthly)
                  for (final r in rows.where((x) => x.rank >= 4)) _line(r),
              ],
              if (data?.self case final r?) ...[
                const Divider(color: gold),
                const Text('My position', style: _labels),
                _line(r),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _avatar(Standing r, {bool partner = false}) {
    final url = partner ? r.partnerPhoto : r.photo;
    final code = r.country?.toLowerCase();
    return CircleAvatar(
      backgroundColor: ink,
      child: ClipOval(
        child:
            code != null &&
                flagNames.containsKey(code) &&
                widget.event == 'global_star' &&
                widget.country == null
            ? Image.asset(flag(code), fit: BoxFit.cover, width: 40, height: 40)
            : url != null && url.startsWith('https://')
            ? Image.network(
                url,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) =>
                    const Icon(Icons.person, color: gold),
              )
            : const Icon(Icons.person, color: gold),
      ),
    );
  }

  Widget _people(Standing r) => Wrap(
    alignment: WrapAlignment.center,
    children: [_avatar(r), if (r.partner != null) _avatar(r, partner: true)],
  );
  Widget _name(Standing r) => Column(
    children: [
      Text(
        [r.name, ?r.partner].join(' & '),
        style: soft,
        textAlign: TextAlign.center,
      ),
      if (r.id != null) Text('ID ${r.id}', style: soft),
    ],
  );
  Widget _podium(Standing r) => Container(
    margin: const EdgeInsets.all(3),
    padding: const EdgeInsets.symmetric(vertical: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          ink,
          [
            ink,
            const Color(0xff805022),
            const Color(0xff5c3485),
            const Color(0xff17665a),
          ][r.rank],
        ],
      ),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(art('frame_wings'), height: r.rank == 1 ? 108 : 80),
            _people(r),
          ],
        ),
        Text('TOP ${r.rank}', style: _labels),
        _name(r),
        Text(r.score, style: lead),
      ],
    ),
  );
  Widget _line(Standing r) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Text('#${r.rank}  ', style: _labels),
        _people(r),
        Expanded(child: _name(r)),
        Flexible(child: Text(r.score, style: _labels)),
      ],
    ),
  );
}

class _IdPicker extends StatefulWidget {
  final int level;
  const _IdPicker({required this.level});
  @override
  State<_IdPicker> createState() => _IdPickerState();
}

class _IdPickerState extends State<_IdPicker> {
  String digits = '';
  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(12),
    decoration: panel(),
    child: Column(
      children: [
        const Text('Choose four digits', style: lead),
        Text(
          digits.padRight(4, '–'),
          style: const TextStyle(color: gold, fontSize: 32, letterSpacing: 8),
        ),
        for (final row in ['123', '456', '789', 'C0<'])
          Row(
            children: [
              for (final k in row.split(''))
                Expanded(
                  child: TextButton(
                    onPressed: () => setState(() {
                      if (k == 'C') {
                        digits = '';
                      } else if (k == '<') {
                        if (digits.isNotEmpty) {
                          digits = digits.substring(0, digits.length - 1);
                        }
                      } else if (digits.length < 4) {
                        digits += k;
                      }
                    }),
                    child: k == '<'
                        ? const Icon(Icons.backspace_outlined, color: gold)
                        : Text(k, style: lead),
                  ),
                ),
            ],
          ),
        Text(
          widget.level < 25
              ? 'Requests unlock at level 25. No ID has been reserved.'
              : 'Availability check pending. No ID has been reserved.',
          textAlign: TextAlign.center,
          style: soft,
        ),
      ],
    ),
  );
}

class EventCollection extends StatelessWidget {
  const EventCollection({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: ink,
    appBar: AppBar(title: const Text('Event rewards')),
    body: ListView.builder(
      itemCount: eventCatalog.length,
      itemBuilder: (_, i) {
        final e = eventCatalog[i];
        return ExpansionTile(
          iconColor: gold,
          collapsedIconColor: gold,
          title: Text(e.title, style: lead),
          leading: Image.asset(eventArt(e.key), width: 42),
          childrenPadding: const EdgeInsets.symmetric(horizontal: 12),
          children: [for (int r = 1; r <= 3; r++) RewardShelf(e.key, r)],
        );
      },
    ),
  );
}
