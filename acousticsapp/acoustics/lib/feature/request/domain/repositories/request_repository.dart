import 'package:acoustics/feature/request/data/models/create_request_model.dart';
import 'package:acoustics/feature/request/data/models/request_model.dart';

abstract class RequestRepository {
  Future<List<RequestModel>?> getMyRequests();

  Future<void> createRequest(CreateRequestModel c);
}
