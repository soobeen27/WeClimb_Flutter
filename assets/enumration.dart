// 로그인 관련 enum
enum LoginResult { login, noName, createAccount }

enum LoginStatus { tabBar, privacyPolicy }

enum LoginType {
  google,
  apple,
  kakao,
  none;

  String get string {
    switch (this) {
      case LoginType.google:
        return "google";
      case LoginType.apple:
        return "apple";
      case LoginType.kakao:
        return "kakao";
      case LoginType.none:
        return "undefined";
    }
  }
}

enum Like {
  post,
  comment;

  String get string {
    switch (this) {
      case Like.post:
        return "posts";
      case Like.comment:
        return "comments";
    }
  }
}

// 유저 관련 에러
enum UserError {
  none,
  logout,
  noID;

  String get description {
    switch (this) {
      case UserError.none:
        return "해당 이름 유저 없음";
      case UserError.logout:
        return "로그인된 유저가 없음";
      case UserError.noID:
        return "로그인된 아이디를 찾을 수 없음";
    }
  }
}

// Post 관련 에러
enum PostError {
  none,
  mapping;

  String get description {
    switch (this) {
      case PostError.none:
        return "아무런 포스트가 없음";
      case PostError.mapping:
        return "매핑 중 오류";
    }
  }
}

enum UploadStatus { fail, success }

enum GetDocumentError { noField, failDecoding }

// 피드 타입
enum FeedType { mainFeed, myPage, userPage, filterPage }
