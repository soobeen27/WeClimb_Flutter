import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 현재 다시 시도 중인 문제의 ID를 관리하는 Provider
final retryingProblemIdProvider = StateProvider<String?>((ref) => null); 
 
 