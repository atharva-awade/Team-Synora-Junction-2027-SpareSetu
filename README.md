# SpareSetu

**No line stops for want of a part.**
Junction 2027 (Advantage Vidarbha), Round 1 · Team Synora

When a missing spare part stops a production line in a Vidarbha MSME plant, SpareSetu runs the **Rescue Ladder**: own shelf, then a neighbouring plant, then dealers on a map, ranked by time to reach the plant. The dealers answer in an auction, the part is tracked to the gate, and a rupee meter shows the downtime saved.

**Live demo:** see the repository's *Deployments* panel (GitHub Pages). Open it on a laptop: it shows the Plant phone, the Dealer phone and the live map side by side.

## Try it in 60 seconds

1. Open the live demo.
2. On the Plant phone press **Simulate: line stops**. The downtime meter starts (demo clock: 1 second = 1 minute).
3. Pick **6205-2RS bearing**. The ladder checks the shelf, then neighbours, then dealers.
4. On the Dealer phone press **I have it: send photo** to win the order yourself, or let a simulated dealer win.
5. Watch the tempo drive to the plant. When it arrives the meter stops and shows the rupees saved and an incident record.
6. Open **3D Twin**: drag to turn the conveyor, switch Healthy, Worn and Broken, try Exploded and X-ray, tap a part.
7. Open **Setu** and type or tap a phrase in English, Hindi or Marathi.

## What is real and what is simulated

| Part | Status |
|---|---|
| Ranking, rescue ladder, downtime maths, commission, intent parsing | Real code, unit tested (`app/lib/domain`) |
| Dealers, stock, prices, plants | **Demo data**, clearly labelled in the app |
| Dealer replies | Simulated, with realistic delays and refusals; the Dealer phone is interactive |
| Map | Stylised Nagpur map drawn in the app; Google Maps is the live-mode target |
| 3D twin | Own 3D engine in Dart (no plugin), runs on web and Android |
| Photo counting | Sample photo in demo; Gemini vision through a backend function in live mode |
| Voice | Typed or tapped phrases in demo; Gemini Live in live mode |

AI reads and talks. Plain code decides: it ranks dealers, picks the rung and works out the rupees.

## Run it

```bash
cd app
flutter pub get
flutter test
flutter run -d chrome
```

Android: `flutter build apk --release` (also built by the *Build Android APK* workflow).

## Layout

```
app/lib/domain     ranking, ladder, downtime, simulator, intent (pure Dart, tested)
app/lib/data       models and demo seed data
app/lib/state      rescue state machine (Riverpod)
app/lib/features   home, rescue, store, twin (3D), voice, dealer, stage
app/test           unit tests
.github/workflows  CI, GitHub Pages deploy, APK build
```

## Business model in one line

Free for the plant. We earn when a rescue succeeds (fee per rescue, dealer commission), then on routine orders, a Pro plan, credit referral, and cluster data.

## Licences

Flutter, Riverpod, go_router and google_fonts (Anek Latin, SIL Open Font Licence) are used under their own licences.
