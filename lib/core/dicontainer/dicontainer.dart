import 'dart:io' show Platform;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:firebase_auth/firebase_auth.dart';

// Data Sources
import 'package:weclimb_revive/data/data_source/gym/gym_datasource.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_datasource.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/permission/permission_datasource.dart';
import 'package:weclimb_revive/data/data_source/permission/permission_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource.dart';
import 'package:weclimb_revive/data/data_source/camera/camera_initializer_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource.dart';
import 'package:weclimb_revive/data/data_source/gallery/gallery_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/user/user_info_remote_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_info_remote_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/banner/banner_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_read_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_read_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/user/user_delete_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_delete_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/user/user_update_datasource.dart';
import 'package:weclimb_revive/data/data_source/user/user_update_datasource_impl.dart';
import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_read_datasource.dart';
import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_create_datasource.dart';
import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_update_datasource.dart';
import 'package:weclimb_revive/data/data_source/boulder_problem/boulder_problem_delete_datasource.dart';

// Repositories
import 'package:weclimb_revive/data/repository_impl/gym/gym_repositoryImpl.dart';
import 'package:weclimb_revive/data/repository_impl/camera/camera_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/permission/permission_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/camera/camera_initializer_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/gallery/gallery_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/user/user_info_remote_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/banner/banner_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/video/video_processor_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/boulder_problem_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/user/user_read_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/user/user_update_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/boulder_problem/boulder_problem_read_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/boulder_problem/boulder_problem_create_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/boulder_problem/boulder_problem_update_repository_impl.dart';
import 'package:weclimb_revive/data/repository_impl/boulder_problem/boulder_problem_delete_repository_impl.dart';

// Domain - Repositories
import 'package:weclimb_revive/domain/repository/gym/gym_repository.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_repository.dart';
import 'package:weclimb_revive/domain/repository/permission/permission_repository.dart';
import 'package:weclimb_revive/domain/repository/camera/camera_initializer_repository.dart';
import 'package:weclimb_revive/domain/repository/gallery/gallery_repository.dart';
import 'package:weclimb_revive/domain/repository/user/user_info_remote_repository.dart';
import 'package:weclimb_revive/domain/repository/banner/banner_repository.dart';
import 'package:weclimb_revive/domain/repository/video/video_processor_repository.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem_repository.dart';
import 'package:weclimb_revive/domain/repository/user/user_read_repository.dart';
import 'package:weclimb_revive/domain/repository/user/user_update_repository.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_read_repository.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_create_repository.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_update_repository.dart';
import 'package:weclimb_revive/domain/repository/boulder_problem/boulder_problem_delete_repository.dart';

// Domain - Usecases
import 'package:weclimb_revive/domain/usecase/gym/gym_usecase.dart';
import 'package:weclimb_revive/domain/usecase/camera/camera_usecase.dart';
import 'package:weclimb_revive/domain/usecase/permission/permission_usecase.dart';
import 'package:weclimb_revive/domain/usecase/camera/camera_initializer_usecase.dart';
import 'package:weclimb_revive/domain/usecase/gallery/gallery_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/save_user_info_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/marketing_agreement_usecase.dart';
import 'package:weclimb_revive/domain/usecase/banner/banner_usecase.dart';
import 'package:weclimb_revive/domain/usecase/video/video_processor_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_info_update_usecase.dart';
import 'package:weclimb_revive/domain/usecase/user/user_profile_image_update_usecase.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/get_boulder_problems_usecase.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/get_boulder_problems_usecase_impl.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problem_usecase.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problem_usecase_impl.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problems_usecase.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/create_boulder_problems_usecase_impl.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/update_boulder_problem_usecase.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/update_boulder_problem_usecase_impl.dart';
import 'package:weclimb_revive/domain/usecase/boulder_problem/delete_boulder_problem_usecase.dart';

// FFmpeg Integration
import 'package:weclimb_revive/ffmpeg_integration/video_processor.dart';
import 'package:weclimb_revive/ffmpeg_integration/ffmpeg_video_processor.dart';
import 'package:weclimb_revive/ffmpeg_integration/video_processor_avfoundation.dart';

// DataSource Providers
final _gymDataSourceProvider = Provider<GymDataSource>((ref) {
  return GymDataSourceImpl(FirebaseFirestore.instance);
});
final _cameraDataSourceProvider = Provider<CameraDataSource>((ref) {
  return CameraDataSourceImpl();
});
final _permissionDataSourceProvider = Provider<PermissionDataSource>((ref) {
  return PermissionDataSourceImpl();
});
final _cameraInitializerDataSourceProvider =
    Provider<CameraInitializerDataSource>((ref) {
      return CameraInitializerDataSourceImpl();
    });
