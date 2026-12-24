/*
========================================================
   FLUTTER — DAY 07: NAVIGATION
   (Navigator.push/pop, NAMED ROUTES, go_router,
    DEEP LINKING)
========================================================

Rules:
- Answer from memory, without looking at the lesson.
- Each answer is 2 to 4 sentences, in your own words.
- If you blank, write "blank". That tells me what to re-teach.
- Lead with the answer in your first sentence.
- After checking, mark each answer: solid / shaky / missed.
- Q1 to Q7 are the core set (about 40 minutes).
- The BONUS questions are optional. Answer as many as you like.

Most asked in interviews: Q1, Q5, Q6.

========================================================
STEP 0. QUICK RECALL (optional, one line each)
========================================================

a) (Day 5) Why does a ListView in a Column fail, and what are the
   fixes?
b) (Day 6) Why must you not create the Future inside build?

Your answers:


========================================================
Q1. Navigator.push/pop VS NAMED ROUTES (MOST ASKED)
========================================================

"How do Navigator.push/pop and named routes work, and what are
the tradeoffs between them?"

Your answer:
Navigator manages a stack of routes. Navigator.push places a new route, which wraps a widget, on top, and pop removes the top one, exactly like a stack. The screen on 
top is the visible one.

With push/pop, you build the destination widget directly: Navigator.push(context, MaterialPageRoute(builder: (_) => DetailScreen(id: 5))). Data goes in through the 
constructor, so it is type-checked at compile time. A result comes back as a Future: final result = await Navigator.push(...), and the other screen calls 
Navigator.pop(context, value).

With named routes, you register a map of names to builders, for example '/detail', and navigate with Navigator.pushNamed(context, '/detail', arguments: 5). The 
benefits are a central route table, no need to import the screen at every call site, and a single place for logic like auth guards via onGenerateRoute. The downsides 
are that names are strings, so a typo fails at runtime, and arguments is an untyped Object? that you must cast, so it's easy to get wrong.

So the tradeoff is type safety and simplicity with push/pop against centralisation with named routes. In practice, Flutter's docs now steer larger apps to a router 
package like go_router, which gives typed, URL-based routes and proper deep linking and web support. For a small app I'd use push/pop, and for anything with deep 
links I'd use go_router


========================================================
Q2. PASSING DATA AND GETTING A RESULT
========================================================

"How do you pass data to a new screen and get a result back
when it closes, using Navigator?"

Your answer:
I'll explain it with push/pop since it's the most common, then mention named routes.

With push/pop, data goes in through the constructor, like EditScreen(name: 'Sam'), so it's type-checked at compile time. The result comes back through a Future: 
Navigator.push returns a Future that completes when the screen is popped. So the caller does final result = await Navigator.push<String>(...), and the edit screen 
closes with Navigator.pop(context, 'Saved').

With named routes, data goes in through arguments, and the receiving screen reads it with ModalRoute.of(context)!.settings.arguments as String. The result comes back 
the same way, as a Future from pushNamed. The downside is that arguments is an untyped Object?, so you cast it by hand and a wrong type only fails at runtime. That's 
why I prefer push/pop for passing data.

Two things to watch for. If the user leaves with the back button, the result is null, so I treat it as nullable and handle that case. And after the await, I check 
context.mounted before using the context, because the screen may have been disposed.


========================================================
Q3. NAVIGATOR 1.0 VS 2.0
========================================================

"What is the difference between Navigator 1.0 and Navigator 2.0
(the Router API), and why do packages like go_router exist?"

Your answer:

Navigator 1.0 is imperative. You call push, pop or pushNamed, and the stack is managed inside the Navigator. It's simple, but it struggles with web URLs, deep links, 
and controlling the full back stack.

Navigator 2.0, the Router API, is declarative. You describe the stack as a list of pages derived from app state, and the Navigator updates to match. It adds a 
RouteInformationParser to turn URLs into app state and a RouterDelegate to turn state into pages, which gives proper deep linking and browser back-button support.

The problem is that 2.0 is verbose and hard to use directly, with a lot of boilerplate. That's why packages like go_router exist: you declare path-based routes, and 
it handles the parser, delegate, redirects for auth guards, and deep links for you. For a small app I'd use push/pop, and for anything with deep links, web, or auth 
flows I'd use go_router.


========================================================
Q4. go_router BASICS
========================================================

"What is go_router, and how do you define a route with a path
parameter and read it on the screen?"

Your answer:
go_router is a declarative routing package from the Flutter team, built on top of the Router API (Navigator 2.0). You describe your app as a list of URL-style routes, 
and it handles parsing, deep links, the browser back button and redirects, so I don't have to write a RouterDelegate by hand.

I create a GoRouter with an initialLocation and a list of GoRoutes. Each GoRoute has a path and a builder. For a path parameter, I put a colon in the path, like 
/product/:id. The builder receives the state, and I read the value with state.pathParameters['id']. Routes can also be nested, where the child path has no leading 
slash. I plug the router into the app with MaterialApp.router(routerConfig: router).

To navigate, context.go('/product/2') replaces the stack to match that location, while context.push('/product/2') adds on top of the current stack and can return a 
result, like Navigator.push


========================================================
Q5. go VS push (MOST ASKED)
========================================================

"What is the difference between context.go and context.push in
go_router, and when do you use each?"

Your answer:
context.go means take me to this location. It rebuilds the navigation stack to match the target path. If the route is nested under /, the stack becomes Home then 
Product, so back goes to Home. If it's not nested under where I am, the current stack is replaced. I use it for moving between sections, like switching tabs, after 
login, or following a deep link, and it keeps the URL and stack consistent.

context.push adds the screen on top of the current stack, so back returns to exactly where I was. I use it for drilling into a details page. It also returns a Future, 
so I can write final result = await context.push('/edit'), and the other screen closes with context.pop(value). go can't return a result.

So: go to jump somewhere and let the router decide the stack, push to stack a screen on top and come back with a result. For swapping just the top screen, there's 
pushReplacement


========================================================
Q6. DEEP LINKING (MOST ASKED)
========================================================

"What is deep linking, and what are the kinds of deep links?"

Your answer:
A deep link is a link that opens the app on a specific screen, not just the home screen. For example, https://shop.com/product/42 opens the product details for item 42.

There are two main kinds. A custom URL scheme, like myapp://product/42, is easy to set up, but it isn't verified, any app can claim the scheme, and there is no web 
fallback. The second kind is verified web links: Android App Links and iOS Universal Links. These use normal https URLs, and the OS verifies that the domain owner 
approves the app by checking a file on the domain, assetlinks.json on Android and apple-app-site-association on iOS. They open the app directly, and if the app isn't 
installed, the link simply opens in the browser, so there's a natural fallback.

In Flutter, the OS passes the URL to the app, and a router like go_router matches it against the route paths and builds the right stack. For installing first and then 
landing on the right screen, you need deferred deep linking through a service like Branch.


========================================================
Q7. SETTING UP VERIFIED LINKS
========================================================

"What do you need to set up for Android App Links and iOS
Universal Links to open your app?"

Your answer:

Verified links need the app and the domain to agree.

On Android App Links, I add an intent filter with autoVerify to the manifest, for the https scheme and my host. Then I host an assetlinks.json file at /.well-known/ 
on the domain, containing the app's package name and its signing certificate SHA-256 fingerprint.

On iOS Universal Links, I add the Associated Domains capability in Xcode with applinks:mydomain.com, and host an apple-app-site-association file at /.well-known/ 
containing my Team ID, bundle ID and the allowed paths.

Both files must be served over HTTPS without redirects. On the Flutter side, deep linking works by default in recent versions, and go_router maps the incoming path 
to a route. The usual gotcha is a fingerprint mismatch between debug and release signing keys, so I test with release-signed builds and adb or simctl

========================================================
BONUS (OPTIONAL). go_router AND DEEP LINKING EXTRAS
========================================================

B1. "How do you protect a route behind login with go_router?
    What is redirect, and why refreshListenable?"

Your answer:


B2. "Why should a deep-linkable screen take an id instead of a
    whole object? What is `extra` for, and what is its catch?"

Your answer:


B3. "What is a ShellRoute / StatefulShellRoute, and when do you
    use one?"

Your answer:


B4. "How does a deep link behave on a cold start versus when the
    app is already running, and how do you test one?"

Your answer:


========================================================
RECALL PLAN (out loud, cover the page)
========================================================

Tomorrow, in 3 days, in a week:
1. Navigator push/pop vs named routes vs go_router.
2. go vs push in go_router.
3. The three kinds of deep links, and the setup for verified ones.
4. How does a redirect protect a route?
5. (Day 6) Future vs Stream builders, and why not create the
   Future in build?
*/
