# StudyFlow

A native macOS Pomodoro timer with a deep gamification rank system — built with SwiftUI and SwiftData.

StudyFlow is inspired by the flow state concept: distraction-free focus sessions, per-subject progress tracking, and a competitive rank ladder that reflects your real-world expertise growth over time.

---

## Features

### Pomodoro Timer
- Classic focus/break cycle (25 min work → 5 min short break → 15 min long break)
- Fully configurable durations via Settings
- Circular progress ring with real-time countdown
- Menu bar integration — live timer display, pause/resume via right-click, open app via left-click
- Local notifications at session end
- Session cycle indicator (tracks progress toward long break)

### Per-Subject Rank System (ELO + Decay)
Each subject has its own independent rank. Being a C Programming master doesn't make you a Biology expert.

Every subject tracks two separate values:

| Value | Description |
|---|---|
| **Level** | Your lifetime hours — permanent, never decreases. Your archived expertise. |
| **Active Rank** | Your current form — tied to recent activity. Decays with inactivity. |

**25-rank ladder** from Unranked to Meisterschaft (10,000 hours), mirroring the structure of competitive games:

```
Unranked → Bronze IV–I → Silver IV–I → Gold IV–I → Platin IV–I
         → Diamant IV–I → Master → Grandmaster → Meisterschaft
```

**Rank Points** — 100 points per division, 20 points earned per learning hour.

### Shield System (Inactivity Buffer)
Every 2 hours studied in a day earns +1 Shield Day. Shields protect your rank during vacations, exam breaks, or illness. Each inactive day consumes one shield day. Rank decay only kicks in when the shield hits zero.

| Rank Tier | Max Shield Days | Decay (pts/day when shield = 0) |
|---|---|---|
| Bronze / Silver | 7 days | 0 (no decay — basics stick) |
| Gold / Platin | 14 days | −5 pts/day |
| Diamant | 21 days | −15 pts/day |
| Master / Grandmaster | 28 days | −30 pts/day |

**Rank-up celebrations** — animated overlay with burst effect when your active rank increases.

### Subjects & Tasks
- Create subjects (Fächer) with a name, color, and SF Symbol
- Add tasks per subject with open / in progress / done status
- Select a subject and task before each session
- All study time is attributed to the selected subject
- Per-subject stats: total hours, rank, shield days, active rank vs. peak level

### Statistics
- Session history with right-click delete
- GitHub-style daily heatmap
- Swift Charts breakdown by subject
- Overview: total hours, completed cycles, current streak, session count
- Detailed today timeline

### Integrations
- **Calendar** — auto-creates events for completed sessions
- **HealthKit** — logs mindful sessions for completed work blocks
- **Notifications** — scheduled break reminders

---

## Tech Stack

| Layer | Technology |
|---|---|
| UI | SwiftUI (macOS 26+) |
| Persistence | SwiftData |
| Observation | `@Observable` macro (Swift 5.9+) |
| Charts | Swift Charts |
| Menu Bar | NSStatusItem (AppKit) |
| Calendar | EventKit |
| Health | HealthKit |
| Notifications | UserNotifications |
| Concurrency | Swift 6 strict concurrency (`MainActor`) |

---

## Architecture

```
StudyFlow/
├── Models/
│   ├── Rank.swift              # 25-rank system, RankTier decay config
│   ├── Subject.swift           # @Model — per-subject ELO/decay logic
│   ├── StudySession.swift      # @Model — individual timer sessions
│   ├── UserProfile.swift       # @Model — global stats singleton
│   └── StudyTask.swift         # @Model — tasks per subject
│
├── ViewModels/
│   ├── TimerViewModel.swift    # FSM: idle → running → paused → finished
│   ├── RankViewModel.swift     # Global rank state (legacy, overlay trigger)
│   └── StatsViewModel.swift    # Aggregations, filters, heatmap data
│
├── Views/
│   ├── Timer/                  # CircularProgressView, controls, subject picker
│   ├── Rank/                   # SubjectRankCard, RankUpOverlay, RankDetailView
│   ├── Stats/                  # Heatmap, session history, charts
│   ├── Subjects/               # SubjectListView, SubjectDetailView, TaskRowView
│   └── Settings/               # Duration config, integrations
│
└── Services/
    ├── StatusBarManager.swift  # NSStatusItem, live countdown in menu bar
    ├── EventKitService.swift   # Calendar event creation
    ├── HealthKitService.swift  # Mindful session logging
    └── NotificationService.swift
```

**Key patterns:**
- `@Observable` (not `ObservableObject`) for all ViewModels — Swift 5.9+ observation
- `@AppStorage` only in View structs; ViewModels use `StudyFlowSettings` static enum backed by `UserDefaults`
- `AppNavigator` captures the SwiftUI `openWindow` action at ContentView appear time, enabling the status bar to re-open the window even after it's been closed
- SwiftData lightweight migration handles new fields added to `Subject` (rank/shield data) with no manual migration needed

---

## Requirements

- macOS 26.0 (Tahoe) or later
- Xcode 26+
- Swift 6

---

## Getting Started

1. **Clone the repo**
   ```bash
   git clone https://github.com/sudo-Oliver/StudyFlow.git
   cd StudyFlow
   ```

2. **Open in Xcode**
   ```bash
   open StudyFlow.xcodeproj
   ```

3. **Configure signing**
   In Xcode → Signing & Capabilities, set your Team and Bundle Identifier.

4. **Enable capabilities** *(optional integrations)*
   - HealthKit → for mindful session logging
   - Calendars → for auto-creating calendar events
   - App Groups → `group.com.yourname.StudyFlow` (if adding a widget)

5. **Run**
   Select the `StudyFlow` scheme and press ⌘R.

---

## How the Rank System Works

Your **active rank** starts equal to your **level rank** (earned through total study hours). When you stop studying, the shield buffer absorbs the inactivity. Once the shield empties, your active rank starts losing points daily — faster the higher your tier.

Studying earns back those points at a flat rate of **20 pts per hour**, up to your level rank ceiling. You can never rank above what you've earned through accumulated hours.

This models real-world skill retention: the basics of Bronze/Silver stick naturally, while high-level expertise (Diamond, Master) requires continuous practice to maintain.

---

## Roadmap

- [ ] iCloud sync (CloudKit + SwiftData)
- [ ] macOS widget (Notification Center)
- [ ] CSV / JSON export for session history
- [ ] Streak recovery mechanic
- [ ] Multiple timer presets per subject

---

## License

MIT License — see [LICENSE](LICENSE) for details.
