import 'package:acoustics/feature/request/data/models/create_request_model.dart';

sealed class RequestEvent {}

class LoadMyRequest extends RequestEvent {}

class CreateRequest extends RequestEvent {
  final CreateRequestModel c;
  CreateRequest({required this.c});
}

class ResetRequestState extends RequestEvent {}
