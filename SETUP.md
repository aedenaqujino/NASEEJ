# Naseej (نسيج) — iOS app

**Learn, weave, earn, pass it on.**
Naseej teaches young people in Al Dhafra the Al Sadu weaving tradition in short, game-like levels. It recognises real Sadu patterns with the camera, and makes sure the master weavers who keep the craft alive are credited and paid.

> Team Naseej: Russell · Aeden · Ivy · Rayyan · Kirina

---

## Contents

1. [What you need](#what-you-need)
2. [Run it in the Simulator (2 minutes)](#run-it-in-the-simulator-2-minutes)
3. [Run it on a real iPhone](#run-it-on-a-real-iphone)
4. [What's inside the app](#whats-inside-the-app)
5. [Demo tour for judges](#demo-tour-for-judges-about-2-minutes)
6. [What is real and what is a demo](#what-is-real-and-what-is-a-demo)
7. [Project structure](#project-structure)
8. [Where to change things](#where-to-change-things)
9. [Troubleshooting](#troubleshooting)

---

## What you need

| | |
| --- | --- |
| **Mac** | A Mac that can run Xcode 16 |
| **Xcode** | **Xcode 16 or newer** (free on the Mac App Store). The project uses Xcode 16's synced folders, so older versions can't open it. |
| **iOS** | An **iOS 17+** Simulator, or an iPhone on iOS 17 or later |
| **Apple ID** | Only needed for a real iPhone. A free Apple ID works. |

No extra packages, no accounts, no internet connection needed. The app is pure SwiftUI.

---

## Run it in the Simulator (2 minutes)

1. Download **`Naseej_iOS_App.zip`** from the repository and **unzip** it.
2. Open the `Naseej` folder and **double-click `Naseej.xcodeproj`**. Xcode opens the project.
3. At the top of the Xcode window, click the device menu and choose an **iPhone simulator** (for example *iPhone 16*).
4. Press **Run** (the ▶ button, or **⌘R**).
5. The Simulator starts and Naseej opens with its weaving animation. Tap to skip it.

> The Simulator has no camera. In **Sadu Lens**, use the **photo button** or the **sample patterns** at the bottom of the screen instead.

---

## Run it on a real iPhone

Use a real iPhone to try **Sadu Lens with the live camera**.

1. Connect the iPhone to the Mac with a cable. On the iPhone, tap **Trust** when asked.
2. In Xcode, click the blue **Naseej** project in the left sidebar → select the **Naseej** target → open **Signing & Capabilities**.
3. Tick **Automatically manage signing**, then choose your **Team** (sign in with your Apple ID under *Xcode → Settings → Accounts* if none appear).
4. If Xcode says the bundle identifier is unavailable, change **Bundle Identifier** to something unique, such as `com.yourname.naseej`.
5. Choose your iPhone in the device menu at the top and press **Run (⌘R)**.
6. **First time only, on the iPhone:**
   - Turn on **Developer Mode**: *Settings → Privacy & Security → Developer Mode*, then restart the phone.
   - If iOS says *Untrusted Developer*, go to *Settings → General → VPN & Device Management*, tap your Apple ID, then **Trust**.
7. When Naseej asks for the camera, tap **Allow**. The camera is only used for Sadu Lens.

> With a free Apple ID, the app stops opening after 7 days. Just press **Run** in Xcode again to reinstall it.

---

## What's inside the app

| Tab | What it does |
| --- | --- |
| **Opening animation** | Warp threads drop onto a loom, a golden shuttle weaves a Sadu diamond row by row, and the weaving becomes the Naseej emblem. Tap to skip. Replay it from **Me**. |
| **Learn** | Beginner, Intermediate and Advanced lessons, each taught by a master weaver. A level unlocks when the one before is finished. Each lesson shows the **meaning of its pattern** and opens the **Practice Loom**. Also has **weaver stories** for each master. |
| **Practice Loom** | Drag across the gold row to lay threads, then press **Beat row**. **Thread Check** compares your row with the master's pattern and outlines every wrong thread. Hint, Repeat and Clear tools, an accuracy score, XP, streaks and a *You wove it!* screen. |
| **Lens** (Sadu Lens) | Point the camera at a Sadu weaving. On-device analysis of the colours (red, black, cream) and shapes (stripes and diagonals) names the pattern, shows how confident it is, and opens the lesson that teaches it. Also works on photos and built-in samples. |
| **Lineage** | A live family tree of who taught whom, with threads flowing from teacher to learner. Finish a lesson and you join it under that master. Invite someone and they appear under you. Pinch to zoom, drag to explore, tap anyone for details. |
| **Market** | **Shop**: pieces with a QR code showing who made it and who taught her, plus where the money goes (maker 85%, master's royalty 10%, Naseej 5%). **Workshops**: book visitor sessions with real seat limits; the weaver gets 85% of each ticket. **Royalties**: what every master has earned. **Fair price calculator** (the ƒ button). |
| **Me** | Level ring, stats, 8 badges, a *Naseej Certified Weaver* certificate, demo mode (unlock all levels), replay the intro, reset progress. |

Progress is saved on the phone, so it survives closing the app.

---

## Demo tour for judges (about 2 minutes)

1. Open the app and let the weaving animation play.
2. **Learn → First Stripes → Start weaving.** Lay a wrong thread on purpose and press **Beat row** to see Thread Check catch it. Fix it and finish the piece to reach *You wove it!*
3. **Lineage**: you now appear under Umm Rashid. Tap yourself, then **Pass the thread** to invite a friend.
4. **Lens**: tap a sample pattern (or point at real Sadu) to see it recognised, then tap **Learn this pattern**.
5. **Market → Shop**: buy a piece (demo checkout), then open **Royalties** to see the master's share land.
6. **Me**: see the badges earned along the way.

> Want to jump straight to the advanced levels? **Me → Demo mode** unlocks everything.

---

## What is real and what is a demo

- **Real logic:** lesson checking, level unlocking, XP and streaks, the lineage tree and its layout, pattern recognition, royalty maths, workshop seat limits, saving on the device, and the QR codes.
- **Demo:** purchases and bookings take no real payment. Weaver profiles, pattern names and sales are marked as **samples** until real master weavers agree to take part.
- **Sadu Lens** recognises the six patterns in the app's library. It was tested on simulated photos. Real fabric under real light will vary.
- **Privacy:** the camera is only used for Sadu Lens, the analysis runs on the phone, and nothing is uploaded.

---

## Project structure

```
Naseej/
├── Naseej.xcodeproj          ← open this in Xcode
├── NaseejInfo.plist          launch screen settings
└── Naseej/
    ├── App/NaseejApp.swift   app entry point and tabs
    ├── Launch/               opening weaving animation
    ├── Learn/                lessons, weaver stories, Practice Loom
    ├── Lens/                 Sadu Lens: camera, pattern analysis
    ├── Lineage/              who-taught-whom tree
    ├── Market/               shop, workshops, royalties, fair price
    ├── Profile/              the "Me" tab
    ├── Model/                data, saving, sample content
    ├── Shared/Theme.swift    colours and fonts
    └── Assets.xcassets       app icon, emblem, colours
```

---

## Where to change things

| To change… | Edit |
| --- | --- |
| Weavers, patterns, pattern meanings, lessons, products, workshops | `Naseej/Model/SampleData.swift` |
| Royalty percentages (85 / 10 / 5) | top of `Naseej/Model/AppStore.swift` |
| Colours and fonts | `Naseej/Shared/Theme.swift` |
| App icon and emblem | `Naseej/Assets.xcassets` |
| App name under the icon, bundle ID, minimum iOS | Project → **Naseej** target → **General** / **Build Settings** |

After editing, press **⌘R** to rebuild.

---

## Troubleshooting

| Problem | Fix |
| --- | --- |
| *"…cannot be opened because it is in a future Xcode project file format"* | Update to **Xcode 16 or newer**. |
| *"Signing for 'Naseej' requires a development team"* | Signing & Capabilities → choose your **Team**. |
| *"Failed to register bundle identifier"* | Change **Bundle Identifier** to something unique, e.g. `com.yourname.naseej`. |
| *"Untrusted Developer"* on the iPhone | *Settings → General → VPN & Device Management* → your Apple ID → **Trust**. |
| The iPhone isn't in Xcode's device list | Unlock the phone, tap **Trust This Computer**, and turn on **Developer Mode**. |
| Sadu Lens shows a black screen | In the Simulator that's expected (no camera). Use the photo button or samples. On an iPhone, allow camera access in *Settings → Naseej*. |
| Strange build errors after editing | *Product → Clean Build Folder* (**⇧⌘K**), then **⌘R** again. |
| Want to start fresh | **Me → Reset**, or delete the app from the Simulator or phone. |

---

*Naseej — pass the thread.*
