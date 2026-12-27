import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// An absolute, settled weekly total. A local wallet, a pending purchase or
/// the online headcount must never contribute to this leaderboard.
class RoomScore {
  final String id, name;
  final int coins;
  final String? photo;
  const RoomScore(this.id, this.name, this.coins, {this.photo});
}

class RoomWeek {
  final DateTime from, until;
  final List<RoomScore> leaders;
  const RoomWeek(this.from, this.until, this.leaders);
  bool active(DateTime now) => !now.isBefore(from) && now.isBefore(until);
  factory RoomWeek.decode(String body, DateTime now) {
    final json = jsonDecode(body) as Map<String, dynamic>;
    final start = DateTime.parse(json['weekStart'] as String);
    final end = DateTime.parse(json['weekEnd'] as String);
    if (!start.isUtc ||
        !end.isUtc ||
        now.isBefore(start) ||
        !now.isBefore(end) ||
        end.difference(start).inHours < 167 ||
        end.difference(start).inHours > 169) {
      throw const FormatException('Inactive weekly period');
    }
    final seen = <String>{};
    final scores = <RoomScore>[];
    for (final entry in json['rooms'] as List) {
      final id = (entry['roomId'] as String).trim();
      final name = (entry['name'] as String).trim();
      final amount = entry['sendingCoins'] as int;
      final photo = entry['dp'] as String?;
      if (id.isEmpty || name.isEmpty || !seen.add(id) || amount < 0) {
        throw const FormatException('Invalid room');
      }
      if (amount == 0) continue;
      final uri = photo == null ? null : Uri.tryParse(photo);
      scores.add(
        RoomScore(
          id,
          name,
          amount,
          photo: uri != null && uri.scheme == 'https' && uri.host.isNotEmpty
              ? photo
              : null,
        ),
      );
    }
    // The service supplies tie order. Preserve it for equal totals.
    final ranked = scores.indexed.toList()
      ..sort((a, b) {
        final byTotal = b.$2.coins.compareTo(a.$2.coins);
        return byTotal == 0 ? a.$1.compareTo(b.$1) : byTotal;
      });
    return RoomWeek(
      start,
      end,
      ranked.take(3).map((v) => v.$2).toList(growable: false),
    );
  }
}

abstract interface class WeeklyRoomSource {
  Future<RoomWeek> fetch();
}

class WeeklyRoomApi implements WeeklyRoomSource {
  final Uri url;
  final http.Client client;
  WeeklyRoomApi(this.url, this.client);
  @override
  Future<RoomWeek> fetch() async {
    if (url.scheme != 'https' || url.host.isEmpty) {
      throw const FormatException('HTTPS required');
    }
    final response = await client
        .get(
          url,
          headers: const {
            'Accept': 'application/json',
            'Cache-Control': 'no-cache',
          },
        )
        .timeout(const Duration(seconds: 6));
    if (response.statusCode != 200) {
      throw StateError('Weekly rankings unavailable');
    }
    return RoomWeek.decode(
      utf8.decode(response.bodyBytes),
      DateTime.now().toUtc(),
    );
  }
}

class WeeklyRooms extends StatefulWidget {
  const WeeklyRooms({super.key});
  @override
  State<WeeklyRooms> createState() => _WeeklyRoomsState();
}

