class ClimbingGym {
  final String id;
  final String name;
  final String address;
  final List<Map<String, String>> fees;
  final String? imageUrl;
  final String? profileImageUrl;
  final String? description;
  final List<Map<String, dynamic>> grades;
  final DateTime selectedTime;  // 암장 선택 시점의 시간
  final String? instagramLink;  // 인스타그램 링크 추가
  final String? naverMap;  // 네이버 맵 링크 추가
  final Map<String, String>? hours;  // 요일별 운영시간을 저장하는 Map
  final bool? shower;  // 샤워실 유무
  final bool? footWasher;  // 세족실 유무
  final String? parking;  // 주차장 정보
  final Map<String, dynamic>? systemBoard;  // 시스템 보드 정보

  ClimbingGym({
    required this.id,
    required this.name,
    required this.address,
    required this.fees,
    this.imageUrl,
    this.profileImageUrl,
    this.description,
    this.grades = const [],
    this.instagramLink,
    this.naverMap,
    this.hours,
    this.shower,
    this.footWasher,
    this.parking,
    this.systemBoard,
    DateTime? selectedTime,
  }) : selectedTime = selectedTime ?? DateTime.now();  // 기본값으로 현재 시간 사용

  ClimbingGym copyWith({
    String? id,
    String? name,
    String? address,
    String? profileImageUrl,
    String? description,
    String? instagramLink,
    String? naverMap,
    Map<String, String>? hours,
    bool? shower,
    bool? footWasher,
    String? parking,
    Map<String, dynamic>? systemBoard,
    DateTime? selectedTime,
  }) {
    return ClimbingGym(
      id: id ?? this.id,
      name: name ?? this.name,
      address: address ?? this.address,
      fees: this.fees,
      imageUrl: this.imageUrl,
      profileImageUrl: profileImageUrl ?? this.profileImageUrl,
      description: description ?? this.description,
      grades: this.grades,
      instagramLink: instagramLink ?? this.instagramLink,
      naverMap: naverMap ?? this.naverMap,
      hours: hours ?? this.hours,
      shower: shower ?? this.shower,
      footWasher: footWasher ?? this.footWasher,
      parking: parking ?? this.parking,
      systemBoard: systemBoard ?? this.systemBoard,
      selectedTime: selectedTime ?? this.selectedTime,
    );
  }

  // 주소를 간단한 지역명으로 변환
  String get formattedLocation {
    final addressParts = address.split(' ');
    if (addressParts.isEmpty) return address;

    // 서울특별시 -> 서울 ㅇㅇ구
    if (addressParts[0].contains('서울')) {
      if (addressParts.length > 1) {
        return '서울 ${addressParts[1]}';
      }
      return '서울';
    }

    // 경기도 -> 경기 ㅇㅇ시
    if (addressParts[0].contains('경기')) {
      if (addressParts.length > 1) {
        return '경기 ${addressParts[1]}';
      }
      return '경기';
    }

    // 인천광역시 -> 인천 ㅇㅇ구
    if (addressParts[0].contains('인천')) {
      if (addressParts.length > 1) {
        return '인천 ${addressParts[1]}';
      }
      return '인천';
    }

    // 그 외 지역은 첫 두 단어만 사용
    if (addressParts.length > 1) {
      String firstPart = addressParts[0].replaceAll('광역시', '')
                                      .replaceAll('특별시', '')
                                      .replaceAll('특별자치시', '')
                                      .replaceAll('특별자치도', '');
      return '$firstPart ${addressParts[1]}';
    }

    return addressParts[0];
  }

  factory ClimbingGym.fromJson(Map<String, dynamic> json) {
    print('Converting JSON to ClimbingGym: $json');

    final profileImageUrl = json['profileImageURL'];
    final instagramLink = json['instagramLink'];
    final naverMap = json['naverMap'];
    
    // hours 데이터 변환
    Map<String, String>? hours;
    if (json['hours'] != null && json['hours'] is Map) {
      hours = Map<String, String>.from(json['hours']);
    }
    
    print('Hours from Firestore: $hours');

    // grade 데이터 처리
    List<Map<String, dynamic>> gradeList = [];
    final gradeData = json['grade'];
    
    if (gradeData != null) {
      print('Grade data type: ${gradeData.runtimeType}');
      
      if (gradeData is List) {
        // List인 경우 각 항목을 변환
        gradeList = gradeData.map((color) => {
          'name': color.toString(),
          'color': color,
        }).toList();
      } else if (gradeData is String) {
        // String인 경우 쉼표나 공백으로 분리하여 처리
        final colors = gradeData.split(RegExp(r'[,\s]+'))
          .where((s) => s.isNotEmpty)
          .toList();
        gradeList = colors.map((color) => {
          'name': color,
          'color': color,
        }).toList();
      }
    }
    
    print('Converting grade list: $gradeList');

    return ClimbingGym(
      id: json['id'] ?? '',
      name: json['gymName'] ?? json['id'] ?? '',
      address: json['address'] ?? '',
      fees: (json['fees'] as List<dynamic>?)
          ?.map((fee) => {
                'name': fee['name'] as String? ?? '',
                'price': fee['price'] as String? ?? '',
                'detail': fee['detail'] as String? ?? '',
              })
          .toList() ??
          [],
      imageUrl: json['imageUrl'],
      profileImageUrl: profileImageUrl,
      description: json['description'],
      grades: gradeList,
      instagramLink: instagramLink,
      naverMap: naverMap,
      hours: hours,
      shower: json['shower'] as bool?,
      footWasher: json['footWasher'] as bool?,
      parking: json['parking'] as String?,
      systemBoard: json['systemBoard'] as Map<String, dynamic>?,
    );
  }

  // 난이도 색상 가져오기
  String? getGradeColor(String gradeName) {
    if (grades.isEmpty) return null;
    
    try {
      // 일치하는 난이도 찾기
      for (var grade in grades) {
        if (grade['name'].toString() == gradeName) {
          return grade['color']?.toString();
        }
      }
      return null;  // 일치하는 난이도가 없는 경우
    } catch (e) {
      print('getGradeColor 에러: $e');
      return null;
    }
  }
} 