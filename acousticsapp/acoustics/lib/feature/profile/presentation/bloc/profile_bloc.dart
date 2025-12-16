import 'package:acoustics/feature/profile/domain/usecases/change_password_usecase.dart';
import 'package:acoustics/feature/profile/domain/usecases/get_my_profile_usecase.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_event.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  final GetMyProfileUsecase getMyProfileUsecase;
  final ChangePasswordUsecase changePasswordUsecase;
  ProfileBloc(
      {required this.changePasswordUsecase, required this.getMyProfileUsecase})
      : super(ProfileInitial()) {
    on<LoadProfile>(
      (event, emit) async {
        emit(ProfileLoading());
        try {
          final response = await getMyProfileUsecase();
          emit(ProfileLoaded(userModel: response));
        } catch (e) {
          String msg = 'Произошла ошибка';
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(ProfileError(message: msg));
        }
      },
    );
    on<ChangePassword>(
      (event, emit) async {
        try {
          await changePasswordUsecase(
              event.previousPassword, event.newPassword);
        } catch (e) {
          String msg = 'Произошла ошибка';
          if (e is DioException && e.message != null) {
            msg = e.message!;
          }
          emit(ProfileError(message: msg));
        }
      },
    );
    on<ClearProfile>((event, emit) {
      emit(ProfileInitial());
    });
  }
}
