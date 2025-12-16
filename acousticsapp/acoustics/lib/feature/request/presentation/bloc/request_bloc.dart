import 'package:acoustics/feature/request/domain/usecases/create_request_usecase.dart';
import 'package:acoustics/feature/request/domain/usecases/get_my_request_usecase.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_event.dart';
import 'package:acoustics/feature/request/presentation/bloc/request_state.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class RequestBloc extends Bloc<RequestEvent, RequestState> {
  final CreateRequestUsecase createRequestUsecase;
  final GetMyRequestUsecase getMyRequestUsecase;

  RequestBloc({
    required this.createRequestUsecase,
    required this.getMyRequestUsecase,
  }) : super(RequestInitial()) {
    on<LoadMyRequest>((event, emit) async {
      emit(RequestLoading());
      try {
        final requests = await getMyRequestUsecase();
        emit(RequestLoaded(req: requests));
      } catch (e) {
        String msg = "Произошла ошибка";
        if (e is DioException && e.message != null) {
          msg = e.message!;
        }
        emit(RequestError(msg: msg));
      }
    });

    on<CreateRequest>((event, emit) async {
      emit(RequestCreating());
      try {
        await createRequestUsecase(event.c);
        emit(RequestCreated());
      } catch (e) {
        String msg = "Произошла ошибка";
        if (e is DioException && e.message != null) {
          msg = e.message!;
        }
        emit(RequestCreateError(msg: msg));
      }
    });
    on<ResetRequestState>((event, emit) {
      emit(RequestInitial());
    });
  }
}
