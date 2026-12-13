import 'package:material_ui/material_ui.dart';

class Child extends StatefulWidget {
  const Child({super.key, required this.n});
  final int n;
  @override
  State<Child> createState() => _ChildState();
}

class _ChildState extends State<Child> {
  @override
  void initState() {
    super.initState();
    print('initState');
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    print('didChangeDependencies');
  }

  @override
  void didUpdateWidget(Child oldWidget) {
    super.didUpdateWidget(oldWidget);
    print('didUpdateWidget');
  }

  @override
  Widget build(BuildContext context) {
    print('build');
    return Text('${widget.n}');
  }

  @override
  void dispose() {
    print('dispose');
    super.dispose();
  }
}
