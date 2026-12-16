import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models.dart';
import '../data/seed.dart';
import '../domain/downtime.dart';
import '../domain/ladder.dart';
import '../domain/simulator.dart';

enum Phase { running, halted, ladder, auction, tracking, delivered }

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
  });

  RescueState copy({
    Phase? phase, ProductionLine? line, Part? part, Duration? downtime,
    LadderResult? ladder, int? ladderStep, List<Offer>? offers, int? offersShown,
    Offer? winner, double? progress, List<Incident>? history, bool clearPart = false,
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
      );

  double get cost => downtimeCost(downtime, line.costPerHour);
  bool get halted => phase != Phase.running && phase != Phase.delivered;
}

class RescueController extends Notifier<RescueState> {
  Timer? _clock;
  Timer? _step;
  double _speed = 1; // test hook

  @override
  RescueState build() {
    ref.onDispose(() {
      _clock?.cancel();
      _step?.cancel();
    });
    return const RescueState();
  }

  void setSpeed(double s) => _speed = s;

  void haltLine() {
    if (state.phase != Phase.running && state.phase != Phase.delivered) return;
    _clock?.cancel();
    state = state.copy(
        phase: Phase.halted, downtime: Duration.zero, clearPart: true,
        offers: [], offersShown: 0, progress: 0, ladderStep: 0);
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
        final w = pickWinner(state.offers);
        if (w == null) return;
        Timer(Duration(milliseconds: (900 / _speed).round()), () {
          state = state.copy(phase: Phase.tracking, winner: w, progress: 0);
          _drive(w);
        });
      }
    });
  }

  void _drive(Offer w) {
    _step?.cancel();
    // Trip takes about 20 real seconds in the demo.
    const total = 20.0;
    var elapsed = 0.0;
    _step = Timer.periodic(const Duration(milliseconds: 50), (t) {
      elapsed += 0.05 * _speed;
      final p = (elapsed / total).clamp(0.0, 1.0);
      state = state.copy(progress: p);
      if (p >= 1) {
        t.cancel();
        _finish(w.ranked.dealer.name);
      }
    });
  }

  void _finish(String source, {Duration extra = Duration.zero}) {
    _clock?.cancel();
    _step?.cancel();
    final down = state.downtime + extra;
    final inc = Incident(state.line.name, state.part?.name ?? '-', source, down,
        rupeesSaved(down, state.line.costPerHour), downtimeCost(down, state.line.costPerHour));
    state = state.copy(
        phase: Phase.delivered, downtime: down, progress: 1,
        history: [inc, ...state.history]);
  }

  void reset() {
    _clock?.cancel();
    _step?.cancel();
    state = RescueState(history: state.history);
  }
}

final rescueProvider =
    NotifierProvider<RescueController, RescueState>(RescueController.new);
