import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../domain/downtime.dart';
import '../domain/ladder.dart';
import '../domain/simulator.dart';

enum Phase { running, halted, ladder, auction, tracking, handover, delivered }

/// Demo clock: one real second is one simulated minute.
const simMinutesPerSecond = 1.0;

class Incident {
  final String line, part, dealer;
  final Duration downtime;
  final double saved, cost;
  const Incident(this.line, this.part, this.dealer, this.downtime, this.saved, this.cost);
}

class RescueState {
  final Phase phase;
  final ProductionLine line;
  final Part? part;
  final Duration downtime; // simulated
  final LadderResult? ladder;
  final int ladderStep; // rungs revealed so far
  final List<Offer> offers;
  final int offersShown;
  final Offer? winner;
  final double progress; // 0..1 along route
  final List<Incident> history;
  final String caption; // autopilot subtitle
  final bool autopilot;
  final String otp;
  final DateTime? restartedAt;
  const RescueState({
    this.phase = Phase.running,
    this.line = const ProductionLine('line-2', 'Packing conveyor C2', 8200),
    this.part,
    this.downtime = Duration.zero,
    this.ladder,
    this.ladderStep = 0,
    this.offers = const [],
    this.offersShown = 0,
    this.winner,
    this.progress = 0,
    this.history = const [],
    this.caption = '',
    this.autopilot = false,
    this.otp = '4827',
    this.restartedAt,
  });

  RescueState copy({
    Phase? phase, ProductionLine? line, Part? part, Duration? downtime,
    LadderResult? ladder, int? ladderStep, List<Offer>? offers, int? offersShown,
    Offer? winner, double? progress, List<Incident>? history, bool clearPart = false,
    String? caption, bool? autopilot, DateTime? restartedAt, bool clearRestart = false,
  }) =>
      RescueState(
        phase: phase ?? this.phase,
        line: line ?? this.line,
        part: clearPart ? null : (part ?? this.part),
        downtime: downtime ?? this.downtime,
        ladder: ladder ?? this.ladder,
        ladderStep: ladderStep ?? this.ladderStep,
        offers: offers ?? this.offers,
        offersShown: offersShown ?? this.offersShown,
        winner: winner ?? this.winner,
        progress: progress ?? this.progress,
        history: history ?? this.history,
        caption: caption ?? this.caption,
        autopilot: autopilot ?? this.autopilot,
        otp: otp,
        restartedAt: clearRestart ? null : (restartedAt ?? this.restartedAt),
      );

  double get cost => downtimeCost(downtime, line.costPerHour);
  bool get halted => phase != Phase.running && phase != Phase.delivered;
  bool get breaking => halted;
}

class RescueController extends Notifier<RescueState> {
  Timer? _clock;
  Timer? _step;
  Timer? _autoReset;
  int _run = 0; // cancels an autopilot run
  String? _claimed;
  double _speed = 1; // test hook

  @override
  RescueState build() {
    ref.onDispose(() {
      _clock?.cancel();
      _step?.cancel();
      _autoReset?.cancel();
      _run++;
    });
    // Three earlier rescues so the control room is not empty (labelled demo data).
    Incident seed(String part, String dealer, int mins) {
      final d = Duration(minutes: mins);
      return Incident('Packing conveyor C2', part, dealer, d, rupeesSaved(d, 8200), downtimeCost(d, 8200));
    }
    return RescueState(history: [
      seed('V-belt B-68', 'Vidarbha Belt Centre', 41),
      seed('Gearbox oil seal', 'Own shelf', 9),
      seed('Jaw coupling spider', 'Shree Agro Foods', 33),
    ]);
  }

  void setSpeed(double s) => _speed = s;

  void haltLine() {
    if (state.phase != Phase.running && state.phase != Phase.delivered) return;
    _clock?.cancel();
    _autoReset?.cancel();
    _claimed = null;
    state = state.copy(
        phase: Phase.halted, downtime: Duration.zero, clearPart: true,
        offers: [], offersShown: 0, progress: 0, ladderStep: 0, clearRestart: true);
    _clock = Timer.periodic(const Duration(milliseconds: 100), (_) {
      if (!state.halted) return;
      state = state.copy(
          downtime: state.downtime +
              Duration(milliseconds: (100 * 60 * simMinutesPerSecond * _speed).round()));
    });
  }

  void pickPart(Part p) {
    if (state.phase != Phase.halted) return;
    final plan = planRescue(
      partId: p.id, shelf: shelf, neighbours: neighbours,
      dealers: dealers, plant: plantPos,
    );
    state = state.copy(phase: Phase.ladder, part: p, ladder: plan, ladderStep: 0);
    _revealLadder(plan);
  }

  void _revealLadder(LadderResult plan) {
    _step?.cancel();
    final last = switch (plan.rung) {
      Rung.shelf => 1,
      Rung.neighbour => 2,
      _ => 3,
    };
    _step = Timer.periodic(Duration(milliseconds: (700 / _speed).round()), (t) {
      final n = state.ladderStep + 1;
      state = state.copy(ladderStep: n);
      if (n >= last) {
        t.cancel();
        if (plan.rung == Rung.dealer) {
          Timer(Duration(milliseconds: (500 / _speed).round()), startAuction);
        }
      }
    });
  }

  /// Shelf or neighbour solves it: line restarts after a short walk.
  void resolveLocally() {
    final plan = state.ladder;
    if (plan == null) return;
    final mins = plan.rung == Rung.shelf ? 6.0 : 25.0;
    _finish(plan.rung == Rung.shelf ? 'Own shelf' : plan.neighbour!.name,
        extra: Duration(minutes: mins.round()));
  }

