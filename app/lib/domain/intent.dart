/// Voice and text commands are turned into a tool call by plain keyword code.
/// Gemini Live handles speech and wording. This decides what runs.
enum Tool { lineStatus, checkStock, startRescue, unknown }

class Intent {
  final Tool tool;
  final String? partId;
  const Intent(this.tool, [this.partId]);
}

const _partWords = <String, List<String>>{
  'p-bearing': ['bearing', 'बेअरिंग', 'बियरिंग', '6205'],
  'p-belt': ['belt', 'बेल्ट', 'पट्टा', 'पट्टी'],
  'p-roller': ['roller', 'रोलर'],
  'p-seal': ['seal', 'सील'],
  'p-coupling': ['coupling', 'कपलिंग'],
  'p-sensor': ['sensor', 'सेंसर'],
};

const _rescueWords = ['rescue', 'urgent', 'need', 'missing', 'stopped', 'तुरंत', 'चाहिए', 'हवा', 'हवी', 'लगेच', 'रेस्क्यू', 'खराब'];
const _statusWords = ['status', 'line', 'running', 'लाइन', 'स्थिती', 'स्थिति', 'हालत', 'चालू'];
const _stockWords = ['stock', 'shelf', 'have we', 'स्टॉक', 'शेल्फ', 'कितने', 'किती'];

Intent parseIntent(String raw) {
  final s = raw.toLowerCase();
  String? part;
  for (final e in _partWords.entries) {
    if (e.value.any(s.contains)) {
      part = e.key;
      break;
    }
  }
  bool has(List<String> w) => w.any(s.contains);
  if (part != null && has(_stockWords)) return Intent(Tool.checkStock, part);
  if (part != null && has(_rescueWords)) return Intent(Tool.startRescue, part);
  if (has(_statusWords)) return const Intent(Tool.lineStatus);
  if (part != null) return Intent(Tool.startRescue, part);
  return const Intent(Tool.unknown);
}
