import 'package:flutter_test/flutter_test.dart';
import 'package:sparesetu/core/format.dart';
import 'package:sparesetu/data/models.dart';
import 'package:sparesetu/data/seed.dart';
import 'package:sparesetu/domain/downtime.dart';
import 'package:sparesetu/domain/intent.dart';
import 'package:sparesetu/domain/ladder.dart';
import 'package:sparesetu/domain/ranking.dart';
import 'package:sparesetu/domain/simulator.dart';
import 'package:sparesetu/features/dealer/dealer_app.dart';

void main() {
  group('format', () {
    test('Indian grouping', () {
      expect(rupees(1234567), '₹12,34,567');
      expect(rupees(999), '₹999');
      expect(rupees(100000), '₹1,00,000');
    });
  });

  group('ranking', () {
    test('only dealers with stock, nearest reliable first', () {
      final r = rankDealers(dealers: dealers, partId: 'p-bearing', from: plantPos);
      expect(r.every((x) => x.stock.qty > 0), true);
      expect(r.any((x) => x.dealer.id == 'd-4'), false); // zero stock
      for (var i = 1; i < r.length; i++) {
        expect(r[i].score >= r[i - 1].score, true);
      }
    });
    test('nobody stocks it -> empty', () {
      expect(rankDealers(dealers: dealers, partId: 'nope', from: plantPos), isEmpty);
    });
    test('distance sanity: Hingna to Wadi is a few km', () {
      final km = haversineKm(plantPos, dealers[0].pos);
      expect(km > 4 && km < 12, true);
    });
  });

  group('ladder', () {
    test('seal is on the shelf', () {
      final p = planRescue(partId: 'p-seal', shelf: shelf, neighbours: neighbours, dealers: dealers, plant: plantPos);
      expect(p.rung, Rung.shelf);
    });
    test('coupling comes from a neighbour', () {
      final s = shelf.map((e) => e.partId == 'p-coupling' ? ShelfItem(e.partId, 0, e.minQty, e.bin) : e).toList();
      final p = planRescue(partId: 'p-coupling', shelf: s, neighbours: neighbours, dealers: dealers, plant: plantPos);
      expect(p.rung, Rung.neighbour);
    });
    test('bearing goes to dealers', () {
      final p = planRescue(partId: 'p-bearing', shelf: shelf, neighbours: neighbours, dealers: dealers, plant: plantPos);
      expect(p.rung, Rung.dealer);
      expect(p.dealers, isNotEmpty);
    });
    test('unknown part falls to Make', () {
      final p = planRescue(partId: 'zzz', shelf: shelf, neighbours: neighbours, dealers: dealers, plant: plantPos);
      expect(p.rung, Rung.make);
    });
  });

  group('downtime', () {
    test('cost per hour', () {
      expect(downtimeCost(const Duration(minutes: 30), 8200), 4100);
    });
    test('saved vs baseline', () {
      expect(rupeesSaved(const Duration(hours: 1), 8200), 4 * 8200);
    });
    test('saved never negative', () {
      expect(rupeesSaved(const Duration(hours: 9), 8200), 0);
    });
  });

  group('simulator', () {
    test('repeatable for a seed', () {
      final r = rankDealers(dealers: dealers, partId: 'p-bearing', from: plantPos);
      final a = simulateAuction(r, seed: 5);
      final b = simulateAuction(r, seed: 5);
      expect([for (final o in a) o.ranked.dealer.id], [for (final o in b) o.ranked.dealer.id]);
    });
    test('winner is an accepted offer', () {
      final r = rankDealers(dealers: dealers, partId: 'p-bearing', from: plantPos);
      final w = pickWinner(simulateAuction(r));
      expect(w, isNotNull);
      expect(w!.accepted, true);
    });
  });

  group('intent', () {
    test('english rescue', () => expect(parseIntent('Urgent: need a 6205 bearing').tool, Tool.startRescue));
    test('hindi rescue', () => expect(parseIntent('तुरंत बेअरिंग चाहिए').tool, Tool.startRescue));
    test('marathi stock', () => expect(parseIntent('शेल्फवर बेअरिंग किती आहेत?').tool, Tool.checkStock));
    test('status', () => expect(parseIntent('line status').tool, Tool.lineStatus));
    test('unknown', () => expect(parseIntent('hello there').tool, Tool.unknown));
  });

  test('commission is 4% capped at 500', () {
    expect(commission(210), closeTo(8.4, 1e-9));
    expect(commission(20000), 500);
  });
}
