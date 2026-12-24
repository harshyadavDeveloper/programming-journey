# Day 7: Navigation, go_router, and deep linking

## 60-second recap
A `Navigator` holds a stack of routes: `push` adds a screen, `pop` removes it, data goes in through the constructor and a result comes back as a Future (`pop(value)`). Named routes add a central table but use string names and untyped `arguments`, and they are awkward for deep links and web URLs. Navigator 1.0 is imperative, and Navigator 2.0 (the Router API) is declarative and URL-aware but verbose, so `go_router` (maintained by the Flutter team) wraps it: you declare URL-style routes with path parameters, and it handles parsing, redirects, and deep links. `context.go` replaces the stack to match a location, `context.push` adds a screen on top and can return a result. A deep link opens the app on a specific screen: custom schemes are unverified, while Android App Links and iOS Universal Links are verified `https` links that open the app directly, proven by a file on your domain (`assetlinks.json` or `apple-app-site-association`).

## Quick revision

| Concept | One line | Why it matters |
|---|---|---|
| `Navigator.push` / `pop` | Stack of routes, data via constructor, result via `pop(value)` | Typed and simple, good for small apps |
| `pushReplacement` / `pushAndRemoveUntil` / `popUntil` | Replace the top, clear the stack, pop back to a screen | After login, flows |
| Named routes | Route table of string names, `arguments` is `Object?` | Typos fail at runtime, weak for deep links |
| Navigator 1.0 | Imperative: you call push and pop | Struggles with URLs and the full back stack |
| Navigator 2.0 | Declarative: pages from app state, URL-aware | `RouteInformationParser` + `RouterDelegate`, verbose |
| `go_router` | Declarative router on the Router API, URL-style paths | Deep links, redirects, web, nested navigation |
| `context.go` | Replace the stack to match a location | Moving to a new section, after login, deep links |
| `context.push` | Add on top, returns a Future of the result | Drilling into a detail |
| Path parameter | `/product/:id`, read with `state.pathParameters['id']` | Ids in the URL |
| Query parameter | `?sort=price`, read with `state.uri.queryParameters` | Optional values |
| `extra` | Pass an object, but it's not in the URL | Lost on a deep link or web refresh |
| `redirect` | Returns a new location or `null` | Auth guards, watch out for loops |
| `refreshListenable` | Re-runs `redirect` when auth state changes | Login navigates away automatically |
| `ShellRoute` / `StatefulShellRoute` | Persistent UI around child routes, tabs with their own stacks | Bottom navigation |
| Custom scheme | `myapp://...`, unverified | Any app can claim it, no web fallback |
| App Link / Universal Link | Verified `https` link that opens the app directly | Falls back to the browser if the app isn't installed |

## Traps and corrections
- Your answers are solid. A few extra details help in follow-ups.
- **Q7 (common gotcha):** if you use **Play App Signing**, the SHA-256 in `assetlinks.json` must be the **app signing key** certificate shown in Play Console, not just your upload key or debug key. A mismatch is the most common reason App Links silently fail.
- **Q7:** the `apple-app-site-association` file must be served over HTTPS with no redirects and a JSON content type, and it must contain the app ID (Team ID plus bundle ID) and the allowed paths.
- **Q6:** if verification fails, the link doesn't open the app directly. It falls back to a chooser or the browser, which is a useful thing to say when asked "why isn't my link opening the app?"
- **Q1:** a nice link to Day 3: screens below the top route stay alive in the tree, so their State isn't disposed until they're popped.
- **Q5:** `push` returns a Future of the result and `go` does not. In go_router there's also `replace` and `pushReplacement` for swapping the top screen.
- Redirects: always make sure there's a path that returns `null`, otherwise you get a redirect loop.

## Experiments to run
1. Build a small go_router app with `/`, `/product/:id`, and `/login`, and navigate with both `go` and `push`. Watch how the back button behaves in each case.
2. Add a `redirect` with a fake `isLoggedIn` flag and `refreshListenable`, and confirm that toggling login navigates automatically.
3. Test a deep link in the Android emulator with `adb shell am start -a android.intent.action.VIEW -d "myapp://product/42"` (or a custom scheme set up in the manifest), and confirm it opens the right screen.

