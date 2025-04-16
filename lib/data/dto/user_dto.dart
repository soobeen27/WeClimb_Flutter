import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/user.dart';
import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

class UserDTO {
  final bool marketingAggrement;
  final String userName;
  final String uid;
  final String? profileImageUrl;
  final int? height;
  final int? armReach;
  final List<String>? favoriteGyms;
  final String userRole;
  final String? fcmToken;
  final Timestamp lastModified;
  final Timestamp creationDate;
  final String? homeGym;
  final List<BoulderProblem>? recordedProblems;

  UserDTO({
    required this.marketingAggrement,
    required this.userName,
    required this.uid,
    this.profileImageUrl,
    this.height,
    this.armReach,
    this.favoriteGyms,
    required this.userRole,
    this.fcmToken,
    required this.lastModified,
    required this.creationDate,
    this.homeGym,
    this.recordedProblems,
  });

  static UserDTO fromFirestore(Map<String, dynamic> data) {
    return UserDTO(
      marketingAggrement: data['marketingAggrement'] ?? false,
      userName: data['userName'] ?? '',
      uid: data['uid'] ?? '',
      profileImageUrl: data['profileImageUrl'] as String?,
      height: data['height'] as int?,
      armReach: data['armReach'] as int?,
      favoriteGyms: data['favoriteGyms'] != null
          ? List<String>.from(data['favoriteGyms'])
          : null,
      userRole: data['userRole'] ?? 'user',
      fcmToken: data['fcmToken'] as String?,
      lastModified: data['lastModified'] ?? Timestamp.now(),
      creationDate: data['creationDate'] ?? Timestamp.now(),
      homeGym: data['homeGym'] as String?,
      recordedProblems: data['recordedProblems'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'marketingAggrement': marketingAggrement,
      'userName': userName,
      'uid': uid,
      'profileImageUrl': profileImageUrl,
      'height': height,
      'armReach': armReach,
      'favoriteGyms': favoriteGyms,
      'userRole': userRole,
      'fcmToken': fcmToken,
      'lastModified': lastModified,
      'creationDate': creationDate,
      'homeGym': homeGym,
      'recordedProblems': recordedProblems,
    };
  }

  static UserDTO fromEntity(User user) {
    return UserDTO(
      marketingAggrement: user.marketingAggrement,
      userName: user.userName,
      uid: user.uid,
      profileImageUrl: user.profileImageUrl,
      height: user.height,
      armReach: user.armReach,
      favoriteGyms: user.favoriteGyms,
      userRole: user.userRole,
      fcmToken: user.fcmToken,
      lastModified: Timestamp.fromDate(user.lastModified),
      creationDate: Timestamp.fromDate(user.creationDate),
      homeGym: user.homeGym,
      // recordedProblems: user.recordedProblems,
    );
  }

  User toEntity() {
    return User(
      marketingAggrement: marketingAggrement,
      userName: userName,
      uid: uid,
      profileImageUrl: profileImageUrl,
      height: height,
      armReach: armReach,
      favoriteGyms: favoriteGyms,
      userRole: userRole,
      fcmToken: fcmToken,
      lastModified: lastModified.toDate(),
      creationDate: creationDate.toDate(),
      homeGym: homeGym,
      // recordedProblems: recordedProblems,
    );
  }
}