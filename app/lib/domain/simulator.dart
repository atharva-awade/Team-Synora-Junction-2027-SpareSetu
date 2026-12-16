import 'dart:math';
import 'ranking.dart';

class Offer {
  final RankedDealer ranked;
  final bool accepted;
  final int replySeconds; // simulated reply time, before demo speed-up
  const Offer(this.ranked, this.accepted, this.replySeconds);
}

/// Dealer simulator: realistic delays, refusals and a spread of replies.
/// Deterministic for a given seed so tests and demos repeat.
List<Offer> simulateAuction(List<RankedDealer> ranked, {int seed = 7}) {
  final rnd = Random(seed);
  final offers = <Offer>[];
  for (final r in ranked) {
    final accepts = rnd.nextDouble() < r.dealer.reliability;
    final delay = 20 + rnd.nextInt(100) + ((1 - r.dealer.reliability) * 120).round();
    offers.add(Offer(r, accepts, delay));
  }
  offers.sort((a, b) => a.replySeconds.compareTo(b.replySeconds));
  return offers;
}

/// First dealer to accept with the best combined time wins.
Offer? pickWinner(List<Offer> offers) {
  Offer? best;
  double bestT = double.infinity;
  for (final o in offers) {
    if (!o.accepted) continue;
    final t = o.replySeconds / 60 + o.ranked.etaMin;
    if (t < bestT) {
      bestT = t;
      best = o;
    }
  }
  return best;
}
