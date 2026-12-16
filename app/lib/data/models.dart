class Part {
  final String id;
  final String name;
  final String spec;
  final String machineId;
  final double price;
  const Part(this.id, this.name, this.spec, this.machineId, this.price);
}

class LatLng {
  final double lat, lng;
  const LatLng(this.lat, this.lng);
}

class StockItem {
  final String partId;
  final int qty;
  final double price;
  const StockItem(this.partId, this.qty, this.price);
}

class Dealer {
  final String id;
  final String name;
  final String area;
  final LatLng pos;
  final double reliability; // 0..1, from past response history
  final List<StockItem> stock;
  final bool simulated;
  const Dealer({
    required this.id,
    required this.name,
    required this.area,
    required this.pos,
    required this.reliability,
    required this.stock,
    this.simulated = true,
  });

  StockItem? stockOf(String partId) {
    for (final s in stock) {
      if (s.partId == partId) return s;
    }
    return null;
  }
}

class Neighbour {
  final String id;
  final String name;
  final String area;
  final LatLng pos;
  final Set<String> sparePartIds;
  const Neighbour(this.id, this.name, this.area, this.pos, this.sparePartIds);
}

enum LineState { running, halted }

class ProductionLine {
  final String id;
  final String name;
  final double costPerHour; // rupees of lost output + idle wages
  const ProductionLine(this.id, this.name, this.costPerHour);
}

class ShelfItem {
  final String partId;
  final int qty;
  final int minQty;
  final String bin;
  const ShelfItem(this.partId, this.qty, this.minQty, this.bin);
}