  /// A real person on the Dealer phone claims the order.
  void dealerClaim(String dealerId) {
    if (state.phase != Phase.auction) return;
    _claimed = dealerId;
    final next = [
      for (final o in state.offers)
        o.ranked.dealer.id == dealerId ? Offer(o.ranked, true, 3) : o
    ];
    state = state.copy(offers: next);
  }

  void startAuction() {
    final plan = state.ladder;
    if (plan == null || plan.dealers.isEmpty) return;
    final offers = simulateAuction(plan.dealers);
    state = state.copy(phase: Phase.auction, offers: offers, offersShown: 0);
    _step?.cancel();
    var shown = 0;
    _step = Timer.periodic(Duration(milliseconds: (900 / _speed).round()), (t) {
      shown++;
      state = state.copy(offersShown: shown);
      if (shown >= state.offers.length) {
        t.cancel();
        Offer? w = pickWinner(state.offers);
        if (_claimed != null) {
          for (final o in state.offers) {
            if (o.ranked.dealer.id == _claimed) w = o;
          }
        }
        // If everybody declined, the best-ranked dealer is asked again and accepts.
        final win = w ?? Offer(plan.dealers.first, true, 150);
        Timer(Duration(milliseconds: (900 / _speed).round()), () {
          state = state.copy(phase: Phase.tracking, winner: win, progress: 0);
          _drive(win);
        });
      }
    });
  }

  void _drive(Offer w) {
    _step?.cancel();
    // Trip takes about 24 real seconds in the demo.
    const total = 24.0;
    var elapsed = 0.0;
    _step = Timer.periodic(const Duration(milliseconds: 50), (t) {
      elapsed += 0.05 * _speed;
      final p = (elapsed / total).clamp(0.0, 1.0);
      state = state.copy(progress: p);
      if (p >= 1) {
        t.cancel();
        state = state.copy(phase: Phase.handover, progress: 1);
        if (!state.autopilot) {
          _step = Timer(const Duration(seconds: 6), confirmHandover);
        }
      }
    });
  }

  /// Rider hands the part over at the gate: OTP confirmed, line restarts.
  void confirmHandover() {
    if (state.phase != Phase.handover) return;
    _step?.cancel();
    _finish(state.winner!.ranked.dealer.name);
  }

  void _finish(String source, {Duration extra = Duration.zero}) {
    _clock?.cancel();
    _step?.cancel();
    final down = state.downtime + extra;
    final inc = Incident(state.line.name, state.part?.name ?? '-', source, down,
        rupeesSaved(down, state.line.costPerHour), downtimeCost(down, state.line.costPerHour));
    state = state.copy(
        phase: Phase.delivered, downtime: down, progress: 1,
        history: [inc, ...state.history], restartedAt: DateTime.now(),
        caption: state.autopilot ? 'Part replaced. The line restarts. Rupees saved: ${rupeesSaved(down, state.line.costPerHour).round()}.' : '');
    // The story ends: the page resets itself after 40 seconds.
    _autoReset?.cancel();
    _autoReset = Timer(const Duration(seconds: 40), () {
      if (state.phase == Phase.delivered) reset();
    });
  }

  void reset() {
    _run++;
    _clock?.cancel();
    _step?.cancel();
    _autoReset?.cancel();
    _claimed = null;
    state = RescueState(history: state.history);
  }

  Future<bool> _wait(int run, bool Function() ok, {int maxSeconds = 90}) async {
    var n = 0;
    while (run == _run && !ok() && n < maxSeconds * 10) {
      await Future.delayed(const Duration(milliseconds: 100));
      n++;
    }
    return run == _run && ok();
  }

  Future<bool> _pause(int run, double seconds) async {
    await Future.delayed(Duration(milliseconds: (seconds * 1000 / _speed).round()));
    return run == _run;
  }

  void _say(String text) => state = state.copy(caption: text);

  /// Hands-free story with captions. About 55 seconds.
  Future<void> runAutopilot() async {
    reset();
    final run = _run;
    state = state.copy(autopilot: true);
    _say('Conveyor C2 is running. A bearing is about to fail.');
    if (!await _pause(run, 2.2)) return;
    haltLine();
    state = state.copy(autopilot: true);
    _say('The line stops. Every hour costs the plant rupees.');
    if (!await _pause(run, 2.6)) return;
    _say('The engineer picks the missing part: 6205-2RS bearing.');
    pickPart(partById('p-bearing'));
    if (!await _pause(run, 1.2)) return;
    _say('Rescue Ladder: shelf, then neighbours, then dealers.');
    if (!await _wait(run, () => state.phase == Phase.auction)) return;
    _say('Dealers are asked at once: who has it in hand?');
    if (!await _pause(run, 3.2)) return;
    _say('Gupta Bearing House sends a photo and claims the order.');
    dealerClaim('d-1');
    if (!await _wait(run, () => state.phase == Phase.tracking)) return;
    _say('Live tracking: the tempo drives to the plant.');
    if (!await _wait(run, () => state.phase == Phase.handover)) return;
    _say('At the gate the rider shows an OTP. The engineer confirms.');
    if (!await _pause(run, 3.5)) return;
    confirmHandover();
  }
}

final rescueProvider =
    NotifierProvider<RescueController, RescueState>(RescueController.new);
