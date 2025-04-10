import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:weclimb_revive/domain/entity/banner.dart';

abstract class BannerDataSource {
  Future<List<Banner>> fetchBanners();
}

class BannerDataSourceImpl implements BannerDataSource {
  final FirebaseFirestore _firestore;

  BannerDataSourceImpl(this._firestore);

  @override
  Future<List<Banner>> fetchBanners() async {
    try {
      if (_firestore == null) {
        throw Exception('Firestore가 초기화되지 않았습니다.');
      }

      final collection = _firestore.collection('Banners');
      final snapshot = await collection.get().timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('데이터 가져오기 시간 초과');
        },
      );

      if (snapshot.docs.isEmpty) {
        return [];
      }

      final banners =
          snapshot.docs.map((doc) {
            final data = doc.data() as Map<String, dynamic>;
            try {
              return Banner.fromJson({'id': doc.id, ...data});
            } catch (e) {
              rethrow;
            }
          }).toList();
      return banners;
    } catch (e, stack) {
      print('배너 데이터 가져오기 실패:');
      print('에러: $e');
      print('스택 트레이스: $stack');
      rethrow;
    }
  }
}
