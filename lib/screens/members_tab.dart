//members_tab.dart
import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/models/chore.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/widgets/member_card.dart';
import 'add_member_screen.dart';
import 'edit_member_screen.dart';

class MembersTab extends StatefulWidget {
  final VoidCallback onLogout;

  const MembersTab({
    super.key,
    required this.onLogout,
  });

  @override
  State<MembersTab> createState() => _MembersTabState();
}

class _MembersTabState extends State<MembersTab> {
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

  int _calculateMemberPoints(String memberId) {
    return _chores
        .where((chore) => !chore.done && chore.assignedToMemberId == memberId)
        .fold(0, (sum, chore) => sum + chore.difficultyPoints);
  }

  Future<void> _deleteMember(Member member) async {
    final hasAssignedChores = _chores.any((chore) => chore.assignedToMemberId == member.id);

    if (hasAssignedChores) {
      await showCupertinoDialog(
        context: context,
        builder: (context) => CupertinoAlertDialog(
          title: const Text('Cannot Delete Member'),
          content: Text(
            '${member.name} still has assigned chores. Please reassign or delete those chores first.',
          ),
          actions: [
            CupertinoDialogAction(
              child: const Text('OK'),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
      return;
    }

    await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to delete "${member.name}"?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              final members = List<Member>.from(_members)
                ..removeWhere((m) => m.id == member.id);

              await _storage.saveMembers(members);

              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  Future<void> _editMember(Member member) async {
    await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => EditMemberScreen(
          member: member,
          onMemberUpdated: _loadData,
        ),
      ),
    );
  }

  Future<void> _addMember() async {
    await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => AddMemberScreen(onMemberAdded: _loadData),
      ),
    );
  }

  // ---------------- UI helpers ----------------
  Widget _reminderBanner({
    required IconData icon,
    required String title,
    required String message,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 10, 16, 8),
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
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14.5,
                  ),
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
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                      ),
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

  Widget _emptyState(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(26),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              CupertinoIcons.person_2,
              size: 64,
              color: CupertinoColors.systemGrey3,
            ),
            const SizedBox(height: 14),
            Text(
              'No members yet',
              style: CupertinoTheme.of(context).textTheme.navTitleTextStyle.copyWith(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Add the people in your household first. Then you can assign chores to them.',
              style: TextStyle(
                color: CupertinoColors.secondaryLabel,
                fontSize: 14,
                height: 1.25,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 14),
            CupertinoButton.filled(
              onPressed: _addMember,
              borderRadius: BorderRadius.circular(12),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: const Text(
                'Add your first member',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Reminders (beginner friendly)
    final Widget topBanner;
    if (_members.isEmpty) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.lightbulb,
        title: 'Quick tip',
        message: 'Start by adding members. You can’t assign chores without them.',
        actionText: 'Add member',
        onAction: _addMember,
      );
    } else if (_members.length == 1) {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.person_badge_plus,
        title: 'Add one more member',
        message:
            'Adding at least 2 members helps ChoreFair balance chores more fairly.',
        actionText: 'Add another member',
        onAction: _addMember,
      );
    } else {
      topBanner = _reminderBanner(
        icon: CupertinoIcons.checkmark_seal,
        title: 'You’re set!',
        message:
            'Now you can start creating chores and assigning them to your members.',
      );
    }

    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Members'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: _addMember,
              child: const Icon(CupertinoIcons.add_circled, size: 24),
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
        child: Column(
          children: [
            // ✅ Reminder banner at top
            topBanner,

            // ✅ Content
            Expanded(
              child: _members.isEmpty
                  ? _emptyState(context)
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: _members.length,
                      itemBuilder: (context, index) {
                        final member = _members[index];
                        final points = _calculateMemberPoints(member.id);
                        final assignedChores =
                            _chores.where((c) => c.assignedToMemberId == member.id).length;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: MemberCard(
                            member: member,
                            points: points,
                            assignedChores: assignedChores,
                            onDelete: () => _deleteMember(member),
                            onEdit: () => _editMember(member),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
