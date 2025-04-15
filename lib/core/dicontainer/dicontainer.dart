import 'package:weclimb_revive/data/data_source/gym/gym_datasource.dart';
import 'package:weclimb_revive/data/repository_impl/gym/gym_repositoryImpl.dart';
import 'package:weclimb_revive/domain/repository/gym/gym_repository.dart';
import 'package:weclimb_revive/domain/usecase/gym/gym_usecase.dart';

import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/permission/permission_datasource.dart';
import 'package:weclimb_revive/data/data_source/permission/permission_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource_impl.dart';

import 'package:weclimb_revive/data/repository_impl/camera/camera_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/permission/permission_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/camera/camera_initializer_repository_impl.dart';

import 'package:weclimb_revive/domain/repository/camera/camera_repository.dart';
import 'package:weclimb_revive/domain/repository/permission/permission_repository.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_initializer_repository.dart';

import 'package:weclimb_revive/domain/usecase/camera/camera_usecase.dart';
import 'package:weclimb_revive/domain/usecase/permission/permission_usecase.dart';
import 'package:weclimb_revive/domain/usecase/camera/camera_initializer_usecase.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource_impl.dart';
import 'package:weclimb_revive/data/repository_impl/gallery/gallery_repository_impl.dart';
import 'package:weclimb_revive/domain/repository/gallery/gallery_repository.dart';
import 'package:weclimb_revive/domain/usecase/gallery/gallery_usecase.dart';

import 'package:weclimb_revive/data/data_source/user/user_info_remote_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_info_remote_datasource_impl.dart';
import 'package:weclimb_revive/data/repository_impl/user/user_info_remote_repository_impl.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';
import 'package:weclimb_revive/domain/usecase/user/save_user_info_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/marketing_agreement_usecase.dart';


// 데이터소스 제공자
final _gymDataSourceProvider = Provider<GymDataSource>((ref) {
  return GymDataSourceImpl(FirebaseFirestore.instance);
});

final _cameraDataSourceProvider = Provider<CameraDataSource>((ref) {
  return CameraDataSourceImpl();
});

final _permissionDataSourceProvider = Provider<PermissionDataSource>((ref) {
  return PermissionDataSourceImpl();
});

final _cameraInitializerDataSourceProvider = Provider<CameraInitializerDataSource>((ref) {
  return CameraInitializerDataSourceImpl();
});

final _galleryDataSourceProvider = Provider<GalleryDataSource>((ref) {
  return GalleryDataSourceImpl();
});

final _userInfoRemoteDataSourceProvider = Provider<UserInfoRemoteDataSource>((ref) {
  return UserInfoRemoteDataSourceImpl(FirebaseFirestore.instance);
});

// 레파지토리 제공자
final _gymRepositoryProvider = Provider<GymRepository>((ref) {
  return GymRepositoryImpl(ref.read(_gymDataSourceProvider));
});

final _cameraRepositoryProvider = Provider<CameraRepository>((ref) {
  return CameraRepositoryImpl(ref.read(_cameraDataSourceProvider));
});

final _permissionRepositoryProvider = Provider<PermissionRepository>((ref) {
  return PermissionRepositoryImpl(ref.read(_permissionDataSourceProvider));
});

final _cameraInitializerRepositoryProvider = Provider<CameraInitializerRepository>((ref) {
  return CameraInitializerRepositoryImpl(ref.read(_cameraInitializerDataSourceProvider));
});

final _galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  return GalleryRepositoryImpl(ref.read(_galleryDataSourceProvider));
});

final _userInfoRemoteRepositoryProvider = Provider<UserInfoRemoteRepository>((ref) {
  return UserInfoRemoteRepositoryImpl(remoteDataSource: ref.read(_userInfoRemoteDataSourceProvider));
});

// 유스케이스 제공자
final gymUsecaseProvider = Provider<GymUsecase>((ref) {
  return GymUsecaseImpl(ref.read(_gymRepositoryProvider));
});

final cameraUsecaseProvider = Provider<CameraUsecase>((ref) {
  return CameraUsecaseImpl(ref.read(_cameraRepositoryProvider));
});

final permissionUsecaseProvider = Provider<PermissionUsecase>((ref) {
  return PermissionUsecaseImpl(ref.read(_permissionRepositoryProvider));
});

final cameraInitializerUsecaseProvider = Provider<CameraInitializerUsecase>((ref) {
  return CameraInitializerUsecaseImpl(ref.read(_cameraInitializerRepositoryProvider));
});

final galleryUsecaseProvider = Provider<GalleryUsecase>((ref) {
  return GalleryUsecaseImpl(ref.read(_galleryRepositoryProvider));
});

final saveUserInfoUsecaseProvider = Provider<SaveUserInfoUsecase>((ref) {
  return SaveUserInfoUsecaseImpl(ref.read(_userInfoRemoteRepositoryProvider));
});

final marketingAgreementUseCaseProvider = Provider<MarketingAgreementUseCase>((ref) {
  return MarketingAgreementUseCaseImpl(ref.read(_userInfoRemoteRepositoryProvider));
});
