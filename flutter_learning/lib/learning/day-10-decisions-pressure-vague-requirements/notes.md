# Day 10: Your interview stories

Every answer below is built only from what you told me. Parts in [square brackets] are things to **confirm or fill in with the truth** before you use the story. Say each one out loud (about 90 seconds) until it sounds like you.

## Your story bank at a glance

| Story                                                       | Answers these questions                                        |
| ----------------------------------------------------------- | -------------------------------------------------------------- |
| 1. First release deadline (scope negotiation)               | Decision under pressure, tight deadline, ship fast vs properly |
| 2. Building the Android app from scratch                    | Vague requirements, ownership                                  |
| 3. Offline caching for low-network users                    | Initiative, problem solving, a technical decision              |
| 4. Hive vs Isar                                             | Disagreement, tradeoffs                                        |
| 5. The misread requirement                                  | A mistake, accountability                                      |
| 6. `pushit` and teaching Git                                | Improving a process, leadership, mentoring                     |
| 7. Solo Flutter developer on government apps (CM dashboard) | High stakes, working alone, deployments                        |
| 8. Bloc with Clean Architecture on Salcete Pharma           | Architecture, state management, testing, scaling               |

## Story 1: Decision under pressure (the first release)

In my first months at Bizzmirth, the client wanted the first version of the app on the Play Store within the week, with whatever progress we had, while my reporting manager wanted the franchise module finished first. I was the only developer building the app, so it was on me to say what was realistic. Instead of just saying it couldn't be done, I laid out two honest options: finish everything properly, which needed testing time we didn't have, or go faster by skipping testing and some skippable things, with the risks that brings. Then I proposed a middle path: the most important features get full testing, and the lower-priority ones ship without extra testing and get worked on right after the app goes live. She agreed. [Result: did you release within the week, and how did it go after launch?] What I took from it is to bring options and tradeoffs early, instead of just a yes or a no.

**Likely cross-questions:** What was in the "most important" group, and how did you decide? What did you skip, and did anything break? How did your manager react? What would you do differently?

## Story 2: Vague requirement (building the app from scratch)

On my first day at Bizzmirth I was told there was no Android app yet and the requirement was big, so I had to build it from scratch. I started by sitting down with my manager to gather what it needed: browsing holiday packages with itineraries, duration, and price, and separate dashboards for each user type, like customer and franchise, with profile, payouts, and referrals. I broke it into modules per user type and built each one's screens and models separately. I also asked my seniors and project manager to review my code on GitHub before every release to the Play Store. One early mistake (Story 5) taught me to confirm each module's requirement with a senior or manager before I start.

**Likely cross-questions:** How did you turn a vague brief into a plan? What did you ask your manager? How did you handle things that changed? [Prepare two or three real questions you asked in that first conversation.]

## Story 3: Offline caching (initiative)

A client complaint was that the web version was very slow in low-network areas and had no offline access to packages. I recognised it straight away and proposed caching: when the user has good connectivity the app downloads the package data to the device, and when the network is weak or missing it shows the data from the device. I used Isar for local storage. The result was that users in remote areas can open the packages they selected offline, and server calls dropped by roughly 30% (my estimate). [If asked how you measured it, say exactly what's true, for example from network logs or by comparison.]

**If asked what you'd improve:** a cache expiry and refresh strategy, and a sync approach for data that changes. _(Say this only as "what I'd do next", not as something you built.)_

**Likely cross-questions:** How did you decide what to cache? How do you keep cached data fresh? What happens when the cache and server disagree? Why Isar?

## Story 4: Disagreement (Hive vs Isar)

When we had to choose a local database, a senior preferred Hive and I preferred Isar. I didn't want to just push my choice, so I explained why I thought Isar suited our situation: full indexed search, a visual inspector that lets us see and clear the stored data while debugging, and compact, efficient transactions. [Outcome: did he agree, and did you go with Isar?] I wasn't trying to win. I wanted the option that fit our circumstances, and I'd have gone with his if the reasoning hadn't held. Next time I'd back the argument with a small benchmark on our real data, and I'd check the library's maintenance status before committing.

**Likely cross-questions:** What were his reasons for Hive? What evidence did you have? What if he'd insisted? What would you check today? _(Community forks say the original Isar is no longer maintained, so verify its status yourself and know what you'd consider instead, such as Drift.)_

