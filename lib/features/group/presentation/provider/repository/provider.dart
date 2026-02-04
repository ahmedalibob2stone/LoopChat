
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repository/group_repository_impl.dart';
import '../../../domain/repository/group_repository.dart';
import '../datasorce/create/provider.dart';
import '../datasorce/info/provider.dart';
import '../datasorce/manage/provider.dart';

final groupRepositoryProvider = Provider<IGroupRepository>((ref) {
  final createDs = ref.watch(createGroupRemoteDatasourceProvider);
  final infoDs = ref.watch(groupInfoRemoteDataSourceProvider);
  final manageDs = ref.watch(manageMembersRemoteDataSourceProvider);

  return GroupRepositoryImpl(
    createGroupRemoteDatasource: createDs,
    groupInfoRemoteDataSource: infoDs,
    manageMembersRemoteDataSource: manageDs,
  );
});
