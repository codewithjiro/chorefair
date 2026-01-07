import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/chore.dart';
import 'package:chorefair/models/member.dart';

class ChoreCard extends StatelessWidget {
  final Chore chore;
  final List<Member> members;
  final VoidCallback onToggleDone;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ChoreCard({
    super.key,
    required this.chore,
    required this.members,
    required this.onToggleDone,
    required this.onDelete,
    required this.onEdit,
  });

  IconData _getCupertinoIconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'laundry':
        return CupertinoIcons.bag;
      case 'dishes':
        return CupertinoIcons.drop;
      case 'cleaning':
        return CupertinoIcons.house;
      case 'groceries':
        return CupertinoIcons.cart;
      case 'cooking':
        return CupertinoIcons.flame;
      case 'trash':
        return CupertinoIcons.trash;
      case 'gardening':
        return CupertinoIcons.paw;
      case 'other':
        return CupertinoIcons.square_list;
      default:
        return CupertinoIcons.house;
    }
  }

  Color _getColorForPoints(int points) {
    switch (points) {
      case 1:
        return CupertinoColors.systemGreen;
      case 2:
        return CupertinoColors.systemTeal;
      case 3:
        return CupertinoColors.systemBlue;
      case 4:
        return CupertinoColors.systemOrange;
      case 5:
        return CupertinoColors.systemRed;
      default:
        return CupertinoColors.systemBlue;
    }
  }

  Widget _iconPill({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return CupertinoButton(
      padding: EdgeInsets.zero,
      minSize: 0,
      onPressed: onPressed,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: CupertinoColors.systemBackground.withOpacity(0.9),
          borderRadius: BorderRadius.circular(999),
        ),
        child: Center(
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }

  Future<bool> _confirmToggleDone(BuildContext context) async {
    final bool isMarkingDone = !chore.done;

    final result = await showCupertinoDialog<bool>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(isMarkingDone ? 'Mark as done?' : 'Mark as not done?'),
        content: Text(
          isMarkingDone
              ? 'Are you sure you want to mark "${chore.title}" as completed?'
              : 'Do you want to move "${chore.title}" back to pending?',
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: isMarkingDone, // red if marking done
            onPressed: () => Navigator.pop(context, true),
            child: Text(isMarkingDone ? 'Yes, Done' : 'Yes, Undo'),
          ),
        ],
      ),
    );

    return result ?? false;
  }

  Future<void> _handleToggleDone(BuildContext context) async {
    final ok = await _confirmToggleDone(context);
    if (!ok) return;

    onToggleDone();
  }

  @override
  Widget build(BuildContext context) {
    final assignedMember = members.firstWhere(
      (m) => m.id == chore.assignedToMemberId,
      orElse: () => Member(id: '', name: 'Unassigned', iconKey: 'person.circle'),
    );

    final iconColor = _getColorForPoints(chore.difficultyPoints);
    final isOverdue = chore.isOverdue && !chore.done;

    return GestureDetector(
      onTap: onEdit, // tap card = edit
      behavior: HitTestBehavior.opaque,
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: CupertinoColors.systemGrey.withOpacity(0.18),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // HEADER
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: CupertinoColors.systemGroupedBackground,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(12),
                  topRight: Radius.circular(12),
                ),
              ),
              child: Row(
                children: [
                  // category icon
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      _getCupertinoIconForCategory(chore.category),
                      size: 22,
                      color: iconColor,
                    ),
                  ),
                  const SizedBox(width: 12),

                  // title
                  Expanded(
                    child: Text(
                      chore.title,
                      style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                            fontSize: 16.5,
                            fontWeight: FontWeight.w700,
                            decoration: chore.done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                            color: chore.done
                                ? CupertinoColors.secondaryLabel
                                : CupertinoColors.label,
                          ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),

                  // ✅ DONE button with confirmation
                  CupertinoButton(
                    padding: EdgeInsets.zero,
                    minSize: 0,
                    onPressed: () => _handleToggleDone(context),
                    child: Icon(
                      chore.done
                          ? CupertinoIcons.check_mark_circled_solid
                          : CupertinoIcons.circle,
                      size: 24,
                      color: chore.done
                          ? CupertinoColors.systemGreen
                          : CupertinoColors.systemGrey,
                    ),
                  ),

                  const SizedBox(width: 10),

                  // points badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: iconColor.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '${chore.difficultyPoints} pts',
                      style: TextStyle(
                        color: iconColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ),

                  // overdue badge
                  if (isOverdue) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: CupertinoColors.systemRed,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        'OVERDUE',
                        style: TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],

                  const SizedBox(width: 8),

                  // Edit + Delete buttons
                  if (!chore.done) ...[
                    _iconPill(
                      icon: CupertinoIcons.pencil,
                      color: CupertinoColors.systemBlue,
                      onPressed: onEdit,
                    ),
                    const SizedBox(width: 6),
                    _iconPill(
                      icon: CupertinoIcons.trash,
                      color: CupertinoColors.systemRed,
                      onPressed: onDelete,
                    ),
                  ],
                ],
              ),
            ),

            // BODY
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(CupertinoIcons.person, size: 16),
                      const SizedBox(width: 8),
                      Text(
                        'Assigned to:',
                        style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                              fontSize: 14.5,
                              color: CupertinoColors.secondaryLabel,
                            ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          assignedMember.name,
                          style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                                fontSize: 14.5,
                                fontWeight: FontWeight.w700,
                              ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(
                        CupertinoIcons.calendar,
                        size: 16,
                        color: isOverdue
                            ? CupertinoColors.systemRed
                            : CupertinoColors.secondaryLabel,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Due: ${chore.formattedDueDate}',
                          style: CupertinoTheme.of(context).textTheme.textStyle.copyWith(
                                fontSize: 14.5,
                                color: isOverdue
                                    ? CupertinoColors.systemRed
                                    : CupertinoColors.secondaryLabel,
                                fontWeight: isOverdue ? FontWeight.w700 : FontWeight.normal,
                              ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
