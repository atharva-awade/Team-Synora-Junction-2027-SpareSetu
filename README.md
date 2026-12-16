<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:111518,100:FFC61A&height=230&section=header&text=SpareSetu%3A%20The%2060-Minute%20Rescue%20for%20Stopped%20Production%20Lines&fontSize=26&fontColor=ffffff&animation=fadeIn&fontAlignY=38&desc=No%20line%20stops%20for%20want%20of%20a%20part&descAlignY=60&descSize=20" width="100%"/>

<p>
  <img src="https://img.shields.io/badge/Team-Synora-FFC61A?style=for-the-badge&logoColor=white" />
  <img src="https://img.shields.io/badge/Platform-Flutter%20Web%20%2B%20Android-02569B?style=for-the-badge&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Architecture-Rescue%20Ladder-1E2226?style=for-the-badge" />
  <img src="https://img.shields.io/badge/Junction%202027-Round%201-2E8B57?style=for-the-badge" />
</p>

<p>
  <img src="https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white" />
  <img src="https://img.shields.io/badge/Dart-0175C2?style=flat-square&logo=dart&logoColor=white" />
  <img src="https://img.shields.io/badge/Riverpod-1E2226?style=flat-square" />
  <img src="https://img.shields.io/badge/Custom%203D%20Engine-FFC61A?style=flat-square&logoColor=black" />
  <img src="https://img.shields.io/badge/GitHub%20Actions-2088FF?style=flat-square&logo=githubactions&logoColor=white" />
  <img src="https://img.shields.io/badge/GitHub%20Pages-222222?style=flat-square&logo=githubpages&logoColor=white" />
</p>

### [Open the live demo](https://atharva-awade.github.io/Team-Synora-Junction-2027-SpareSetu/)

<br/>

> ### Other tools list dealers. We run the rescue.
> When a spare part goes missing, SpareSetu climbs a **Rescue Ladder**: own shelf, neighbouring plant, nearby dealers in a live auction, local making, safe substitute. It tracks the part to the gate and shows the rupees of downtime saved. **AI reads and talks; plain, tested code decides.**

</div>

---

## Table of Contents

