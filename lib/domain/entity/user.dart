import 'package:weclimb_revive/domain/entity/boulder_problem.dart';

class User {
  final bool marketingAggrement;
  final String userName;
  final String uid;
  final String? profileImageUrl;
  final int? height;
  final int? armReach;
  final List<String>? favoriteGyms;
  final String userRole;
  final String? fcmToken;
  final DateTime lastModified;
  final DateTime creationDate;
  final String? homeGym;
  final List<BoulderProblem>? recordedProblems;

  User({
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

  User copyWith({
    bool? marketingAggrement,
    String? name,
    String? uid,
    String? profileImageUrl,
    int? height,
    int? armReach,
    List<String>? favoriteGyms,
    String? userRole,
    String? fcmToken,
    DateTime? lastModified,
    DateTime? creationDate,
    String? homeGym,
    List<BoulderProblem>? recordedProblems,
  }) {
    return User(
      marketingAggrement: marketingAggrement ?? this.marketingAggrement,
      userName: name ?? this.userName,
      uid: uid ?? this.uid,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      height: height ?? this.height,
      armReach: armReach ?? this.armReach,
      favoriteGyms: favoriteGyms ?? this.favoriteGyms,
      userRole: userRole ?? this.userRole,
      fcmToken: fcmToken ?? this.fcmToken,
      lastModified: lastModified ?? this.lastModified,
      creationDate: creationDate ?? this.creationDate,
      homeGym: homeGym ?? this.homeGym,
      recordedProblems: recordedProblems ?? this.recordedProblems,
    );
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      marketingAggrement: json['marketingAggrement'],
      userName: json['name'],
      uid: json['uid'],
      profileImageUrl: json['profileImageUrl'],
      height: json['height'],
      armReach: json['armReach'],
      favoriteGyms: json['favoriteGyms'],
      userRole: json['userRole'],
      fcmToken: json['fcmToken'],
      lastModified: json['lastModified'],
      creationDate: json['creationDate'],
      homeGym: json['homeGym'],
      recordedProblems: json['recordedProblems'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'marketingAggrement': marketingAggrement,
      'name': userName,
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
}