final _galleryDataSourceProvider = Provider<GalleryDataSource>((ref) {
  return GalleryDataSourceImpl();
});
final _userInfoRemoteDataSourceProvider = Provider<UserInfoRemoteDataSource>((
  ref,
) {
  return UserInfoRemoteDataSourceImpl(FirebaseFirestore.instance);
});
final _bannerDataSourceProvider = Provider<BannerDataSource>((ref) {
  return BannerDataSourceImpl(FirebaseFirestore.instance);
});
final _userReadDataSourceProvider = Provider<UserReadDataSource>((ref) {
  return UserReadDataSourceImpl(FirebaseFirestore.instance);
});
final _userUpdateDataSourceProvider = Provider<UserUpdateDataSource>((ref) {
  return UserUpdateDataSourceImpl(
    firestore: FirebaseFirestore.instance,
    storage: FirebaseStorage.instance,
    auth: FirebaseAuth.instance,
  );
});
final _boulderProblemReadDataSourceProvider =
    Provider<BoulderProblemReadDataSource>((ref) {
      return BoulderProblemReadDataSourceImpl(FirebaseFirestore.instance);
    });
final _boulderProblemCreateDataSourceProvider =
    Provider<BoulderProblemCreateDataSource>((ref) {
      return BoulderProblemCreateDataSourceImpl(FirebaseFirestore.instance);
    });
final _boulderProblemUpdateDataSourceProvider =
    Provider<BoulderProblemUpdateDataSource>((ref) {
      return BoulderProblemUpdateDataSourceImpl(FirebaseFirestore.instance);
    });
final _boulderProblemDeleteDataSourceProvider =
    Provider<BoulderProblemDeleteDataSource>((ref) {
      return BoulderProblemDeleteDataSourceImpl();
    });

// Platform-based VideoProcessor Provider
final videoProcessorProvider = Provider<VideoProcessor>((ref) {
  if (Platform.isIOS) {
    return AVFoundationVideoProcessor();
  } else if (Platform.isAndroid) {
    return FFmpegVideoProcessor();
  } else {
    return FFmpegVideoProcessor();
  }
});

// Repository Providers
final _gymRepositoryProvider = Provider<GymRepository>((ref) {
  return GymRepositoryImpl(ref.read(_gymDataSourceProvider));
});
final _cameraRepositoryProvider = Provider<CameraRepository>((ref) {
  return CameraRepositoryImpl(ref.read(_cameraDataSourceProvider));
});
final _permissionRepositoryProvider = Provider<PermissionRepository>((ref) {
  return PermissionRepositoryImpl(ref.read(_permissionDataSourceProvider));
});
final _cameraInitializerRepositoryProvider =
    Provider<CameraInitializerRepository>((ref) {
      return CameraInitializerRepositoryImpl(
        ref.read(_cameraInitializerDataSourceProvider),
      );
    });
final _galleryRepositoryProvider = Provider<GalleryRepository>((ref) {
  return GalleryRepositoryImpl(ref.read(_galleryDataSourceProvider));
});
final _userInfoRemoteRepositoryProvider = Provider<UserInfoRemoteRepository>((
  ref,
) {
  return UserInfoRemoteRepositoryImpl(
    remoteDataSource: ref.read(_userInfoRemoteDataSourceProvider),
  );
});
final _bannerRepositoryProvider = Provider<BannerRepository>((ref) {
  return BannerRepositoryImpl(ref.read(_bannerDataSourceProvider));
});
final videoProcessorRepositoryProvider = Provider<VideoProcessorRepository>((
  ref,
) {
  return VideoProcessorRepositoryImpl(ref.read(videoProcessorProvider));
});
final boulderProblemRepositoryProvider = Provider<BoulderProblemRepository>((
  ref,
) {
  return BoulderProblemRepositoryImpl(firestore: FirebaseFirestore.instance);
});
final _userReadRepositoryProvider = Provider<UserReadRepository>((ref) {
  return UserReadRepositoryImpl(ref.read(_userReadDataSourceProvider));
});
final _userUpdateRepositoryProvider = Provider<UserUpdateRepository>((ref) {
  return UserUpdateRepositoryImpl(ref.read(_userUpdateDataSourceProvider));
});
final _boulderProblemReadRepositoryProvider =
    Provider<BoulderProblemReadRepository>((ref) {
      return BoulderProblemReadRepositoryImpl(
        ref.read(_boulderProblemReadDataSourceProvider),
      );
    });
