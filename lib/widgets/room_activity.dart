import 'dart:async';
import 'dart:collection';

import 'package:material_ui/material_ui.dart';

import '../models/models.dart';
import '../data/event_art.dart';
import 'common.dart';

/// Supply only authenticated, settled records from the room service.
/// Never infer a purchase or win from a button press or a chat string.
abstract interface class RoomAnnouncements {
  Stream<RoomNotice> watch(String roomId);
}

/// Implementations submit the intent to the authenticated service. The
/// app never settles a gift locally. Settlement arrives via RoomAnnouncements.
abstract interface class RoomGiftRequests {
  Future<void> request({
    required String roomId,
    required String giftId,
    required int quantity,
    required String target,
  });
}

enum NoticeKind { gift, win, box, entry, exit }

class RoomNotice {
  final NoticeKind kind;
  final bool global;
  final AppUser? recipient;
  final String id, roomId, giftId;
  final AppUser sender;
  final int count;
  final int? multiplier;
  const RoomNotice({
    required this.id,
    required this.roomId,
    this.giftId = '',
    this.kind = NoticeKind.gift,
    this.global = false,
    this.recipient,
    required this.sender,
    this.count = 1,
    this.multiplier,
  });
}

class RoomRibbon extends StatefulWidget {
  final ValueChanged<RoomNotice>? onRecord;
  final RoomAnnouncements feed;
  final String roomId;
  final bool gifts, lucky;
  final VoidCallback? onPause;
  const RoomRibbon({
    this.onPause,
    super.key,
    required this.feed,
    this.onRecord,
    required this.roomId,
    required this.gifts,
    required this.lucky,
  });
  @override
  State<RoomRibbon> createState() => _RoomRibbonState();
}

