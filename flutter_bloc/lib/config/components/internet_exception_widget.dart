import 'package:material_ui/material_ui.dart';

class InternetExceptionWidget extends StatelessWidget {
  final VoidCallback onPressed;

  const InternetExceptionWidget({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.wifi_off, size: 60, color: Colors.red),

          SizedBox(height: 16),

          Text(
            'No Internet Connection!',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),

          SizedBox(height: 8),

          Text('Please check your internet connection.'),

          SizedBox(height: 20),

          ElevatedButton(onPressed: onPressed, child: Text('Retry')),
        ],
      ),
    );
  }
}
