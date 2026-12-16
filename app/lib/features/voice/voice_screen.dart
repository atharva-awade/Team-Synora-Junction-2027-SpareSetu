import 'package:flutter/material.dart' hide Intent;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/format.dart';
import '../../core/i18n.dart';
import '../../core/theme.dart';
import '../../data/seed.dart';
import '../../domain/intent.dart';
import '../../state/rescue.dart';
import '../../widgets/ui.dart';

class Msg {
  final bool user;
  final String text;
  final String? tool;
  const Msg(this.user, this.text, [this.tool]);
}

const _hints = <Lang, List<String>>{
  Lang.en: ['Line status', 'Do we have a bearing on the shelf?', 'Urgent: need a 6205 bearing'],
  Lang.hi: ['लाइन की स्थिति', 'शेल्फ पर बेअरिंग कितने हैं?', 'तुरंत बेअरिंग चाहिए'],
  Lang.mr: ['लाइनची स्थिती', 'शेल्फवर बेअरिंग किती आहेत?', 'लगेच बेअरिंग हवी'],
};

class VoiceScreen extends ConsumerStatefulWidget {
  final VoidCallback goRescue;
  const VoiceScreen({super.key, required this.goRescue});
  @override
  ConsumerState<VoiceScreen> createState() => _VoiceScreenState();
}

class _VoiceScreenState extends ConsumerState<VoiceScreen> {
  final msgs = <Msg>[];
  final ctl = TextEditingController();

  String _reply(Intent i, Lang lang) {
    final s = ref.read(rescueProvider);
    final p = partById(i.partId ?? parts.first.id);
    switch (i.tool) {
      case Tool.lineStatus:
        final txt = s.halted
            ? {Lang.en: '${s.line.name} is halted for ${clock(s.downtime)}. Cost so far ${rupees(s.cost)}.',
               Lang.hi: '${s.line.name} रुकी है, ${clock(s.downtime)} से। अब तक ${rupees(s.cost)} का नुकसान।',
               Lang.mr: '${s.line.name} थांबली आहे, ${clock(s.downtime)} पासून. आतापर्यंत ${rupees(s.cost)} नुकसान.'}
            : {Lang.en: 'All lines are running.', Lang.hi: 'सभी लाइनें चालू हैं।', Lang.mr: 'सर्व लाइन सुरू आहेत.'};
        return txt[lang]!;
      case Tool.checkStock:
        final q = shelf.firstWhere((x) => x.partId == p.id);
        return {
          Lang.en: '${p.name}: ${q.qty} on the shelf at bin ${q.bin}. Minimum is ${q.minQty}.',
          Lang.hi: '${p.name}: शेल्फ पर ${q.qty}, बिन ${q.bin}। न्यूनतम ${q.minQty}।',
          Lang.mr: '${p.name}: शेल्फवर ${q.qty}, बिन ${q.bin}. किमान ${q.minQty}.',
        }[lang]!;
      case Tool.startRescue:
        return {
          Lang.en: 'Starting rescue for ${p.name}. Checking shelf, neighbours, then dealers.',
          Lang.hi: '${p.name} के लिए रेस्क्यू शुरू। पहले शेल्फ, फिर पड़ोसी, फिर डीलर।',
          Lang.mr: '${p.name} साठी रेस्क्यू सुरू. आधी शेल्फ, मग शेजारी, मग डीलर.',
        }[lang]!;
      case Tool.unknown:
        return {
          Lang.en: 'I did not catch that. Try: "line status" or "urgent: need a bearing".',
          Lang.hi: 'समझ नहीं आया। कहें: "लाइन की स्थिति" या "तुरंत बेअरिंग चाहिए"।',
          Lang.mr: 'समजले नाही. म्हणा: "लाइनची स्थिती" किंवा "लगेच बेअरिंग हवी".',
        }[lang]!;
    }
  }

  void _send(String text) {
    if (text.trim().isEmpty) return;
    final lang = ref.read(langProvider);
    final i = parseIntent(text);
    final c = ref.read(rescueProvider.notifier);
    setState(() {
      msgs.add(Msg(true, text));
      msgs.add(Msg(false, _reply(i, lang), switch (i.tool) {
        Tool.lineStatus => 'line_status()',
        Tool.checkStock => 'check_stock(${i.partId})',
        Tool.startRescue => 'start_rescue(${i.partId})',
        Tool.unknown => null,
      }));
    });
    ctl.clear();
    if (i.tool == Tool.startRescue) {
      final st = ref.read(rescueProvider);
      if (st.phase == Phase.running || st.phase == Phase.delivered) {
        c.reset();
        c.haltLine();
      }
      c.pickPart(partById(i.partId!));
      Future.delayed(const Duration(milliseconds: 900), widget.goRescue);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = ref.watch(langProvider);
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(children: [
          Expanded(child: Text('Setu Voice', style: T.h1)),
          for (final l in Lang.values)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: SmallButton(switch (l) { Lang.en => 'EN', Lang.hi => 'हि', Lang.mr => 'म' },
                  active: lang == l, onTap: () => ref.read(langProvider.notifier).set(l)),
            ),
        ]),
      ),
      Expanded(
        child: ListView(padding: const EdgeInsets.symmetric(horizontal: 16), children: [
          Panel(
            color: const Color(0xFFFFF7DC),
            child: Text(
              'Demo mode: type or tap a phrase. With keys set, Gemini Live hears your voice and speaks back. Plain code runs the tools, never the model.',
              style: T.small,
            ),
          ),
          const SizedBox(height: 10),
          for (final h in _hints[lang]!)
            Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Align(alignment: Alignment.centerLeft, child: SmallButton(h, onTap: () => _send(h))),
            ),
          const SizedBox(height: 8),
          for (final m in msgs)
            Align(
              alignment: m.user ? Alignment.centerRight : Alignment.centerLeft,
              child: Container(
                margin: const EdgeInsets.only(bottom: 8),
                constraints: const BoxConstraints(maxWidth: 300),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: m.user ? C.graphite : C.surface,
                  borderRadius: BorderRadius.circular(rBig),
                  border: Border.all(color: C.line),
                ),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(m.text, style: T.body.copyWith(color: m.user ? C.surface : C.graphite)),
                  if (m.tool != null) ...[
                    const SizedBox(height: 4),
                    Text('tool: ${m.tool}', style: T.label.copyWith(color: C.green)),
                  ],
                ]),
              ),
            ),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Row(children: [
          Expanded(
            child: TextField(
              controller: ctl,
              onSubmitted: _send,
              style: T.body,
              decoration: InputDecoration(
                hintText: 'Speak or type…',
                filled: true,
                fillColor: C.surface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(rSmall),
                    borderSide: const BorderSide(color: C.graphite, width: 1.4)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 56, height: 56,
            child: Material(
              color: C.yellow,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(rSmall),
                  side: const BorderSide(color: C.graphite, width: 2)),
              child: InkWell(
                onTap: () => _send(ctl.text),
                child: Icon(Icons.mic, color: C.graphite),
              ),
            ),
          ),
        ]),
      ),
    ]);
  }
}
