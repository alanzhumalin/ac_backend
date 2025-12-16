import 'package:acoustics/feature/request/data/models/request_model.dart';
import 'package:acoustics/feature/request/domain/repositories/request_repository.dart';

class GetMyRequestUsecase {
  final RequestRepository repository;
  GetMyRequestUsecase({required this.repository});

  Future<List<RequestModel>?> call() async {
    return await repository.getMyRequests();
  }
}
