import 'package:acoustics/feature/request/data/models/create_request_model.dart';
import 'package:acoustics/feature/request/domain/repositories/request_repository.dart';

class CreateRequestUsecase {
  final RequestRepository repository;
  CreateRequestUsecase({required this.repository});

  Future<void> call(CreateRequestModel c) async {
    return await repository.createRequest(c);
  }
}
