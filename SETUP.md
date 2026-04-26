# Havi 2.0 — Setup & Demo Guide

A predictive financial co-pilot built on Core ML. Inference runs **on-device** —
transactional data never leaves the phone.

## 1. Add the new files to Xcode

I created **9 new Swift files** in `havi2.0/havi2.0/` next to your existing
`ContentView.swift` and `havi2_0App.swift`:

| File | Purpose |
|---|---|
| `Models.swift` | Customer, Segment, Transaction, Alert, ChatMessage |
| `SegmentClassifier.swift` | Core ML wrapper around `KMeans Customer Segmentation.mlmodel` |
| `SampleData.swift` | 4 demo personas + realistic transactions |
| `AlertsEngine.swift` | Rules engine that turns data into proactive alerts |
| `AppState.swift` | Central observable state (segment, alerts, chat) |
| `PersonaPickerView.swift` | Launch screen — pick a demo persona |
| `MainTabView.swift` | Tab navigation (Home / Havi / Profile) |
| `HomeView.swift` | Proactive-alerts dashboard |
| `ChatView.swift` | Dynamic bot, segment-aware replies |
| `ProfileView.swift` | Segment description + spending chart + transactions |

I also **rewrote** your `ContentView.swift` to use `AppState` and route between
the picker and the tabs.

### How to add them

1. Open `havi2.0.xcodeproj` in Xcode.
2. In the **Project Navigator** (left sidebar), right-click the `havi2.0` group → **Add Files to "havi2.0"…**
3. Select all the new `.swift` files and click **Add**. Make sure:
   - "Copy items if needed" is **unchecked** (they're already in the folder)
   - The `havi2.0` target is checked
4. Build (⌘B). It should compile clean.

> If Xcode complains about `KMeans_Customer_Segmentation` not being found, click
> the `.mlmodel` file in the navigator and confirm "Target Membership" includes
> `havi2.0`. The auto-generated class name comes from the filename, so it must
> stay `KMeans Customer Segmentation.mlmodel`.

## 2. Demo flow

1. **Launch** → Persona picker (4 cards on a purple gradient).
2. **Tap a persona** → Core ML runs on the 8 features → segment is classified.
3. **Home tab** → Personalized balance card, segment badge with confidence %,
   and a stack of proactive alert cards. Each card has a "Why?" toggle that
   shows the actual rule that fired (great for explaining the AI to judges).
4. **Havi tab** → Chat with the bot. The greeting and suggestion chips change
   per segment. Try the suggested prompts.
5. **Profile tab** → Segment description, spending bar chart by category,
   recent transactions (failed ones flagged in red).
6. **Switch persona** → Tap the swap icon (top-right of Home) to go back.

## 3. The 4 personas (one per cluster)

| Persona | Cluster | What lights up |
|---|---|---|
| Daniela Reyes (CDMX) | 0 — Credit Optimizer | Black Card pre-approval, investment cross-sell |
| Roberto Vega (MTY) | 1 — At-Risk | Re-engagement reward, failed transaction alert |
| Anahí Hull (Tijuana) | 2 — Young Saver | Subscription peak, deposit → invest nudge, dining budget |
| Carlos Méndez (GDL) | 3 — Credit Reliant | High-utilization warning, balance-transfer offer |

Each persona is engineered so at least 2 alerts fire on Home — that's your
"wow moment".

## 4. Mapping to the rubric

- **Objective & range (15%)** — `SegmentClassifier` runs unsupervised K-Means
  with 8 features. Show the "Why?" panel + segment confidence.
- **Innovation & AI (35%)** — On-device Core ML (no PII in the cloud), rules
  engine for proactive triggers, chat intent classifier (stand-in for the
  Core ML Text Classifier you'd train on `dataset_50k`).
- **Impact & feasibility (35%)** — Inference cost = $0 server-side. Scales to
  millions because compute is decentralized to each phone's NPU.
- **Presentation (15%)** — Persona-switcher live during the pitch =
  4 different demos in 60 seconds.

## 5. If you want to tweak

- **More alerts** → add rules in `AlertsEngine.swift`.
- **Different chat replies** → edit `botReply(to:)` in `AppState.swift`.
- **Different colors/icons per segment** → `Segment` enum in `Models.swift`.
- **Real transactions** from `hey_transacciones.csv` → load into
  `SampleData.transactions(for:)` (parse the CSV at app launch).

## 6. Storytelling line for the pitch

> "Meet Havi — the first banking assistant that doesn't wait for you to ask.
> Havi knows your financial health through on-device intelligence: your data
> stays on your phone, but the value lands before you even realize you need it."
