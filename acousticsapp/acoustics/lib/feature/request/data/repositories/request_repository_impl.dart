import 'package:acoustics/feature/request/data/datasources/request_remote_datasource.dart';
import 'package:acoustics/feature/request/data/models/create_request_model.dart';
import 'package:acoustics/feature/request/data/models/request_model.dart';
import 'package:acoustics/feature/request/domain/repositories/request_repository.dart';

class RequestRepositoryImpl implements RequestRepository {
  final RequestRemoteDatasource remoteDatasource;
  RequestRepositoryImpl({required this.remoteDatasource});
  @override
  Future<List<RequestModel>?> getMyRequests() async {
    return await remoteDatasource.getMyRequests();
  }

  @override
  Future<void> createRequest(CreateRequestModel c) async {
    await remoteDatasource.createRequest(c);
  }
}
