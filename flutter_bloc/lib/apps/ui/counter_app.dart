import 'package:flutter_blocs/apps/cubit/counter_cubit.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blocs/apps/bloc/counter/counter_state.dart';

class CounterApp extends StatelessWidget {
  const CounterApp({super.key});

  @override
  Widget build(BuildContext context) {
    print('main build');
    return Scaffold(
      appBar: AppBar(title: Text('Counter Bloc Example')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BlocBuilder<CounterCubit, CounterState>(
            buildWhen: (previous, current) =>
                previous.counter != current.counter,
            builder: (context, state) {
              print('builder bloc');
              return Center(
                child: Text(
                  state.counter.toString(),
                  style: TextStyle(fontSize: 60),
                ),
              );
            },
          ),

          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  print('build decrement');
                  context.read<CounterCubit>().decrement();
                },
                child: Text('Decrement'),
              ),
              SizedBox(width: 25),
              ElevatedButton(
                onPressed: () {
                  print('build increment');
                  context.read<CounterCubit>().increment();
                },
                child: Text('Increment'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
