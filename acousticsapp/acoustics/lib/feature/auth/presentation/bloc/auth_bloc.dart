import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/auth/data/models/login_request_model.dart';
import 'package:acoustics/feature/auth/data/models/register_request_model.dart';
import 'package:acoustics/feature/auth/domain/usecases/login_usecase.dart';
import 'package:acoustics/feature/auth/domain/usecases/logout_usecase.dart';
import 'package:acoustics/feature/auth/domain/usecases/register_usecase.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_event.dart';
import 'package:acoustics/feature/auth/presentation/bloc/auth_state.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_bloc.dart';
import 'package:acoustics/feature/profile/presentation/bloc/profile_event.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final LoginUsecase loginUsecase;
  final RegisterUsecase registerUsecase;
  final LogOutUsecase logOutUsecase;

  AuthBloc({
    required this.loginUsecase,
    required this.registerUsecase,
    required this.logOutUsecase,
  }) : super(AuthInitial()) {
    on<RegisterRequest>((event, emit) async {
      emit(AuthLoading());

      try {
        final registerModel = RegisterRequestModel(
          cityId: event.cityID,
          name: event.name,
          password: event.password,
          phone: event.phoneNumber,
          surname: event.surname,
        );

        final token = await registerUsecase(registerModel);
        emit(AuthSuccessful(authTokenModel: token));
        getIt<ProfileBloc>().add(LoadProfile());
      } catch (e) {
        String msg = 'Произошла ошибка';
        if (e is DioException && e.message != null) {
          msg = e.message!;
        }
        emit(AuthError(message: msg));
      }
    });

    on<LoginRequest>((event, emit) async {
      emit(AuthLoading());
      try {
        final loginModel = LoginRequestModel(
          password: event.password,
          phone: event.phoneNumber,
        );

        final token = await loginUsecase(loginModel);
        emit(AuthSuccessful(authTokenModel: token));

        getIt<ProfileBloc>().add(LoadProfile());
      } catch (e) {
        String msg = 'Произошла ошибка';
        if (e is DioException && e.message != null) {
          msg = e.message!;
        }
        emit(AuthError(message: msg));
      }
    });

    on<LogOut>((event, emit) async {
      emit(AuthLoading());
      try {
        await logOutUsecase();
        emit(AuthUnauthenticated());
        getIt<ProfileBloc>().add(ClearProfile());
      } catch (e) {
        String msg = 'Произошла ошибка';
        if (e is DioException && e.message != null) {
          msg = e.message!;
        }
        emit(AuthError(message: msg));
      }
    });
  }
}
