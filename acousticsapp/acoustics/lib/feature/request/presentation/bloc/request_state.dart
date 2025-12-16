import 'package:acoustics/feature/request/data/models/request_model.dart';

sealed class RequestState {}

class RequestInitial extends RequestState {}

class RequestLoading extends RequestState {}

class RequestCreating extends RequestState {}

class RequestLoaded extends RequestState {
  final List<RequestModel>? req;
  RequestLoaded({required this.req});
}

class RequestCreated extends RequestState {}

class RequestError extends RequestState {
  final String msg;
  RequestError({required this.msg});
}

class RequestCreateError extends RequestState {
  final String msg;
  RequestCreateError({required this.msg});
}