## Interview Q&A (say each in about 60 to 90 seconds)

**Q1. push/pop vs named routes.** A Navigator manages a stack of routes: `push` puts a route on top and `pop` removes it. With push/pop I build the destination directly, so data goes through the constructor and is type-checked, and the result comes back as a Future. Named routes register a map of names to builders and use `pushNamed` with `arguments`. They give a central route table, but names are strings, so typos fail at runtime, and `arguments` is an untyped `Object?`. For a small app I use push/pop, and for deep links or web I use `go_router`.

**Q2. Passing data and results.** With push/pop, data goes in through the constructor and the result comes back from `await Navigator.push<T>(...)`, with the other screen calling `Navigator.pop(context, value)`. With named routes, data goes in `arguments` and is read with `ModalRoute.of(context)!.settings.arguments`, which needs a manual cast. If the user leaves with the back button, the result is null, so treat it as nullable, and check `context.mounted` after the `await`.

**Q3. Navigator 1.0 vs 2.0.** 1.0 is imperative: you call push and pop and the Navigator manages the stack, which is simple but weak for web URLs, deep links, and full back-stack control. 2.0, the Router API, is declarative: the pages are derived from app state, with a `RouteInformationParser` turning URLs into state and a `RouterDelegate` turning state into pages. It's powerful but verbose, which is why `go_router` exists: it handles the parser, delegate, redirects, and deep links.

**Q4. go_router basics.** `go_router` is a declarative routing package from the Flutter team, built on the Router API. I create a `GoRouter` with an initial location and a list of `GoRoute`s, each with a path and a builder. A path parameter uses a colon (`/product/:id`) and is read with `state.pathParameters['id']`. Nested routes use child paths without a leading slash. I plug it in with `MaterialApp.router(routerConfig: router)`.

**Q5. go vs push.** `context.go` means "take me to this location": it rebuilds the stack to match the path, so if the route is nested under `/`, the stack becomes Home then Product. I use it for moving between sections, after login, or for deep links. `context.push` adds the screen on top of the current stack and returns a Future with the result, so I use it for drill-in screens I expect to come back from. `go` can't return a result.

**Q6. Deep linking.** A deep link opens the app on a specific screen, like `https://shop.com/product/42` opening product 42. A custom URL scheme (`myapp://...`) is easy but unverified, so any app can claim it, and there's no web fallback. Android App Links and iOS Universal Links are verified `https` links: the OS checks a file on the domain (`assetlinks.json` or `apple-app-site-association`), they open the app directly, and if the app isn't installed they open in the browser. In Flutter the OS passes the URL to the app and `go_router` matches it to a route. Deferred deep links (install first, then land on the screen) need a service like Branch.

**Q7. Setting up verified links.** For Android App Links: an intent filter with `autoVerify` for the `https` scheme and my host, plus an `assetlinks.json` at `/.well-known/` with the package name and the signing certificate's SHA-256. For iOS Universal Links: the Associated Domains capability with `applinks:mydomain.com`, plus an `apple-app-site-association` file at `/.well-known/` with the Team ID, bundle ID, and allowed paths. Both files are served over HTTPS without redirects. The usual gotcha is a signing key mismatch (debug vs release, or Play App Signing), so I test with release-signed builds using adb or simctl.

## Bonus (to be added when you answer B1 to B4)
B1 route guards with `redirect` and `refreshListenable`, B2 ids vs `extra`, B3 `ShellRoute` / `StatefulShellRoute`, B4 cold start vs warm start and testing links.

## Recall plan (out loud, cover the page)
Tomorrow, in 3 days, in a week:
1. `Navigator` push/pop vs named routes vs `go_router`.
2. `go` vs `push` in `go_router`.
3. The three kinds of deep links, and the setup for verified ones.
4. How does a `redirect` protect a route?
5. (Day 6) Future vs Stream builders, and why not create the Future in `build`?