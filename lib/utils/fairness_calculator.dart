import 'package:chorefair/models/member.dart';
import 'package:chorefair/models/chore.dart';

class FairnessCalculator {
  static Map<String, dynamic> computeFairnessScore(
    List<Member> members,
    List<Chore> chores,
  ) {
    // Arithmetic operators: sum, max, min, average
    if (members.isEmpty || chores.isEmpty) {
      return {
        'score': 100,
        'reason': 'No chores yet or no members assigned',
        'breakdown': 'Perfect balance: 100',
        'memberLoads': <String, int>{},
      };
    }

    // Calculate load for each member (sum of difficulty points of pending chores)
    final Map<String, int> memberLoads = {};

    // Initialize all members with 0 load
    for (final member in members) {
      memberLoads[member.id] = 0;
    }

    // Add load from pending chores
    for (final chore in chores) {
      if (!chore.done) {
        final memberId = chore.assignedToMemberId;
        if (memberLoads.containsKey(memberId)) {
          memberLoads[memberId] = memberLoads[memberId]! + chore.difficultyPoints;
        }
      }
    }

    // Find max and min loads
    final loads = memberLoads.values.toList();
    if (loads.isEmpty) {
      return {
        'score': 100,
        'reason': 'No pending chores assigned',
        'breakdown': 'Perfect balance: 100',
        'memberLoads': memberLoads,
      };
    }

    final maxLoad = loads.reduce((a, b) => a > b ? a : b);
    final minLoad = loads.reduce((a, b) => a < b ? a : b);
    final averageLoad = loads.reduce((a, b) => a + b) / loads.length;

    // Calculate imbalance penalty
    final imbalance = maxLoad - minLoad;
    int score = 100 - (imbalance * 10);
    score = score.clamp(0, 100);

    // Prepare breakdown text
    final maxMember = members.firstWhere(
      (m) => memberLoads[m.id] == maxLoad,
      orElse: () => members.isNotEmpty ? members.first : Member(id: '', name: 'None', iconKey: ''),
    );

    final minMember = members.firstWhere(
      (m) => memberLoads[m.id] == minLoad,
      orElse: () => members.isNotEmpty ? members.first : Member(id: '', name: 'None', iconKey: ''),
    );

    String reason = 'Highest load: ${maxMember.name} ($maxLoad pts), '
                   'Lowest load: ${minMember.name} ($minLoad pts)';
    String breakdown = 'Imbalance: $imbalance → Score: 100 - ($imbalance × 10) = $score';

    // Log to console for demo evidence
    print('=== FAIRNESS CALCULATION ===');
    print('Total chores: ${chores.length}');
    print('Total members: ${members.length}');
    print('Pending chores: ${chores.where((c) => !c.done).length}');
    print('Member loads: $memberLoads');
    print('Max: $maxLoad, Min: $minLoad, Average: ${averageLoad.toStringAsFixed(1)}');
    print('Imbalance: $imbalance');
    print('Score: $score');
    print('Reason: $reason');
    print('============================');

    return {
      'score': score,
      'reason': reason,
      'breakdown': breakdown,
      'memberLoads': memberLoads,
      'maxLoad': maxLoad,
      'minLoad': minLoad,
      'averageLoad': averageLoad,
    };
  }

  static String suggestRebalance(List<Member> members, List<Chore> chores) {
    final result = computeFairnessScore(members, chores);
    final Map<String, dynamic> memberLoadsDynamic = result['memberLoads'] as Map<String, dynamic>;

    // Convert dynamic map to Map<String, int>
    final Map<String, int> memberLoads = {};
    memberLoadsDynamic.forEach((key, value) {
      if (value is int) {
        memberLoads[key] = value;
      }
    });

    if (memberLoads.isEmpty) {
      return 'Add some chores to get suggestions';
    }

    // Find highest and lowest load members
    String? highestMemberId;
    String? lowestMemberId;
    int highestLoad = -1;
    int lowestLoad = 9999;

    memberLoads.forEach((memberId, load) {
      if (load > highestLoad) {
        highestLoad = load;
        highestMemberId = memberId;
      }
      if (load < lowestLoad) {
        lowestLoad = load;
        lowestMemberId = memberId;
      }
    });

    if (highestMemberId == null || lowestMemberId == null || highestLoad == lowestLoad) {
      return 'Workload is already balanced!';
    }

    // Find a chore from highest load member to move
    final pendingChores = chores.where((c) => !c.done).toList();
    final choreToMove = pendingChores.firstWhere(
      (chore) => chore.assignedToMemberId == highestMemberId,
      orElse: () => pendingChores.isNotEmpty ? pendingChores[0] : Chore(
        id: '',
        title: '',
        difficultyPoints: 0,
        assignedToMemberId: '',
        category: '',
      ),
    );

    if (choreToMove.id.isEmpty) {
      return 'No pending chores to rebalance';
    }

    final highestMember = members.firstWhere((m) => m.id == highestMemberId);
    final lowestMember = members.firstWhere((m) => m.id == lowestMemberId);

    return 'Move "${choreToMove.title}" (${choreToMove.difficultyPoints} pts) '
           'from ${highestMember.name} to ${lowestMember.name} '
           'to reduce imbalance by ${choreToMove.difficultyPoints} points.';
  }
}