class _RoomRibbonState extends State<RoomRibbon>
    with SingleTickerProviderStateMixin {
  late final _motion =
      AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 3600),
        animationBehavior: AnimationBehavior.preserve,
      )..addStatusListener((s) {
        if (s == AnimationStatus.completed) {
          _next();
        }
      });
  StreamSubscription<RoomNotice>? _sub;
  final _seen = <String>{};
  final _waiting = Queue<RoomNotice>();
  RoomNotice? _current;
  bool _enabled(RoomNotice n) =>
      n.kind == NoticeKind.box ||
          n.kind == NoticeKind.win ||
          n.multiplier != null
      ? widget.lucky
      : widget.gifts;
  @override
  void initState() {
    super.initState();
    _listen();
  }

  @override
  void didUpdateWidget(RoomRibbon old) {
    super.didUpdateWidget(old);
    if (old.roomId != widget.roomId || old.feed != widget.feed) {
      _sub?.cancel();
      _waiting.clear();
      _seen.clear();
      _motion.stop();
      _current = null;
      _listen();
    } else if (_current != null && !_enabled(_current!)) {
      _next();
    }
  }

  void _listen() {
    _sub = widget.feed
        .watch(widget.roomId)
        .listen(
          (event) {
            if (!mounted ||
                event.roomId.isEmpty ||
                (event.roomId != widget.roomId &&
                    (!event.global ||
                        event.kind == NoticeKind.entry ||
                        event.kind == NoticeKind.exit)) ||
                event.id.isEmpty ||
                event.count < 1 ||
                (event.multiplier ?? 1) < 1 ||
                (event.kind == NoticeKind.gift &&
                    !gallery.containsKey(event.giftId)) ||
                !_seen.add('${event.roomId}:${event.id}')) {
              return;
            }
            if (_seen.length > 256) {
              _seen.remove(_seen.first);
            }
            widget.onRecord?.call(event);
            if (event.kind == NoticeKind.entry ||
                event.kind == NoticeKind.exit ||
                !_enabled(event)) {
              return;
            }
            if (_waiting.length == 5) {
              _waiting.removeFirst();
            }
            _waiting.add(event);
            if (_current == null) {
              _next();
            }
          },
          onError: (Object error) {
            _waiting.clear();
          },
        );
  }

  void _next() {
    _waiting.removeWhere((n) => !_enabled(n));
    setState(() => _current = _waiting.isEmpty ? null : _waiting.removeFirst());
    if (_current != null) {
      _motion.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _sub?.cancel();
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final n = _current;
    if (n == null) {
      return const SizedBox.shrink();
    }
    final gift = gallery[n.giftId];
    final box = n.kind == NoticeKind.box;
    final game = n.kind == NoticeKind.win;
    final win = n.multiplier != null || game;
    final still = MediaQuery.disableAnimationsOf(context);
    return Row(
      children: [
        Expanded(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _motion,
              builder: (context, child) {
                final t = _motion.value;
                final x = still
                    ? 0.0
                    : t < .14
                    ? 1 - Curves.easeOut.transform(t / .14)
                    : t > .89
                    ? -Curves.easeIn.transform(
                        ((t - .89) / .11).clamp(0.0, 1.0),
                      )
                    : 0.0;
                return FractionalTranslation(
                  translation: Offset(x, 0),
                  child: child,
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: const Color(0xffffda72),
                    width: 1.6,
                  ),
                  gradient: LinearGradient(
                    colors: win
                        ? const [
                            Color(0xff794000),
                            Color(0xffad5f07),
                            Color(0xff6a2602),
                          ]
                        : const [
                            Color(0xff065546),
                            Color(0xff067b76),
                            Color(0xff093143),
                          ],
                  ),
                ),
                child: Row(
                  children: [
                    UserAvatar(user: n.sender, size: 34),
                    const SizedBox(width: 7),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            n.sender.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Color(0xffffe08a),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          Text(
                            box
                                ? 'Box opening · Room ${n.roomId}'
                                : game
                                ? 'Game win'
                                : win
                                ? 'Lucky bonus · ${gift?.name}'
                                : 'Sent ${gift?.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: Image.asset(
                        box
                            ? art("chest_art")
                            : game
                            ? art("icon_coins")
                            : gift!.asset,
                        width: 33,
                        height: 33,
                      ),
                    ),
                    const SizedBox(width: 7),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 74),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          box
                              ? 'OPEN'
                              : game
                              ? 'WON ${n.count}'
                              : win
                              ? '${n.multiplier}×'
                              : '×${n.count}',
                          style: const TextStyle(
                            color: Color(0xffffe590),
                            fontSize: 19,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (widget.onPause != null)
          IconButton(
            onPressed: widget.onPause,
            tooltip: 'Pause announcements',
            icon: const Icon(Icons.close, color: Colors.white),
            style: IconButton.styleFrom(backgroundColor: Colors.black54),
          ),
      ],
    );
  }
}

/// Clip the under-seat white mat while preserving the supplied chair pixels.
class ThroneClip extends CustomClipper<Path> {
  const ThroneClip();
  @override
  Path getClip(Size size) {
    final path = Path()
      ..moveTo(172, 6)
      ..lineTo(231, 55)
      ..lineTo(271, 55)
      ..quadraticBezierTo(315, 69, 288, 128)
      ..lineTo(278, 172)
      ..quadraticBezierTo(331, 171, 338, 217)
      ..quadraticBezierTo(340, 239, 308, 242)
      ..lineTo(313, 287)
      ..lineTo(304, 327)
      ..lineTo(310, 365)
      ..lineTo(299, 382)
      ..lineTo(281, 381)
      ..lineTo(269, 345)
      ..lineTo(250, 345)
      ..lineTo(238, 332)
      ..lineTo(170, 340)
      ..lineTo(99, 332)
      ..lineTo(93, 347)
      ..lineTo(75, 347)
      ..lineTo(66, 382)
      ..lineTo(40, 381)
      ..lineTo(46, 327)
      ..lineTo(33, 290)
      ..lineTo(38, 244)
      ..quadraticBezierTo(5, 238, 10, 211)
      ..quadraticBezierTo(17, 168, 71, 174)
      ..lineTo(59, 123)
      ..quadraticBezierTo(30, 52, 80, 56)
      ..lineTo(117, 57)
      ..close();
    return path.transform(
      Matrix4.diagonal3Values(size.width / 353, size.height / 384, 1).storage,
    );
  }

  @override
  bool shouldReclip(ThroneClip old) => false;
}
