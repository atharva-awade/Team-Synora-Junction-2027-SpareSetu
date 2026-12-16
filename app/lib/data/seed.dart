import 'models.dart';

/// All data here is demo data. The app labels it "Demo data".
const plantPos = LatLng(21.1030, 78.9870); // Hingna MIDC (approx.)
const plantName = 'Vidarbha Packaging Pvt Ltd';
const plantArea = 'Hingna MIDC';

const parts = <Part>[
  Part('p-bearing', '6205-2RS bearing', 'Deep groove, 25×52×15 mm', 'conv-c2', 180),
  Part('p-belt', 'V-belt B-68', 'Section B, 68 in', 'conv-c2', 420),
  Part('p-roller', 'Idler roller 50 mm', 'Steel, 600 mm face', 'conv-c2', 1250),
  Part('p-seal', 'Gearbox oil seal', '35×62×8 mm', 'conv-c2', 95),
  Part('p-coupling', 'Jaw coupling spider', 'GR-28, 92 Shore A', 'conv-c2', 340),
  Part('p-sensor', 'Inductive sensor M18', 'NPN, 8 mm range', 'conv-c2', 780),
  Part('pm-impeller', 'Impeller 120 mm', 'SS304, closed, 4 vane', 'pump-p1', 3400),
  Part('pm-seal', 'Mechanical seal 28 mm', 'Carbon / SiC, EPDM', 'pump-p1', 1150),
  Part('pm-bearing', 'Pump bearing 6306', 'Deep groove, 30×72×19 mm', 'pump-p1', 260),
  Part('pm-coupling', 'Pump coupling spider', 'GR-24, 95 Shore A', 'pump-p1', 290),
  Part('pm-sensor', 'Pressure sensor 0-10 bar', '4-20 mA, G1/4', 'pump-p1', 2100),
  Part('pk-jaw', 'Sealing jaw heater', '220 V, 400 W cartridge', 'pack-k1', 950),
  Part('pk-knife', 'Cutting knife', 'HSS, 80 mm, serrated', 'pack-k1', 1300),
  Part('pk-film', 'Film unwind roller', 'Aluminium, 76 mm core', 'pack-k1', 1800),
  Part('pk-sensor', 'Registration mark sensor', 'Colour, 10 mm spot', 'pack-k1', 1650),
];

const machines = <(String, String)>[
  ('conv-c2', 'Packing conveyor C2'),
  ('pump-p1', 'Process pump P1'),
  ('pack-k1', 'Pouch packer K1'),
];

Part partById(String id) => parts.firstWhere((p) => p.id == id);
List<Part> partsOf(String machineId) => parts.where((p) => p.machineId == machineId).toList();

const lines = <ProductionLine>[
  ProductionLine('line-2', 'Packing conveyor C2', 8200),
  ProductionLine('line-1', 'Filling line F1', 11500),
  ProductionLine('line-3', 'Palletiser P3', 6400),
];

const shelf = <ShelfItem>[
  ShelfItem('p-bearing', 0, 4, 'A2-04'),
  ShelfItem('p-belt', 1, 2, 'A1-11'),
  ShelfItem('p-roller', 0, 2, 'B3-02'),
  ShelfItem('p-seal', 6, 3, 'A2-09'),
  ShelfItem('p-coupling', 2, 2, 'A3-01'),
  ShelfItem('p-sensor', 1, 2, 'C1-07'),
  ShelfItem('pm-impeller', 0, 1, 'D1-01'),
  ShelfItem('pm-seal', 2, 2, 'D1-04'),
  ShelfItem('pm-bearing', 3, 2, 'D1-06'),
  ShelfItem('pm-coupling', 1, 1, 'D1-08'),
  ShelfItem('pm-sensor', 0, 1, 'D2-02'),
  ShelfItem('pk-jaw', 0, 1, 'E1-03'),
  ShelfItem('pk-knife', 2, 2, 'E1-05'),
  ShelfItem('pk-film', 1, 1, 'E2-01'),
  ShelfItem('pk-sensor', 0, 1, 'E2-04'),
];

const neighbours = <Neighbour>[
  Neighbour('n-1', 'Shree Agro Foods', 'Hingna MIDC', LatLng(21.0990, 78.9930), {'p-seal', 'p-coupling'}),
  Neighbour('n-2', 'Nagpur Plastics', 'Hingna MIDC', LatLng(21.1075, 78.9810), {'p-belt'}),
];

const dealers = <Dealer>[
  Dealer(
    id: 'd-1', name: 'Gupta Bearing House', area: 'Wadi',
    pos: LatLng(21.1480, 79.0170), reliability: 0.92,
    stock: [StockItem('p-bearing', 40, 210), StockItem('p-seal', 12, 110), StockItem('p-belt', 5, 480)],
  ),
  Dealer(
    id: 'd-2', name: 'Sai Industrial Traders', area: 'Hingna',
    pos: LatLng(21.0950, 78.9660), reliability: 0.78,
    stock: [StockItem('p-bearing', 12, 195), StockItem('p-roller', 2, 1380)],
  ),
  Dealer(
    id: 'd-3', name: 'Vidarbha Belt Centre', area: 'Kalamna',
    pos: LatLng(21.1690, 79.1210), reliability: 0.95,
    stock: [StockItem('p-belt', 22, 440), StockItem('p-coupling', 8, 360)],
  ),
  Dealer(
    id: 'd-4', name: 'Kamptee Road Engg Stores', area: 'Kamptee Rd',
    pos: LatLng(21.1760, 79.1150), reliability: 0.70,
    stock: [StockItem('p-bearing', 0, 200), StockItem('p-sensor', 4, 830), StockItem('p-roller', 3, 1300), StockItem('pk-sensor', 2, 1690)],
  ),
  Dealer(
    id: 'd-5', name: 'Butibori Hardware & Tools', area: 'Butibori',
    pos: LatLng(20.9300, 79.0200), reliability: 0.84,
    stock: [StockItem('p-bearing', 25, 188), StockItem('p-roller', 6, 1290), StockItem('p-sensor', 2, 810), StockItem('pm-impeller', 3, 3500), StockItem('pm-sensor', 2, 2150)],
  ),
  Dealer(
    id: 'd-6', name: 'Maharaj Bagh Auto & Industrial', area: 'Sitabuldi',
    pos: LatLng(21.1450, 79.0820), reliability: 0.88,
    stock: [StockItem('p-bearing', 60, 205), StockItem('p-belt', 9, 455), StockItem('p-seal', 30, 105), StockItem('p-sensor', 7, 790), StockItem('pm-bearing', 20, 255), StockItem('pm-seal', 5, 1190), StockItem('pk-jaw', 3, 980), StockItem('pk-knife', 4, 1340)],
  ),
  Dealer(
    id: 'd-7', name: 'MIHAN Spares Depot', area: 'MIHAN',
    pos: LatLng(21.0560, 79.0040), reliability: 0.90,
    stock: [StockItem('p-bearing', 18, 200), StockItem('p-coupling', 3, 350), StockItem('p-roller', 1, 1320), StockItem('pm-impeller', 1, 3420), StockItem('pk-jaw', 2, 960), StockItem('pk-film', 3, 1850), StockItem('pm-seal', 2, 1170)],
  ),
];
