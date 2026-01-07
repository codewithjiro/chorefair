//fairness_tab.dart
import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/models/chore.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/fairness_calculator.dart';

class FairnessTab extends StatefulWidget {
  final VoidCallback onLogout;

  const FairnessTab({
    super.key,
    required this.onLogout,
  });

  @override
  State<FairnessTab> createState() => _FairnessTabState();
}

class _FairnessTabState extends State<FairnessTab> {
  final Storage _storage = Storage();
  List<Member> _members = [];
  List<Chore> _chores = [];

  @override
  void initState() {
    super.initState();
    _loadData();
    _storage.revision.addListener(_loadData);
  }

  @override
  void dispose() {
    _storage.revision.removeListener(_loadData);
    super.dispose();
  }

  void _loadData() {
    if (!mounted) return;
    setState(() {
      _members = _storage.getMembers();
      _chores = _storage.getChores();
    });
  }

  Color _getScoreColor(int score) {
    if (score >= 80) return CupertinoColors.systemGreen;
    if (score >= 60) return CupertinoColors.systemOrange;
    return CupertinoColors.systemRed;
  }

  Future<void> _showInfo(String title, String message) async {
    if (!mounted) return;
    await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
    );
  }

  /// ✅ Reassign flow:
  /// 1) choose target member
  /// 2) choose which chore to move
  Future<void> _quickReassignFlow(String fromMemberId) async {
    if (_members.length < 2) {
      await _showInfo(
        'Add another member',
        'You need at least 2 members to reassign chores.',
      );
      return;
    }

    final chores = _storage.getChores();
    final pendingChores =
        chores.where((c) => !c.done && c.assignedToMemberId == fromMemberId).toList();

    if (pendingChores.isEmpty) {
      await _showInfo(
        'No chores to reassign',
        'This member has no pending chores right now.',
      );
      return;
    }

    // 1) choose target member
    final targets = _members.where((m) => m.id != fromMemberId).toList();
    final selectedTarget = await showCupertinoModalPopup<Member>(
      context: context,
      builder: (context) {
        return CupertinoActionSheet(
          title: const Text('Reassign to who?'),
          message: const Text('Select the member who will receive the chore.'),
          actions: targets.map((m) {
            return CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, m),
              child: Text(m.name),
            );
          }).toList(),
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        );
      },
    );
    if (selectedTarget == null) return;

    // 2) choose which chore
    final selectedChore = await showCupertinoModalPopup<Chore>(
      context: context,
      builder: (context) {
        return CupertinoActionSheet(
          title: const Text('Select a chore'),
          message: Text('Move 1 chore to ${selectedTarget.name}:'),
          actions: pendingChores.map((chore) {
            return CupertinoActionSheetAction(
              onPressed: () => Navigator.pop(context, chore),
              child: Text('${chore.title} (${chore.difficultyPoints} pts)'),
            );
          }).toList(),
          cancelButton: CupertinoActionSheetAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
        );
      },
    );
    if (selectedChore == null) return;

    // apply reassignment
    final index = chores.indexWhere((c) => c.id == selectedChore.id);
    if (index == -1) return;

    chores[index] = selectedChore.copyWith(assignedToMemberId: selectedTarget.id);
    await _storage.saveChores(chores);

    await _showInfo(
      'Success',
      'Moved "${selectedChore.title}" to ${selectedTarget.name}.',
    );
  }

  // ---------------- Beginner-friendly UI helpers ----------------
  Widget _reminderBanner({
    required IconData icon,
    required String title,
    required String message,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBlue.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: CupertinoColors.systemBlue.withOpacity(0.20),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: CupertinoColors.systemBlue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, size: 18, color: CupertinoColors.systemBlue),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: const TextStyle(
                    color: CupertinoColors.secondaryLabel,
                    fontSize: 13.5,
                    height: 1.25,
                  ),
                ),
                if (actionText != null && onAction != null) ...[
                  const SizedBox(height: 8),
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    onPressed: onAction,
                    child: Text(
                      actionText,
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _suggestionCard(String text) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: CupertinoColors.systemYellow.withOpacity(0.18),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              CupertinoIcons.lightbulb,
              color: CupertinoColors.systemYellow,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Suggestion',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14.5),
                ),
                const SizedBox(height: 4),
                Text(
                  text,
                  style: const TextStyle(
                    color: CupertinoColors.secondaryLabel,
                    fontSize: 13.5,
                    height: 1.25,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _simpleCard(BuildContext context, String text) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          text,
          style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                color: CupertinoColors.secondaryLabel,
              ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pendingCount = _chores.where((c) => !c.done).length;
    final doneCount = _chores.where((c) => c.done).length;

    final scoreResult = FairnessCalculator.computeFairnessScore(_members, _chores);
    final score = scoreResult['score'] as int;
    final reason = scoreResult['reason'] as String;
    final breakdown = scoreResult['breakdown'] as String;

    // member loads
    final Map<String, dynamic> memberLoadsDynamic =
        scoreResult['memberLoads'] as Map<String, dynamic>;

    final memberIds = _members.map((m) => m.id).toSet();
    final Map<String, int> memberLoads = {};

    memberLoadsDynamic.forEach((key, value) {
      if (value is int && memberIds.contains(key)) memberLoads[key] = value;
    });

    for (final m in _members) {
      memberLoads.putIfAbsent(m.id, () => 0);
    }

    final loadList = memberLoads.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // ---------------- Reminders + suggestions logic ----------------
    Widget topBanner;
    String suggestionText;

    if (_members.isEmpty) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.person_badge_plus,
        title: 'Start here',
        message: 'Add members first so chores can be assigned and tracked fairly.',
      );
      suggestionText = 'Go to the Members tab and add at least 2 members.';
    } else if (_members.length == 1) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.person_2,
        title: 'Add one more member',
        message: 'Fairness works best with at least 2 members so chores can be balanced.',
      );
      suggestionText = 'Add another member, then create chores and assign them.';
    } else if (_chores.isEmpty) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.square_list,
        title: 'No chores yet',
        message: 'Create chores first. The fairness score is based on pending chores and their points.',
      );
      suggestionText = 'Go to Chores tab, tap +, then assign chores to members.';
    } else if (pendingCount == 0 && doneCount > 0) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.check_mark_circled_solid,
        title: 'All caught up!',
        message: 'There are no pending chores right now. Add new chores when needed.',
      );
      suggestionText = 'Add a new chore if you want the score to update based on workload.';
    } else {
      // normal case
      topBanner = _reminderBanner(
        icon: CupertinoIcons.chart_bar,
        title: 'Tip',
        message: 'If one person has a higher workload, tap “Reassign to balance” to move a chore.',
      );

      if (score >= 80) {
        suggestionText = 'Great balance! Keep assigning chores evenly to maintain this score.';
      } else if (score >= 60) {
        suggestionText =
            'Almost balanced. Try moving 1 small chore from the busiest member to the least busy member.';
      } else {
        suggestionText =
            'Workload looks uneven. Move 1–2 chores from the busiest member to the least busy member.';
      }
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Fairness Score'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _loadData,
              child: const Icon(CupertinoIcons.refresh, size: 24),
            ),
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: widget.onLogout,
              child: const Icon(CupertinoIcons.square_arrow_right, size: 24),
            ),
          ],
        ),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ✅ reminders
              topBanner,

              // ✅ suggestion card
              _suggestionCard(suggestionText),

              // Score card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBackground,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: CupertinoColors.systemGrey.withOpacity(0.10),
                      blurRadius: 12,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      'Fairness Score',
                      style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                            fontSize: 16,
                            color: CupertinoColors.secondaryLabel,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$score/100',
                      style: CupertinoTheme.of(context).textTheme.navLargeTitleTextStyle.copyWith(
                            fontSize: 48,
                            fontWeight: FontWeight.w800,
                            color: _getScoreColor(score),
                          ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      height: 12,
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemGroupedBackground,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: FractionallySizedBox(
                        alignment: Alignment.centerLeft,
                        widthFactor: (score / 100).clamp(0.0, 1.0),
                        child: Container(
                          decoration: BoxDecoration(
                            color: _getScoreColor(score),
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      reason,
                      textAlign: TextAlign.center,
                      style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(fontSize: 15),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      breakdown,
                      textAlign: TextAlign.center,
                      style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                            fontSize: 13,
                            color: CupertinoColors.secondaryLabel,
                          ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              Text(
                'Member Workload',
                style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
              ),
              const SizedBox(height: 12),

              if (_members.isEmpty)
                _simpleCard(context, 'No members yet. Add members first.')
              else if (_chores.isEmpty)
                _simpleCard(context, 'No chores yet. Create chores to see workload.')
              else if (loadList.isEmpty)
                _simpleCard(context, 'No pending chores assigned.')
              else
                ...loadList.map((entry) {
                  final member = _members.firstWhere(
                    (m) => m.id == entry.key,
                    orElse: () => Member(id: '', name: 'Unknown', iconKey: 'person.circle'),
                  );

                  final canReassign = entry.value > 0 && _members.length >= 2;

                  return Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: CupertinoColors.systemBackground,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          CupertinoIcons.person_circle,
                          size: 34,
                          color: CupertinoColors.systemBlue,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                member.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              if (canReassign)
                                CupertinoButton(
                                  padding: EdgeInsets.zero,
                                  alignment: Alignment.centerLeft,
                                  onPressed: () => _quickReassignFlow(member.id),
                                  child: const Text(
                                    'Reassign to balance',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: CupertinoColors.systemBlue,
                                    ),
                                  ),
                                )
                              else if (_members.length < 2)
                                const Text(
                                  'Add another member to rebalance',
                                  style: TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel),
                                )
                              else
                                const Text(
                                  'No pending chores',
                                  style: TextStyle(fontSize: 12, color: CupertinoColors.secondaryLabel),
                                ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: entry.value == 0
                                ? CupertinoColors.systemGreen.withOpacity(0.12)
                                : entry.value <= 5
                                    ? CupertinoColors.systemBlue.withOpacity(0.12)
                                    : CupertinoColors.systemRed.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${entry.value} pts',
                            style: TextStyle(
                              color: entry.value == 0
                                  ? CupertinoColors.systemGreen
                                  : entry.value <= 5
                                      ? CupertinoColors.systemBlue
                                      : CupertinoColors.systemRed,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
            ],
          ),
        ),
      ),
    );
  }
}