## Story 5: A mistake (the misread requirement)

Early at Bizzmirth I started the customer module without properly confirming the requirement. About 50 to 60% in, my manager reviewed the code and said the business logic was wrong: I had understood it as a customer but implemented franchise behaviour. I took accountability immediately. I moved my work to a separate branch and rolled main back, hoping to reuse some of the code, and I did manage to reuse parts of it, but it still cost about three days. Since then I always clarify the requirement with my senior or manager before I start a module.

**Likely cross-questions:** Why didn't you catch it earlier? How exactly do you confirm requirements now? [Suggestion, only say it if true: summarise your understanding back to them before starting.]

## Story 6: Improving a process and teaching Git (leadership)

When I joined Bizzmirth, the team used only the basics: add, commit, push. I learned Git properly on my own, and taught the seniors and team branching, merging, tags, and releases. For quality, I started running `dart format`, `flutter analyze`, and `flutter test` by hand before each push, then wrote a bash function called `pushit` that runs all three and pushes only if every step passes. [Effect: fewer broken commits? faster reviews? say what's true.] Next I'd make the checks mandatory with CI, for example GitHub Actions and branch protection, so it doesn't depend on each person using the script.

**Likely cross-questions:** How do you enforce it for the whole team? What did the checks catch? How did the seniors react to being taught?

## Story 7: Solo Flutter developer on government apps (high stakes)

At Goa Electronics I was the solo Flutter developer on several government projects, plus a Java XML Android project. The main one was the CM dashboard used by the Chief Minister of Goa, built in Flutter for web, Android, iOS, and Windows from one codebase. I maintained the apps, integrated new changes, and deployed two apps to the Play Store and one to the App Store. [Add one real moment: a deadline, a demo, or a problem you handled.]

**Likely cross-questions:** How did you handle one codebase across four platforms? What platform-specific issues came up? How did you manage multiple projects alone?

## Story 8: Bloc with Clean Architecture (Salcete Pharma)

On Salcete Pharma, an app for a medical chain in Goa where users upload prescriptions, get medicine reminders and refill alerts, and find nearby stores on a map, I used Bloc with Clean Architecture. The code is split into three layers: presentation, domain, and data, organised feature-first, so each feature, like auth, has its own folder with the three layers inside it. [Say your real reason for choosing Bloc there.] The benefit is that business logic lives in the domain layer and in the Blocs, away from the UI and from the data sources, so it's easy to test and I can change an API or a database without touching the screens.

**Likely cross-questions:**

- _What goes in each layer?_ Presentation: widgets and Blocs. Domain: entities, use cases, and repository interfaces. Data: models, data sources, and repository implementations.
- _What is the dependency rule?_ Dependencies point inward: the domain layer depends on nothing else.
- _Bloc vs Cubit, and why?_ [Say what you used and why.]
- _How did you test it?_ [Say what's true.]
- _What's the downside?_ More boilerplate, and mapping between data models and domain entities.

## Short answers

**Ship fast vs do it properly.** It depends on how costly a mistake is and how reversible it is. For critical flows I take the time to test. For lower-priority things I can ship faster, as long as we agree to revisit them. At Bizzmirth's first release we tested the most important features fully, released the lower-priority ones without extra testing, and worked on them after launch. The key is making the tradeoff explicit with the manager and recording what was skipped.

**Tight deadline with too much work.** I'm honest early about what's realistic, prioritise by importance, and agree the scope with the manager instead of silently cutting quality (Story 1).

**Mentoring and code review.** I haven't formally led a team yet, but I've helped: I taught the team Git, I take part in code reviews and PR comments, and I asked my seniors to review my code. With juniors I'd explain the why behind a comment, not just the fix.

## Honest gap answers

**"Tell me about a production incident."** [If you don't have one, say so.] "I haven't had a major production outage. The closest was the misread requirement, which I caught in review before release. If a release broke something, I'd stop or roll back the rollout first because it's the fastest reversible step, tell support and the product owner what happened and when it'd be fixed, then fix it properly and add a test so it doesn't recur."

**"Why did you leave your first job?"** "That role didn't work out, but it's where I discovered Flutter. I spent the following weeks going deep on it, which led to my next role." Keep it short and don't blame anyone.

**"Why did you leave Goa Electronics?"** "I'd grown as far as I could in the Flutter work there, and I wanted to own a product end to end." (Say this instead of "the work was repetitive.")

**"Why Provider, http, and Isar?"** "I chose Provider and http because I knew them well and could ship quickly, and for this app that was enough. I understood the tradeoffs: Provider is simple but gives less structure than Bloc, and Dio adds interceptors, cancellation, and timeouts I didn't need at first. I chose Isar for its inspector and search. If I rebuilt it today I'd consider Riverpod or Bloc for structure and testing, Dio once I needed auth interceptors, and I'd check the local database's maintenance status."

## If asked: "How did you measure the 30%?"

Pick the version that is **true** and say it plainly. Never present an estimate as a benchmark.

**Version A (you compared real request counts):** "I compared the number of API calls for the same flows before and after, from [the network logs, DevTools, or backend logs], and it came to roughly 30% fewer."

**Version B (it was an estimate):** "It's an estimate, not a formal benchmark. Before caching, opening the package list and package details called the API every time. After caching, those screens are served from the local database when the data is fresh, so I estimated roughly 30% fewer calls. If I did it again, I'd log request counts before and after so I'd have a real number."

**How you'd measure it properly (good to add either way):** count requests for the same user flow before and after using the DevTools network tab, a proxy tool, or backend logs, and also measure time-to-content on a throttled network.

## If asked: "Why Isar, and what about its maintenance?"

**What I found:** the original `isar` package (3.1.0) is described by several community packages as abandoned: it predates Dart 3 and no longer builds with current SDKs and analyzers. The same sources describe community forks (`isar_community` and `isar_db`) that keep the same API and continue maintenance. These are third-party descriptions rather than an official statement, so check the packages' pages yourself before quoting details.

**What to say (honest and senior):**
"I chose Isar for its indexed queries, speed, and the inspector, which lets me view and clear the stored data while debugging. I'm aware the original package is no longer maintained and doesn't build on the newest toolchains, and that community forks like `isar_community` continue it. For a long-lived production app I'd weigh moving to a maintained fork or to an actively maintained alternative like Drift, which is SQL-based. It depends on how much we rely on the Isar API and how costly a migration would be."

**To do before interviews:** open your app's `pubspec.yaml` and check which Isar package and version you use, and run `flutter pub outdated`, so you can say exactly what your app depends on.

## To confirm before using these

1. Story 1: did the release happen within the week, and what happened afterward?
2. Story 4: did your senior agree, and did you go with Isar?
3. Story 3: how you estimated the roughly 30% drop.
4. Story 6: the effect of `pushit`, and whether the team used it or CI exists.
5. Salcete Pharma (Story 8): your real reason for choosing Bloc, whether you used Bloc or Cubit, and how you tested it.

## Recall plan (out loud, cover the page)

1. Say each of Stories 1, 3, 5, and 6 in 90 seconds.
2. For each, answer: "What was your exact role? What alternatives did you consider? What would you change?"
3. (Mock 1 review) The pipeline: build, layout, paint, composite, raster, and the threads.
