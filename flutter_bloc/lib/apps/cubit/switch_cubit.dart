import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_blocs/apps/bloc/switch/switch_state.dart';

class SwitchCubit extends Cubit<SwitchState>{
  SwitchCubit(): super(const SwitchState());

  void toggleNotification() => emit(state.copyWith(switchValue: !state.switchValue));
  void slider(double slider) => emit(state.copyWith(slider: slider));
}