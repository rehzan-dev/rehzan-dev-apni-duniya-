import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../models/models.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

enum ContributionPeriod { daily, weekly, monthly }

/// Only authenticated, room-scoped settled gift totals can populate this view.
class ContributionEntry {
  final AppUser member;
  final int coins;
  const ContributionEntry(this.member, this.coins);
}

abstract interface class RoomContributionSource {
  Future<List<ContributionEntry>> load(
    String roomId,
    ContributionPeriod period,
  );
}

class RoomContributionScreen extends StatefulWidget {
  final Room room;
  const RoomContributionScreen({super.key, required this.room});
  @override
  State<RoomContributionScreen> createState() => _RoomContributionScreenState();
}

class _RoomContributionScreenState extends State<RoomContributionScreen> {
  ContributionPeriod period = ContributionPeriod.daily;
  Future<List<ContributionEntry>>? _future;
  RoomContributionSource? _source;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final source = context.watch<RoomContributionSource?>();
    if (source != _source) {
      _source = source;
      _load();
    }
  }

  @override
  void didUpdateWidget(covariant RoomContributionScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.room.id != widget.room.id) _load();
  }

  void _load() {
    final source = _source;
    final roomId = widget.room.id;
    final requestedPeriod = period;
    _future = source == null
        ? null
        : Future.sync(() => source.load(roomId, requestedPeriod))
              .timeout(const Duration(seconds: 15))
              .then(_validateAndOrder);
  }

  /// A duplicate identity or malformed row is not a verified ranking.
  /// Preserve service order for tied totals instead of inventing tiebreakers.
  static List<ContributionEntry> _validateAndOrder(
    List<ContributionEntry> rows,
  ) {
    final seen = <String>{};
    for (final row in rows) {
      if (row.member.id.trim().isEmpty ||
          row.member.name.trim().isEmpty ||
          row.coins < 0 ||
          !seen.add(row.member.id)) {
        throw const FormatException('Invalid contribution ranking');
      }
    }
    final indexed = rows.indexed.toList()
      ..sort((a, b) {
        final score = b.$2.coins.compareTo(a.$2.coins);
        return score != 0 ? score : a.$1.compareTo(b.$1);
      });
    return indexed.map((e) => e.$2).toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xfffff8e9),
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.goldBorder,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              Row(
                children: [
                  const SizedBox(width: 44),
                  const Expanded(
                    child: Text(
                      'Contribution',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        color: AppColors.goldDark,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close contribution',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
              Row(
                children: [
                  for (final p in ContributionPeriod.values)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 3),
                        child: ChoiceChip(
                          label: Center(
                            child: Text(
                              p.name[0].toUpperCase() + p.name.substring(1),
                            ),
                          ),
                          selected: p == period,
                          showCheckmark: false,
                          onSelected: (_) => setState(() {
                            period = p;
                            _load();
                          }),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Expanded(
                child: _future == null
                    ? const Center(
                        child: Text(
                          'Contribution service pending. Verified rankings will appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : FutureBuilder<List<ContributionEntry>>(
                        future: _future,
                        builder: (ctx, snapshot) {
                          if (snapshot.connectionState !=
                              ConnectionState.done) {
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          }
                          if (snapshot.hasError) {
                            return Center(
                              child: TextButton(
                                onPressed: () => setState(_load),
                                child: const Text(
                                  'Unable to load rankings. Retry',
                                ),
                              ),
                            );
                          }
                          final rows =
                              snapshot.data ?? const <ContributionEntry>[];
                          if (rows.isEmpty) {
                            return const Center(
                              child: Text(
                                'No verified contributions in this period.',
                              ),
                            );
                          }
                          return ListView(
                            children: [
                              ...rows.indexed.map(
                                (e) => Card(
                                  child: ListTile(
                                    leading: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          '${e.$1 + 1}',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.goldDark,
                                          ),
                                        ),
                                        const SizedBox(width: 9),
                                        UserAvatar(user: e.$2.member, size: 40),
                                      ],
                                    ),
                                    title: Text(e.$2.member.name),
                                    subtitle: Text('ID: ${e.$2.member.id}'),
                                    trailing: Text(
                                      '${e.$2.coins} coins',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
