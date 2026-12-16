import '../data/models.dart';
import 'ranking.dart';

enum Rung { prevent, shelf, neighbour, dealer, make, substitute }

extension RungText on Rung {
  String get title => switch (this) {
        Rung.prevent => 'Prevent',
        Rung.shelf => 'Shelf',
        Rung.neighbour => 'Neighbour',
        Rung.dealer => 'Dealer',
        Rung.make => 'Make',
        Rung.substitute => 'Substitute',
      };
}

class LadderResult {
  final Rung rung;
  final String detail;
  final Neighbour? neighbour;
  final ShelfItem? shelfItem;
  final List<RankedDealer> dealers;
  const LadderResult(this.rung, this.detail,
      {this.neighbour, this.shelfItem, this.dealers = const []});
}

/// Picks the first rung that can solve it. Pure and tested.
LadderResult planRescue({
  required String partId,
  required List<ShelfItem> shelf,
  required List<Neighbour> neighbours,
  required List<Dealer> dealers,
  required LatLng plant,
}) {
  for (final s in shelf) {
    if (s.partId == partId && s.qty > 0) {
      return LadderResult(Rung.shelf, 'In stock at bin ${s.bin}', shelfItem: s);
    }
  }
  Neighbour? nearest;
  double best = double.infinity;
  for (final n in neighbours) {
    if (n.sparePartIds.contains(partId)) {
      final d = roadKm(plant, n.pos);
      if (d < best) {
        best = d;
        nearest = n;
      }
    }
  }
  if (nearest != null) {
    return LadderResult(Rung.neighbour,
        '${nearest.name} can lend it, ${best.toStringAsFixed(1)} km away',
        neighbour: nearest);
  }
  final ranked = rankDealers(
      dealers: dealers, partId: partId, from: plant, maxMinutes: 60);
  if (ranked.isNotEmpty) {
    return LadderResult(Rung.dealer, '${ranked.length} dealers within an hour',
        dealers: ranked);
  }
  return const LadderResult(Rung.make, 'No stock nearby. Send a drawing to job shops');
}
