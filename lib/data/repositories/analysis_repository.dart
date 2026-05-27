import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/analysis_case.dart';

/// AI 분석 사례를 로컬(SharedPreferences)에 영속화하는 저장소.
class AnalysisRepository {
  static const _key = 'analysis_cases_v1';

  Future<List<AnalysisCase>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    final list = jsonDecode(raw) as List;
    return list
        .map((e) => AnalysisCase.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<AnalysisCase> cases) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = jsonEncode(cases.map((c) => c.toJson()).toList());
    await prefs.setString(_key, raw);
  }
}
