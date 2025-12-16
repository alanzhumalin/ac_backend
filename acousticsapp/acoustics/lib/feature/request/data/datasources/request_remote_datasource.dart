import 'package:acoustics/core/di/setup_dependencies.dart';
import 'package:acoustics/feature/request/data/models/create_request_model.dart';
import 'package:acoustics/feature/request/data/models/request_model.dart';
import 'package:dio/dio.dart';

abstract class RequestRemoteDatasource {
  Future<List<RequestModel>?> getMyRequests();

  Future<void> createRequest(CreateRequestModel c);
}

class RequestRemoteDatasourceImpl implements RequestRemoteDatasource {
  final dio = getIt<Dio>();
  @override
  Future<List<RequestModel>> getMyRequests() async {
    final response = await dio.get("/request/my");

    final data = response.data as List<dynamic>;

    return data.map((json) => RequestModel.fromJson(json)).toList();
  }

  @override
  Future<void> createRequest(CreateRequestModel c) async {
    await dio.post("/request", data: c.toJson());
  }
}
