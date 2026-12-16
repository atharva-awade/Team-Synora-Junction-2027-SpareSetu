import 'package:flutter_riverpod/flutter_riverpod.dart';

enum Lang { en, hi, mr }

const _s = <String, Map<Lang, String>>{
  'home': {Lang.en: 'Home', Lang.hi: 'होम', Lang.mr: 'मुख्य'},
  'rescue': {Lang.en: 'Rescue', Lang.hi: 'रेस्क्यू', Lang.mr: 'रेस्क्यू'},
  'store': {Lang.en: 'Store', Lang.hi: 'स्टोर', Lang.mr: 'स्टोअर'},
  'twin': {Lang.en: '3D Twin', Lang.hi: '3D ट्विन', Lang.mr: '3D ट्विन'},
  'voice': {Lang.en: 'Setu', Lang.hi: 'सेतु', Lang.mr: 'सेतू'},
  'halt': {Lang.en: 'Simulate: line stops', Lang.hi: 'लाइन रुकी: टेस्ट करें', Lang.mr: 'लाइन थांबली: चाचणी'},
  'start_rescue': {Lang.en: 'Start rescue', Lang.hi: 'रेस्क्यू शुरू करें', Lang.mr: 'रेस्क्यू सुरू करा'},
  'downtime': {Lang.en: 'Downtime cost so far', Lang.hi: 'अब तक का नुकसान', Lang.mr: 'आतापर्यंतचे नुकसान'},
  'saved': {Lang.en: 'Saved vs phone calls', Lang.hi: 'फोन की तुलना में बचत', Lang.mr: 'फोनच्या तुलनेत बचत'},
  'pick_part': {Lang.en: 'Which part is missing?', Lang.hi: 'कौन सा पार्ट चाहिए?', Lang.mr: 'कोणता पार्ट हवा आहे?'},
  'running': {Lang.en: 'Running', Lang.hi: 'चालू', Lang.mr: 'सुरू'},
  'halted': {Lang.en: 'Halted', Lang.hi: 'रुकी हुई', Lang.mr: 'थांबलेली'},
  'back_home': {Lang.en: 'Back to home', Lang.hi: 'होम पर जाएं', Lang.mr: 'मुख्य पानावर'},
  'count_photo': {Lang.en: 'Count from photo', Lang.hi: 'फोटो से गिनती', Lang.mr: 'फोटोवरून मोजणी'},
};

class Lx {
  final Lang lang;
  const Lx(this.lang);
  String t(String key) => _s[key]?[lang] ?? _s[key]?[Lang.en] ?? key;
}

class LangController extends Notifier<Lang> {
  @override
  Lang build() => Lang.en;
  void set(Lang l) => state = l;
}

final langProvider = NotifierProvider<LangController, Lang>(LangController.new);
final lxProvider = Provider<Lx>((ref) => Lx(ref.watch(langProvider)));