- [The Spare Part Dilemma](#the-spare-part-dilemma)
- [What We Built](#what-we-built)
- [The Rescue Ladder](#the-rescue-ladder)
- [Try It in 60 Seconds](#try-it-in-60-seconds)
- [The Rescue Auction and Ranking](#the-rescue-auction-and-ranking)
- [Interactive 3D Digital Twin](#interactive-3d-digital-twin)
- [Setu Voice](#setu-voice)
- [Feature Highlights](#feature-highlights)
- [What Is Real and What Is Simulated](#what-is-real-and-what-is-simulated)
- [System Architecture](#system-architecture)
- [Tech Stack](#tech-stack)
- [Role-Based Workflows](#role-based-workflows)
- [Business Model](#business-model)
- [Getting Started](#getting-started)
- [Project Structure](#project-structure)
- [Team Synora](#team-synora)

---

## The Spare Part Dilemma

When one bearing fails in a Vidarbha MSME plant, the whole line stops, and the clock starts at thousands of rupees an hour.

- **Hours lost to phone calls**: A supervisor rings dealers one by one. Nobody knows who has the part, how far away they are, or whether they will actually deliver.
- **No price or speed signal**: The nearest dealer is not always the fastest or the most reliable, and there is no way to compare offers quickly.
- **Invisible cost**: Downtime is felt, but never counted in rupees, so spares are never stocked in time.

**SpareSetu replaces the phone scramble with a control room.** It checks what the plant already holds, then widens the search ring by ring until the part is found, and it shows the cost of every minute.

---

## What We Built

```
Line Stops  ->  Rescue Ladder  ->  Dealer Auction  ->  Live Tracking  ->  OTP Handover
 One tap,        Shelf, Neighbour,  Ranked by speed,    Drive-time rings,   Line restarts,
 rupee meter     Dealer, Make,      reliability and     tempo on the map    rupees saved
 starts          Substitute         price
```

- 🪜 **Rescue Ladder**: Prevent, Shelf, Neighbour, Dealer, Make, Substitute, each step tried in order, with a live caption of what is happening.
- ⏱️ **Rupee Downtime Meter**: A running cost counter (for example ₹8,200 an hour for the packing conveyor) and the rupees saved against a 5-hour baseline.
- 🏁 **Dealer Auction**: Nearby dealers answer, and plain code ranks them. The winner is the dealer who serves the plant best, not just the cheapest.
- 🗺️ **Tracking**: A Nagpur map with drive-time rings, dealer pins and a tempo driving to the plant.
- 🔐 **OTP Handover**: The part is confirmed at the gate, then the line restarts.
- 🧊 **3D Digital Twin**: Conveyor, pump and packer, with the failed part highlighted and a swap animation on delivery.
- 🎙️ **Setu Voice**: Ask for a part or check status in English, Hindi or Marathi.
- 🎬 **Autopilot Demo**: One button runs the whole rescue by itself in about a minute, then resets.

---

## The Rescue Ladder

| Step | What happens | Who answers |
|:---|:---|:---|
| **Prevent** | Low-stock alerts from the plant store before the line stops | Plant store |
| **Shelf** | Check the plant's own spares first | Plant store |
| **Neighbour** | Ask a nearby plant that may hold the same part | Neighbour plants |
| **Dealer** | Open the rescue auction to dealers in drive-time rings | Dealers |
| **Make** | Find a local workshop that can fabricate the part | Local makers |
| **Substitute** | Suggest a safe equivalent when nothing else works | Plant engineer |

The ladder stops at the first step that works. Every step is plain code, so the same input always gives the same plan.

---

## Try It in 60 Seconds

1. Open the [live demo](https://atharva-awade.github.io/Team-Synora-Junction-2027-SpareSetu/) on a laptop (1000 px wide or more).
2. Press **Autopilot demo** and watch the line stop, the ladder run, dealers bid, the tempo drive in and the OTP handover finish.
3. Or take control: press **Stop line C2**, pick the failed part, then use the **Dealer phone** to claim the order yourself.
4. Drag, zoom and right-click the **3D twin** to orbit it and break any part.

On a phone the demo opens the Plant app. Dealers, stock and prices are simulated and labelled **Demo data** in the app.

---

## The Rescue Auction and Ranking

Dealers are scored by plain, unit-tested code:

```
score = ETA (minutes) + 30 x (1 - reliability) + 0.2 x (% above cheapest price)
```

Lower is better. A slightly dearer dealer who arrives sooner and has a better delivery record beats a cheaper one who is far away. The platform takes a commission of **4%, capped at ₹500**, only on a successful rescue.

| Check | Where |
|:---|:---|
| Dealer ranking | `app/lib/domain/ranking.dart` |
| Rescue ladder planner | `app/lib/domain/ladder.dart` |
| Seeded auction simulator | `app/lib/domain/simulator.dart` |
| Downtime and rupees saved | `app/lib/domain/downtime.dart` |
| Voice intent parser (English, Hindi, Marathi) | `app/lib/domain/intent.dart` |

**19 unit tests** run on every push in CI: `cd app && flutter test`.

---

## Interactive 3D Digital Twin

A pure-Dart 3D engine (no WebGL plugin, no model files) renders three machines.

- **Conveyor, Pump, Packer**: switch machine, switch state (healthy, worn, broken).
- **Orbit and zoom**: drag to rotate, scroll or pinch to zoom, camera presets for front, top, side and isometric.
- **Hover and tap**: parts show labels; tap to inspect, right-click or long-press to break one.
- **Exploded view and X-ray**: see every part and what the failure stops downstream.
- **Live telemetry**: RPM, amps, vibration and temperature gauges.
- **Swap animation**: when the part arrives, the twin plays the replacement and the machine turns healthy.

---

## Setu Voice

Typed or tapped phrases in **English, Hindi and Marathi** are turned into intents such as "I need a bearing", "stock check" or "status", using a keyword intent parser. Live Gemini voice is optional and switches on when keys are configured (see [Getting Started](#getting-started)).

---

## Feature Highlights

| Feature | Description |
|:---|:---|
| **🎛️ Control-room UI** | Dark plant control room with KPI strip, ladder strip, rupee meter and captions |
| **📱 Two live phones** | Plant engineer and dealer apps side by side, both interactive |
| **📦 Plant Store** | Stock list, low-stock alerts, photo counting and short-shipment log (demo mode) |
| **🔔 Dealer app** | Incoming rescue request, accept or decline, handover case |
| **🌐 3 languages** | English, Hindi (हिन्दी), Marathi (मराठी) |
| **♿ Responsive** | Three columns on wide screens, Plant app on phones |
| **🚀 One-push deploy** | Every push to `main` builds, tests and redeploys the live demo |

---

## What Is Real and What Is Simulated

We label everything honestly.

| Area | Status |
|:---|:---|
| Dealer ranking, ladder, auction, downtime maths, commission | **Real, plain Dart, unit tested** |
| 3D digital twin (own renderer) | **Real** |
| Rescue state machine, OTP handover, autopilot | **Real** |
| Nagpur map, tempo and drive-time rings | **Painted map, simulated movement** |
| Dealers, stock, prices, replies | **Simulated, marked "Demo data"** |
| Voice and photo counting | **Demo mode** (live Gemini when keys are set) |
| Google Maps and Places | **Planned** (needs a restricted key) |

---

## System Architecture

```mermaid
flowchart TD
  subgraph Client["Flutter Client (Web and Android)"]
    UI["Control room, Plant phone, Dealer phone"]
    TWIN["Pure-Dart 3D Twin Engine"]
    MAP["Nagpur Map and Tracking"]
    VOICE["Setu Voice (en, hi, mr)"]
  end

  subgraph Domain["Domain Layer (plain Dart, tested)"]
    RANK["Dealer Ranking"]
    LADDER["Rescue Ladder Planner"]
    AUC["Auction Simulator"]
    DOWN["Downtime and Rupees Saved"]
    INTENT["Intent Parser"]
  end

  subgraph State["State (Riverpod)"]
    RESCUE["Rescue State Machine and Autopilot"]
  end

  subgraph CI["GitHub Actions"]
    TEST["Analyze and Test"]
    PAGES["Build Web and Deploy to Pages"]
    APK["Build Android APK"]
  end

  UI --> RESCUE
  RESCUE --> LADDER
  RESCUE --> RANK
  RESCUE --> AUC
  RESCUE --> DOWN
  VOICE --> INTENT
  RESCUE --> TWIN
  RESCUE --> MAP
  TEST --> PAGES
  TEST --> APK
```

---

## Tech Stack

<table>
<tr>
<td valign="top" width="50%">

### App
| Component | Technology |
|:---|:---|
| **Framework** | Flutter and Dart |
| **State** | Riverpod |
| **Routing** | go_router |
| **3D** | Own painter-based engine (no plugin) |
| **Map** | Custom painter, Nagpur data |
| **Animation** | flutter_animate |
| **Fonts** | Google Fonts (Anek Latin, JetBrains Mono) |

</td>
<td valign="top" width="50%">

### Delivery
| Component | Technology |
|:---|:---|
| **CI** | GitHub Actions: analyze and test |
| **Live demo** | GitHub Pages, auto-deploy |
| **Android** | APK built by workflow |
| **Optional AI** | Gemini through Firebase AI Logic |
| **Optional map** | Google Maps, domain-restricted key |
| **Secrets** | GitHub Actions secrets, never in code |

</td>
</tr>
</table>

---

## Role-Based Workflows

| Feature Area | 🏭 Plant Engineer | 🚚 Dealer | 🛡️ Platform |
|:---|:---:|:---:|:---:|
| Stop line and start rescue | ✅ | ❌ | ❌ |
| View ladder, meter, 3D twin | ✅ | ❌ | ✅ |
| Receive rescue request | ❌ | ✅ | ❌ |
| Accept, bid and deliver | ❌ | ✅ | ❌ |
| OTP handover | ✅ Confirm | ✅ Show code | ❌ |
| Store and low-stock alerts | ✅ | ✅ Own stock | ❌ |
| Commission (4%, cap ₹500) | ❌ | ✅ Pays on success | ✅ Collects |

---

## Business Model

- **Free for plants.** No subscription to start.
- **Dealers pay only when they win**: 4% of the order, capped at ₹500.
- **Add-ons later**: stock-alert plans, maker network fees and plant analytics.
- **Expansion**: Vidarbha MSME clusters first (Hingna, Butibori, MIHAN), then other industrial belts.

---

## Getting Started

### Prerequisites
- **Flutter SDK** (stable channel) with Dart 3.14 or higher ([Install Guide](https://docs.flutter.dev/get-started/install))
- Chrome for the web build, or Android SDK for the APK

### 1. Clone the repository
```bash
git clone https://github.com/atharva-awade/Team-Synora-Junction-2027-SpareSetu.git
cd Team-Synora-Junction-2027-SpareSetu/app
```

### 2. Install and test
```bash
flutter pub get
flutter test
```

### 3. Run the app
```bash
flutter run -d chrome
```

### 4. Build the web demo
```bash
flutter build web --release --no-web-resources-cdn
```

### Optional: live Maps and Gemini
The app works without keys in labelled demo mode. To enable live services, add these as **GitHub Actions secrets** (Settings, Secrets and variables, Actions). Never commit keys.

| Secret | Purpose |
|:---|:---|
| `MAPS_BROWSER_KEY` | Google Maps, restricted to the demo domain |
| `FIREBASE_API_KEY`, `FIREBASE_APP_ID`, `FIREBASE_PROJECT_ID`, `FIREBASE_SENDER_ID` | Gemini through Firebase AI Logic |

---

## Project Structure

```
Team-Synora-Junction-2027-SpareSetu/
├── .github/workflows/         # CI, Pages deploy and APK build
├── app/
│   ├── android/               # Android configuration
│   ├── web/                   # Web shell
│   ├── test/                  # 19 unit tests for the domain layer
│   └── lib/
│       ├── core/              # Theme, formatting, English / Hindi / Marathi strings
│       ├── data/              # Models and seeded Nagpur data
│       ├── domain/            # Ranking, ladder, auction, downtime, intent (plain, tested)
│       ├── state/             # Rescue state machine and autopilot
│       ├── features/
│       │   ├── stage/         # Control room and Plant app shell
│       │   ├── rescue/        # Rescue flow and OTP handover
│       │   ├── twin/          # 3D engine, view and screen
│       │   ├── track/         # Map and tracking
│       │   ├── dealer/        # Dealer app
│       │   ├── store/         # Plant store
│       │   ├── voice/         # Setu Voice
│       │   └── home/          # Plant home
│       ├── widgets/           # Shared UI pieces
│       └── main.dart          # Entry point and routes
└── README.md
```

---

## Team Synora

Built for **Junction 2027** (Advantage Vidarbha, Nagpur) by **Team Synora**:

- **Atharva Awade** ([@atharva-awade](https://github.com/atharva-awade))

<div align="center">

<br/>

**No line stops for want of a part.**

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:FFC61A,100:111518&height=110&section=footer" width="100%"/>

</div>
