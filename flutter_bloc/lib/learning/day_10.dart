/*
========================================================
   FLUTTER BLOC — DAY 10: NAMED ROUTES + BARREL FILES
========================================================

Video covered: playlist video 15 (routes and clean structure)

Topics:
- Direct push vs named routes
- onGenerateRoute and RouteSettings
- RoutesName constants
- Barrel files (export)

IMPORTANT:
- Everything in this file is predict-and-explain. All
  code sits inside comments.
- Assume this setup:

  class RoutesName {
    static const String splashScreen = 'splash_screen';
    static const String homeScreen = 'home_screen';
    static const String loginScreen = 'login_screen';
  }

  class Routes {
    static Route<dynamic> generateRoute(RouteSettings settings) {
      switch (settings.name) {
        case RoutesName.splashScreen:
          return MaterialPageRoute(builder: (context) => SplashScreen());
        case RoutesName.homeScreen:
          return MaterialPageRoute(builder: (context) => HomeScreen());
        case RoutesName.loginScreen:
          return MaterialPageRoute(builder: (context) => LoginScreen());
        default:
          return MaterialPageRoute(
            builder: (context) =>
                Scaffold(body: Text('No Routes found')),
          );
      }
    }
  }

  views/views.dart contains:
    export 'home/home_screen.dart';
    export 'login/login_screen.dart';
    export 'splash/splash_screen.dart';

  routes.dart imports only 'views/views.dart' for the screens.
*/

/*
========================================================
Q1. UMBRELLA THEORY — NAMED ROUTES
========================================================

Explain this as if answering an interview question:
"How do named routes work, and why use onGenerateRoute?"

Cover these points:
- How does direct Navigator.push differ from
  Navigator.pushNamed?
- When pushNamed is called, what happens step by step?
  Which of your functions is called, and with what?
- What does MaterialApp need so that this works?
- What happens when the name is not in your switch?
- Why use RoutesName constants instead of raw strings?
- Name one trade-off of this approach.

Your answer:

- Named routes provide a centralized way of managing navigation in Flutter. Unlike direct navigation, where we pass a Route object using Navigator.push, named 
navigation uses Navigator.pushNamed with a string identifier.

- When pushNamed is called, Flutter resolves the requested route through the routing configuration provided in MaterialApp. In our implementation, it invokes 
Routes.generateRoute and passes a RouteSettings object containing the requested route name. We use settings.name inside a switch statement to identify the destination 
and return the corresponding MaterialPageRoute. If no route matches, we can handle it through a default case.

- when the passed route name is not in our switch then it will go to the provided fallback in our case to a no routes find page.

- We maintain route names as static constants in a separate RoutesName class to avoid magic strings, reduce typos and improve maintainability.

- The main advantage is centralized navigation management, although it introduces some indirection and requires additional setup.

*/

/*
========================================================
Q2. BARREL FILES
========================================================

Questions:
- What is a barrel file, and how does export differ from
  import?
- Without views.dart, what would the imports in routes.dart
  look like with 200 screens?
- You move HomeScreen to another folder. In a project with
  a barrel file, which files need to change, and in a
  project without it?
- Name two downsides of barrel files.

Your answer:
- A barrel file is a Dart file that acts as a central entry point for exposing declarations from multiple files using export.
import - allows a file to use declarations from another library.
export - makes declarations from another library available to files that import the exporting library

- Without a barrel file, we would need to import each screen individually into routes.dart. With 200 screens, that could mean approximately 200 import statements, 
making the file unnecessarily lengthy and harder to maintain. Using a barrel file allows us to import all those screens through a single import statement

- With a barrel file, I only need to update the export path inside views.dart. The files importing views.dart don't need to change. Without a barrel file, I would 
need to update the import path in every file that directly imports HomeScreen.

- Barrel files can make circular dependencies easier to introduce or harder to notice.
  For example, suppose:
- routes.dart imports views.dart.
- A screen exported by views.dart imports routes.dart
Now the dependency chain becomes:
routes.dart → views.dart → home_screen.dart → routes.dart
This creates a circular dependency that can make the project harder to understand and maintain.

A barrel file can expose declarations that a particular file doesn't actually need.

to remember import and export: import: I want to use something from another file. export: I want others to access something through my file

*/

/*
========================================================
Q3. ADDING A NEW SCREEN
========================================================

You create ProfileScreen and want
Navigator.pushNamed(context, RoutesName.profileScreen)
to open it.
*/
/*
Questions:
- List every file you must touch, in order, and the change
  in each.
- You do everything except adding the case to the switch
  in generateRoute. What happens at runtime when the user
  taps? Does the app crash?
- You do everything except adding the export line to the
  barrel file. What happens, and when do you find out?
- Which of these two mistakes is found earlier, and why?

Your answer:
I would modify three files.

First, I would add the new route name to the RoutesName class. Second, I would export ProfileScreen through the barrel file so that routes.dart can access it. Finally, 
I would add a corresponding case in generateRoute that returns a MaterialPageRoute for ProfileScreen.

If I forget the switch case, the application won't crash in our current implementation because the default case returns a fallback screen. The user will see that fallback 
screen when navigating to the missing route.

However, if I forget the barrel export, routes.dart won't be able to resolve ProfileScreen. This produces an analyzer or compilation error because the class isn't available 
through the imported library.

Therefore, forgetting the barrel export is detected earlier through static analysis, whereas forgetting the switch case is generally discovered at runtime when that route 
is requested.

*/

void main() {}

/*
========================================================
                  END OF DAY 10
========================================================
*/
