import 'package:bloc/bloc.dart';
import 'package:flutter_blocs/apps/bloc/counter/counter_state.dart';

class CounterCubit extends Cubit<CounterState> {
  CounterCubit() : super(const CounterState());

  void increment() => emit(state.copyWith(counter: state.counter + 1));
  void decrement() => emit(state.copyWith(counter: state.counter - 1));
  void reset() => emit(state.copyWith(counter: 0));
}
