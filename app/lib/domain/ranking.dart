import 'dart:math';
import '../data/models.dart';

const roadFactor = 1.35; // straight line to road distance
const cityKmh = 28.0;
const packMinutes = 8.0; // dealer picks and packs

double haversineKm(LatLng a, LatLng b) {
  const r = 6371.0;
  double rad(double d) => d * pi / 180;
  final dLat = rad(b.lat - a.lat), dLng = rad(b.lng - a.lng);
  final h = pow(sin(dLat / 2), 2) +
      cos(rad(a.lat)) * cos(rad(b.lat)) * pow(sin(dLng / 2), 2);
  return 2 * r * asin(sqrt(h));
}

double roadKm(LatLng a, LatLng b) => haversineKm(a, b) * roadFactor;

double driveMinutes(LatLng a, LatLng b) => roadKm(a, b) / cityKmh * 60;

class RankedDealer {
  final Dealer dealer;
  final StockItem stock;
  final double km;
  final double etaMin; // pack + drive
  final double score; // lower is better
  const RankedDealer(this.dealer, this.stock, this.km, this.etaMin, this.score);
}

/// Pure ranking. AI never picks the dealer: this function does.
/// score = eta + 30 * (1 - reliability) + 0.2 * (% above cheapest price)
List<RankedDealer> rankDealers({
  required List<Dealer> dealers,
  required String partId,
  required LatLng from,
  int needed = 1,
  double maxMinutes = 60,
}) {
  final withStock = <(Dealer, StockItem)>[];
  for (final d in dealers) {
    final s = d.stockOf(partId);
    if (s != null && s.qty >= needed) withStock.add((d, s));
  }
  if (withStock.isEmpty) return [];
  final cheapest = withStock.map((e) => e.$2.price).reduce(min);
  final out = <RankedDealer>[];
  for (final (d, s) in withStock) {
    final km = roadKm(from, d.pos);
    final eta = packMinutes + km / cityKmh * 60;
    if (eta > maxMinutes) continue;
    final over = (s.price - cheapest) / cheapest * 100;
    final score = eta + 30 * (1 - d.reliability) + 0.2 * over;
    out.add(RankedDealer(d, s, km, eta, score));
  }
  out.sort((a, b) => a.score.compareTo(b.score));
  return out;
}
