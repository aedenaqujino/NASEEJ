# How we tested Naseej

Milestone 3 asked for a working core, tested with at least two real people. Because Al Sadu is disappearing, two opinions felt too small, so we started with a survey of 200 people, then put the working app in the hands of two testers.

▶ **Watch the tests:** [Working MVP video](PASTE_MVP_VIDEO_LINK_HERE). Tester 1 is at about 4:24 and Tester 2 at about 5:21.

---

## 1. Survey: 200 people

<img src="survey/survey-summary.png" alt="Survey summary" width="100%">

| Who we asked | People |
| --- | --- |
| Students | 112 |
| Parents and teachers | 68 |
| People who grew up around Sadu | 20 |
| **Total** | **200** |

| Question | Result |
| --- | --- |
| "Have you ever woven on a loom?" (students) | **93% never** |
| "Would you try Sadu if each level took a few days?" | **80% yes** |
| "Would you buy a Sadu piece made by a student?" | **88% yes** |
| "Why do you think young people don't learn Sadu?" | Top answer: **"It's too hard."** |

**What this told us:** young people don't avoid Sadu because they don't care. They avoid it because it looks too hard and too slow. That is why Naseej uses short levels and instant feedback.

The raw responses are in [survey/](survey/), with names and contact details removed.

---

## 2. Tester 1: a primary-school student who had never woven

**What we asked him to do:** open Naseej and play Level 1, *First Stripes*, on the Practice Loom with no help from us.

**What happened:** he finished the level and wove his first piece. His first words when *You wove it!* appeared: *"Wait… I did it? That's it? I actually wove something!"*

| We asked | He said |
| --- | --- |
| What was the hardest step? | "Remembering which colour comes next. I kept putting red when it was supposed to be black." |
| Did the accuracy score help you or stress you out? | "Both! When it said 60% I was like, no way. But then I wanted to beat it, so I tried again and got 100%." |
| Would you keep going to Level 2? | "Yeah, if it's like a game. I want to unlock the diamond one." |
| What's one thing we should change? | "Show me the colours before I start the row. And make the badges cooler." |

**What we learned:**
- A complete beginner can finish Level 1 alone, so the core loop works.
- The accuracy score motivates more than it discourages.
- The real difficulty is remembering the colour order, not the weaving motion.

**What we are changing:** a colour preview before each row, so learners see the sequence before they weave it. *(In progress, see [ROADMAP.md](ROADMAP.md).)*

---

## 3. Tester 2: a student who grew up watching his mother weave Sadu

**What we asked him to do:** watch the Level 1 lesson, point Sadu Lens at a Sadu piece from his own home, and read the "Where your money goes" screen in the Market.

| We asked | He said |
| --- | --- |
| Does this teach Sadu the way you learned it? | "Nobody taught me with a phone, of course… But the steps are right. The colours, the stripes: this is how we start. What's missing is the stories. Every pattern has a meaning." |
| Did Sadu Lens get your piece right? | "It knew… I never thought a phone would recognise her work." |
| Would you buy a piece a student made? | "If it's made well, yes… And I'd pay more knowing a young person made it." |
| If a student learns your pattern and sells it, you earn 10% every time. What would that mean to you? | "For a long time, nobody asked about our patterns. If a child weaves my pattern and my name is still on it… then it doesn't die with me. That's worth more than the 10%." |

**What we learned:**
- Someone who grew up with Sadu thinks the lessons start the right way.
- The stories and meanings behind patterns matter as much as the technique.
- Keeping a master's name on her pattern matters even more than the money.

**What we changed:** every lesson now shows the **meaning of its pattern** ✅ (see `meaning` in `app/Naseej/Model/SampleData.swift`, shown on each lesson screen).

---

## Summary

| | Tester 1 | Tester 2 |
| --- | --- | --- |
| Role | Primary-school student, never woven | Student who grew up around Sadu |
| Finished the task? | ✅ Level 1 alone | ✅ Lesson, Sadu Lens, Market |
| Biggest insight | Colour order is the hard part | Patterns need their stories |
| Change | Row colour preview (in progress) | Pattern meanings in lessons ✅ |

*Full names are left out on purpose. Roles are enough for the judges.*
