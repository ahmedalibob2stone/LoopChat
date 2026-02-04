
import 'dart:io';

import '../../repository/group_repository.dart';

class AddProfileGroupUsecase {
  final IGroupRepository repository;

  AddProfileGroupUsecase(this.repository);

  Future<String> execute({required File file}) async {
    return await repository.addPofileGroupe(file);
  }
}

