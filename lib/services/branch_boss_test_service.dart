// Final test of a branch (Vorhang and Ursprung), one row per branch.

import 'package:flutter/foundation.dart' show kDebugMode, debugPrint;
import 'package:supabase_flutter/supabase_flutter.dart';

import 'lektion_fragen.dart';

class BossTest {
  final String id;
  final String branch;
  final String title;
  final String? description;
  final List<LektionsFrage> questions;
  final int passPct;
  final int xpReward;
  const BossTest({
    required this.id,
    required this.branch,
    required this.title,
    required this.description,
    required this.questions,
    required this.passPct,
    required this.xpReward,
  });

  factory BossTest.fromJson(Map<String, dynamic> j) => BossTest(
        id: '${j['id'] ?? ''}',
        branch: j['branch'] as String? ?? '',
        title: j['title'] as String? ?? '',
        description: j['description'] as String?,
        questions: leseFragen(j['questions']),
        passPct: (j['pass_pct'] as num?)?.toInt() ?? 80,
        xpReward: (j['xp_reward'] as num?)?.toInt() ?? 300,
      );

  BossTest mitFragen(List<LektionsFrage> fragen) => BossTest(
        id: id,
        branch: branch,
        title: title,
        description: description,
        questions: fragen,
        passPct: passPct,
        xpReward: xpReward,
      );
}

class BossAttemptResult {
  final bool passed;
  final int scorePct;
  final int correctCount;
  final int totalCount;
  const BossAttemptResult({
    required this.passed,
    required this.scorePct,
    required this.correctCount,
    required this.totalCount,
  });
}

class BranchBossTestService {
  BranchBossTestService._();
  static final instance = BranchBossTestService._();

  SupabaseClient get _s => Supabase.instance.client;

  /// Final test of a branch. Null when there is none or it has no questions.
  /// Throws when the server cannot be reached.
  Future<BossTest?> forBranch(String branch) async {
    final res = await _s
        .from('vorhang_branch_boss_tests')
        .select()
        .eq('branch', branch)
        .maybeSingle();
    if (res == null) return null;
    final test = BossTest.fromJson(Map<String, dynamic>.from(res));
    return test.questions.isEmpty ? null : test;
  }

  /// Score of the chosen answers. The points are added by the caller.
  BossAttemptResult evaluate(BossTest test, List<int> answers) {
    if (test.questions.isEmpty || answers.length != test.questions.length) {
      return const BossAttemptResult(
          passed: false, scorePct: 0, correctCount: 0, totalCount: 0);
    }
    var correct = 0;
    for (var i = 0; i < test.questions.length; i++) {
      if (answers[i] == test.questions[i].richtig) correct++;
    }
    final pct = ((correct / test.questions.length) * 100).round();
    return BossAttemptResult(
      passed: pct >= test.passPct,
      scorePct: pct,
      correctCount: correct,
      totalCount: test.questions.length,
    );
  }

  Future<bool> recordAttempt({
    required String userId,
    required String branch,
    required BossAttemptResult result,
    Map<String, dynamic>? details,
  }) async {
    try {
      await _s.from('vorhang_branch_boss_attempts').insert({
        'user_id': userId,
        'branch': branch,
        'score_pct': result.scorePct,
        'passed': result.passed,
        'details': details ?? {},
      });
      return true;
    } catch (e) {
      if (kDebugMode) debugPrint('⚠️ BossAttempt record: $e');
      return false;
    }
  }
}
