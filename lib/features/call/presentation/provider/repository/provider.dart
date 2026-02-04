import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repository/call_repository_impl.dart';
import '../../../domain/repository/call_repository.dart';
import '../group call/datasorce/provider.dart';
import '../singel call/datasorce/provider.dart';


  final callRepositoryProvider = Provider<CallRepository>((ref) {
    final singleCallDataSource = ref.watch(singelCallRemoteDataSourceProvider);

    final groupCallDataSource=ref.watch( groupCallRemoteDataSourceProvider);

    return CallRepositoryImpl(groupCallDataSource,singleCallDataSource);
  });

