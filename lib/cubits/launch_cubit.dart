import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:space_x_app/models/launch.dart';
import 'package:space_x_app/services/launch_service.dart';

part 'launch_state.dart';

class LaunchCubit extends Cubit<LaunchState> {
  final LaunchService _service;

  LaunchCubit(this._service) : super(LaunchLoading()) {
    fetchLaunches();
  }

  Future<void> fetchLaunches() async {
    try {
      emit(LaunchLoading());
      final launches = await _service.fetchLaunches();
      emit(LaunchLoaded(launches));
    } catch (e) {
      emit(LaunchError(e.toString()));
    }
  }
}
