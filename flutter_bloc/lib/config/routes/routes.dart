import 'package:flutter_blocs/config/routes/routes_name.dart';
import 'package:flutter_blocs/views/views.dart';
import 'package:material_ui/material_ui.dart';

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
          builder: (context) {
            return Scaffold(body: Text('No Routes found'));
          },
        );
    }
  }
}
