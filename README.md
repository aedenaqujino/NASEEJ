<p align="center">
  <img src="media/logo.png" alt="Naseej logo" width="180">
</p>

<h1 align="center">Naseej (نسيج)</h1>
<p align="center"><b>Learn, weave, earn, pass it on.</b><br>
An iPhone app that teaches young people in Al Dhafra the Al Sadu weaving tradition, and pays the master weavers who keep it alive.</p>

<p align="center">
  <a href="https://youtu.be/jpwhToEXu_s"><b>▶ Watch the Milestone 3 video</b></a> &nbsp;·&nbsp;
  <a href="https://youtu.be/4-MT14axMzA"><b>▶ Watch the pitch</b></a> &nbsp;·&nbsp;
  <a href="app/README.md"><b>Run the app</b></a> &nbsp;·&nbsp;
  <a href="docs/TESTING.md"><b>How we tested it</b></a>
</p>

<p align="center">
  <a href="https://youtu.be/jpwhToEXu_s"><img src="https://img.youtube.com/vi/jpwhToEXu_s/hqdefault.jpg" alt="Milestone 3: working core, tested with real people" width="49%"></a>
  <a href="https://youtu.be/4-MT14axMzA"><img src="https://img.youtube.com/vi/4-MT14axMzA/hqdefault.jpg" alt="Naseej pitch video" width="49%"></a>
  <br><sub><b>Left:</b> Milestone 3, our working app tested with real people &nbsp;·&nbsp; <b>Right:</b> the pitch</sub>
</p>

<p align="center">
  <img src="media/screens-hero.png" alt="Naseej app screens: Learn, Practice Loom, Sadu Lens, Lineage, Market" width="100%">
</p>

---

## The problem

Al Sadu, the Bedouin weaving of the UAE, survives only when it is passed from hand to hand, and young people are not picking it up. When UNESCO listed Al Sadu for urgent safeguarding in 2011, only **150 to 200 weavers** were left in the country, nearly all aged **50 to 70**.

We surveyed **200 people** around us. **93%** of the students had never touched a loom, and the most common reason young people gave was: **"It's too hard."**
→ Full results in [docs/TESTING.md](docs/TESTING.md).

## Who it is for

Everyone who calls **Al Dhafra** home, from the master weavers who hold the skill to the students who have never woven.

## What we built

Naseej turns Sadu into one loop: **Learn → Weave → Earn → Pass it on.**

| | Feature | What it does |
| --- | --- | --- |
| 📚 | **Learn** | Short levels, each taught by a master weaver. Level 1 is *First Stripes*. Every lesson explains what its pattern means. |
| 🧵 | **Practice Loom** | Weave row by row on the phone. *Thread Check* outlines every wrong thread and gives you an accuracy score. |
| 📷 | **Sadu Lens** | Point the camera at real Sadu. It names the pattern and opens the lesson that teaches it. Runs on the phone. |
| 💰 | **Market** | Works out a fair price from your hours and shows where the money goes: **85%** to the maker, **10%** royalty to the master whose pattern was used, **5%** to Naseej. |
| 🌳 | **Lineage** | A live family tree of who taught whom. Invite someone you taught and they join your thread. |

<p align="center">
  <img src="media/demo-practice-loom.gif" alt="Practice Loom demo" height="420">
  &nbsp;&nbsp;
  <img src="media/demo-sadu-lens.gif" alt="Sadu Lens scanning a real Sadu piece" height="420">
</p>
<p align="center"><sub>Clips from our demo video: weaving a row on the Practice Loom, and Sadu Lens scanning a real piece.</sub></p>

## Try it

You need a Mac with **Xcode 16+** and an **iOS 17+** simulator or iPhone.

1. Download this repository (**Code → Download ZIP**) or the latest **[Release](../../releases)**.
2. Open **`app/Naseej.xcodeproj`** in Xcode.
3. Pick an iPhone simulator and press **Run (⌘R)**.

Full setup, including running on a real iPhone, a 2-minute demo tour for judges and troubleshooting, is in **[app/README.md](app/README.md)**.

## How real people tested it

| Who | What happened | What we changed |
| --- | --- | --- |
| **Tester 1:** a primary-school student who had never woven | Finished Level 1 with no help. The hardest part was remembering which colour comes next. The accuracy score stressed him at 60%, then pushed him to retry and reach 100%. | Showing each row's colours before you start *(in progress, see [Roadmap](docs/ROADMAP.md))* |
| **Tester 2:** a student who grew up watching his mother weave Sadu | Said the steps are right but the stories behind the patterns were missing. Sadu Lens recognised his family's piece. Would pay more for a piece a young person made. | Added the **meaning of each pattern** to its lesson ✅ |

Details in **[docs/TESTING.md](docs/TESTING.md)**.

## What is real and what is a demo

- **Working today:** lessons and level unlocking, the Practice Loom with Thread Check and accuracy scoring, Sadu Lens pattern recognition, fair-price and royalty maths, workshop seat limits, the Lineage tree, saving progress on the phone.
- **Demo for now:** checkout takes no real payment. Master weaver profiles and pattern names are **samples** until real masters from Al Dhafra agree to take part.

What comes next: [docs/ROADMAP.md](docs/ROADMAP.md).

## Repository map

```
naseej/
├── README.md              ← you are here
├── app/                   ← the Xcode project (SwiftUI, iOS 17+)
│   └── README.md          ← how to run it, demo tour, troubleshooting
├── docs/
│   ├── TESTING.md         ← survey + two testers + what we changed
│   ├── ROADMAP.md         ← what's next
│   └── survey/            ← survey summary and evidence
└── media/                 ← logo, app screens, demo GIFs
```

## Team Naseej

**Russell · Aeden · Ivy · Rayyan · Kirina**
The Philippine School – Abu Dhabi

<p align="center"><i>Naseej — pass the thread.</i></p>
