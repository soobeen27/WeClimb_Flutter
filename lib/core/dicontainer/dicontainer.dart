import 'package:weclimbRevive/data/data_source/gym_datasource.dart';
import 'package:weclimbRevive/data/repository_impl/gym_repositoryImpl.dart';
import 'package:weclimbRevive/domain/repository/gym_repository.dart';
import 'package:weclimbRevive/domain/usecase/gym_usecase.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

final _gymDataSourceProvider = Provider<GymDataSource>((ref) {
  return GymDataSourceImpl(FirebaseFirestore.instance);
});

final _gymRepositoryProvider = Provider<GymRepository>((ref) {
  return GymRepositoryImpl(ref.read(_gymDataSourceProvider));
});

final gymUsecaseProvider = Provider<GymUsecase>((ref) {
  return GymUsecaseImpl(ref.read(_gymRepositoryProvider));
});