final _boulderProblemCreateRepositoryProvider =
    Provider<BoulderProblemCreateRepository>((ref) {
      return BoulderProblemCreateRepositoryImpl(
        ref.read(_boulderProblemCreateDataSourceProvider),
      );
    });
final _boulderProblemUpdateRepositoryProvider =
    Provider<BoulderProblemUpdateRepository>((ref) {
      return BoulderProblemUpdateRepositoryImpl(
        ref.read(_boulderProblemUpdateDataSourceProvider),
      );
    });
final _boulderProblemDeleteRepositoryProvider =
    Provider<BoulderProblemDeleteRepository>((ref) {
      return BoulderProblemDeleteRepositoryImpl(
        ref.read(_boulderProblemDeleteDataSourceProvider),
      );
    });

// Usecase Providers
final gymUsecaseProvider = Provider<GymUsecase>((ref) {
  return GymUsecaseImpl(ref.read(_gymRepositoryProvider));
});
final cameraUsecaseProvider = Provider<CameraUsecase>((ref) {
  return CameraUsecaseImpl(ref.read(_cameraRepositoryProvider));
});
final permissionUsecaseProvider = Provider<PermissionUsecase>((ref) {
  return PermissionUsecaseImpl(ref.read(_permissionRepositoryProvider));
});
final cameraInitializerUsecaseProvider = Provider<CameraInitializerUsecase>((
  ref,
) {
  return CameraInitializerUsecaseImpl(
    ref.read(_cameraInitializerRepositoryProvider),
  );
});
final galleryUsecaseProvider = Provider<GalleryUsecase>((ref) {
  return GalleryUsecaseImpl(ref.read(_galleryRepositoryProvider));
});
final saveUserInfoUsecaseProvider = Provider<SaveUserInfoUsecase>((ref) {
  return SaveUserInfoUsecaseImpl(ref.read(_userInfoRemoteRepositoryProvider));
});
final marketingAgreementUseCaseProvider = Provider<MarketingAgreementUseCase>((
  ref,
) {
  return MarketingAgreementUseCaseImpl(
    ref.read(_userInfoRemoteRepositoryProvider),
  );
});
final videoProcessorUsecaseProvider = Provider<VideoProcessorUsecase>((ref) {
  return VideoProcessorUsecaseImpl(ref.read(videoProcessorRepositoryProvider));
});
final bannerUsecaseProvider = Provider<BannerUsecase>((ref) {
  return BannerUsecaseImpl(ref.read(_bannerRepositoryProvider));
});
final userInfoUsecaseProvider = Provider<UserInfoUseCase>((ref) {
  return UserInfoUseCaseImpl(ref.read(_userReadRepositoryProvider));
});
final userInfoUpdateUsecaseProvider = Provider<UserInfoUpdateUsecase>((ref) {
  return UserInfoUpdateUsecaseImpl(ref.read(_userUpdateRepositoryProvider));
});
final userProfileImageUpdateUsecaseProvider =
    Provider<UserProfileImageUpdateUsecase>((ref) {
      return UserProfileImageUpdateUsecaseImpl(
        ref.read(_userUpdateRepositoryProvider),
      );
    });
final getBoulderProblemsUsecaseProvider = Provider<GetBoulderProblemsUsecase>((
  ref,
) {
  return GetBoulderProblemsUsecaseImpl(
    ref.read(_boulderProblemReadRepositoryProvider),
  );
});
final createBoulderProblemUsecaseProvider =
    Provider<CreateBoulderProblemUsecase>((ref) {
      return CreateBoulderProblemUsecaseImpl(
        ref.read(_boulderProblemCreateRepositoryProvider),
      );
    });
final createBoulderProblemsUsecaseProvider =
    Provider<CreateBoulderProblemsUsecase>((ref) {
      return CreateBoulderProblemsUsecaseImpl(
        ref.read(_boulderProblemCreateRepositoryProvider),
      );
    });
final updateBoulderProblemUsecaseProvider =
    Provider<UpdateBoulderProblemUsecase>((ref) {
      return UpdateBoulderProblemUsecaseImpl(
        ref.read(_boulderProblemUpdateRepositoryProvider),
      );
    });
final deleteBoulderProblemUsecaseProvider =
    Provider<DeleteBoulderProblemUsecase>((ref) {
      return DeleteBoulderProblemUsecaseImpl(
        ref.read(_boulderProblemDeleteRepositoryProvider),
      );
    });