class _WeeklyRoomsState extends State<WeeklyRooms> with WidgetsBindingObserver {
  static const endpoint = String.fromEnvironment('WEEKLY_ROOMS_URL');
  WeeklyRoomSource? source;
  http.Client? client;
  Timer? timer, expiry;
  RoomWeek? week;
  bool visible = false, foreground = true;
  int generation = 0;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    source = context.read<WeeklyRoomSource?>();
    if (source == null && endpoint.isNotEmpty) {
      final url = Uri.tryParse(endpoint);
      if (url != null && url.scheme == 'https' && url.host.isNotEmpty) {
        client = http.Client();
        source = WeeklyRoomApi(url, client!);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final active =
        TickerMode.valuesOf(context).enabled &&
        ModalRoute.of(context)?.isCurrent != false;
    if (visible != active) {
      visible = active;
      _sync();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    foreground = state == AppLifecycleState.resumed;
    _sync();
  }

  void _sync() {
    generation++;
    timer?.cancel();
    if (source != null && foreground && visible) _refresh(generation);
  }

  Future<void> _refresh(int request) async {
    RoomWeek? fresh;
    try {
      fresh = await source!.fetch();
    } catch (_) {
      // Unavailable data must not be presented as a live standing.
    }
    if (!mounted || request != generation) return;
    expiry?.cancel();
    final now = DateTime.now().toUtc();
    if (fresh != null && !fresh.active(now)) fresh = null;
    setState(() => week = fresh);
    if (fresh != null) {
      expiry = Timer(fresh.until.difference(now), () {
        if (mounted) {
          setState(() => week = null);
          _sync();
        }
      });
    }
    timer = Timer(
      Duration(seconds: fresh == null ? 6 : 2),
      () => _refresh(request),
    );
  }

  @override
  void dispose() {
    generation++;
    WidgetsBinding.instance.removeObserver(this);
    timer?.cancel();
    expiry?.cancel();
    client?.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ranks = week?.leaders;
    return FittedBox(
      fit: BoxFit.contain,
      child: SizedBox(
        width: 1600,
        height: 951,
        child: Stack(
          children: [
            const Positioned.fill(
              child: Image(
                image: AssetImage('assets/generated/weekly_rooms.webp'),
                fit: BoxFit.contain,
                excludeFromSemantics: true,
              ),
            ),
            for (int i = 0; i < 3; i++)
              _slot(
                i,
                ranks != null && ranks.length > i ? ranks[i] : null,
                ranks == null,
              ),
          ],
        ),
      ),
    );
  }

  Widget _slot(int rank, RoomScore? row, bool pending) {
    final x = [800.0, 296.0, 1311.0][rank];
    final y = [264.0, 317.0, 326.0][rank];
    final d = [240.0, 213.0, 212.0][rank];
    final nameY = [432.0, 462.0, 473.0][rank];
    final valueY = [526.0, 546.0, 556.0][rank];
    final dark = [0xff56000a, 0xff081054, 0xff052e0e][rank];
    final bright = [0xffab000b, 0xff0748a2, 0xff107425][rank];
    final name = row?.name ?? (pending ? 'Pending' : 'Unranked');
    final initials = row?.name.characters.first.toUpperCase();
    final fallback = Center(
      child: row == null
          ? const Icon(Icons.mic_rounded, color: Color(0xffffeac2), size: 114)
          : Text(
              initials!,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 112,
                fontWeight: FontWeight.bold,
              ),
            ),
    );
    // Mask only the variable content of the supplied template. Keep all
    // crowns, gems, rank numbers, frames, coins and the caption intact.
    Widget plate(
      double left,
      double top,
      double width,
      double height,
      String text,
      double size,
    ) {
      return Positioned(
        left: left,
        top: top,
        width: width,
        height: height,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(25),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(bright), Color(dark), Color(dark), Color(bright)],
            ),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5),
              child: Text(
                text,
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w900,
                  fontSize: size,
                  height: 1.02,
                  decoration: TextDecoration.none,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
              ),
            ),
          ),
        ),
      );
    }

    final value = row == null ? '—' : _compact(row.coins);
    final width = rank == 0 ? 286.0 : 248.0;
    final h = rank == 0 ? 72.0 : 62.0;
    return Positioned.fill(
      child: Semantics(
        label:
            'This Week Top Rooms. Rank ${rank + 1}. $name. ${row == null ? "" : "${row.coins} coins"}',
        excludeSemantics: true,
        child: Stack(
          children: [
            Positioned(
              left: x - d / 2,
              top: y - d / 2,
              width: d,
              height: d,
              child: ClipOval(
                child: ColoredBox(
                  color: Color(dark),
                  child: row?.photo == null
                      ? fallback
                      : Image.network(
                          row!.photo!,
                          fit: BoxFit.cover,
                          cacheWidth: 256,
                          errorBuilder: (_, __, ___) => fallback,
                          frameBuilder: (_, child, frame, __) =>
                              frame == null ? fallback : child,
                        ),
                ),
              ),
            ),
            plate(
              x - width / 2,
              nameY - h / 2,
              width,
              h,
              name,
              rank == 0 ? 54 : 48,
            ),
            plate(
              [744.0, 241.0, 1274.0][rank],
              valueY - h / 2,
              [212.0, 188.0, 163.0][rank],
              h,
              value,
              (rank == 0 ? 61.0 : 54.0) * (value.length > 5 ? 0.73 : 1),
            ),
          ],
        ),
      ),
    );
  }

  String _compact(int value) {
    for (final entry in const {
      1000000000000: 'T',
      1000000000: 'B',
      1000000: 'M',
      1000: 'K',
    }.entries) {
      if (value >= entry.key) {
        final tenth = value * 10 ~/ entry.key;
        return '${tenth ~/ 10}${tenth % 10 == 0 ? "" : ".${tenth % 10}"}${entry.value}';
      }
    }
    return '$value';
  }
}
