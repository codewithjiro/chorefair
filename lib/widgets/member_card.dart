import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/member.dart';

class MemberCard extends StatelessWidget {
  final Member member;
  final int points;
  final int assignedChores;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const MemberCard({
    super.key,
    required this.member,
    required this.points,
    required this.assignedChores,
    required this.onDelete,
    required this.onEdit,
  });

  IconData _getIconFromKey(String key) {
    switch (key) {
      case 'person.circle':
        return CupertinoIcons.person_circle;
      case 'person.circle.fill':
        return CupertinoIcons.person_circle_fill;
      case 'person.2':
        return CupertinoIcons.person_2;
      case 'person.2.fill':
        return CupertinoIcons.person_2_fill;
      case 'person.3':
        return CupertinoIcons.person_3;
      case 'person.3.fill':
        return CupertinoIcons.person_3_fill;
      case 'person.badge.plus':
        return CupertinoIcons.person_badge_plus;
      case 'person.badge.minus':
        return CupertinoIcons.person_badge_minus;
      case 'person.crop.circle':
        return CupertinoIcons.person_crop_circle;
      case 'person.crop.circle.fill':
        return CupertinoIcons.person_crop_circle_fill;
      default:
        return CupertinoIcons.person_circle;
    }
  }

  Color _getPointsColor(int points) {
    if (points == 0) return CupertinoColors.systemGreen;
    if (points <= 5) return CupertinoColors.systemBlue;
    if (points <= 10) return CupertinoColors.systemOrange;
    return CupertinoColors.systemRed;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onEdit, // buong card tap = edit
      child: Container(
        decoration: BoxDecoration(
          color: CupertinoColors.systemBackground,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: CupertinoColors.systemGrey.withOpacity(0.2),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              // Icon
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: CupertinoColors.systemBlue.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  _getIconFromKey(member.iconKey),
                  size: 32,
                  color: CupertinoColors.systemBlue,
                ),
              ),
              const SizedBox(width: 16),

              // Member Info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      member.name,
                      style: CupertinoTheme.of(context)
                          .textTheme
                          .textStyle
                          .copyWith(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Assigned chores: $assignedChores',
                      style: CupertinoTheme.of(context)
                          .textTheme
                          .textStyle
                          .copyWith(
                            fontSize: 14,
                            color: CupertinoColors.secondaryLabel,
                          ),
                    ),
                  ],
                ),
              ),

              // Points
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: _getPointsColor(points).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$points pts',
                  style: TextStyle(
                    color: _getPointsColor(points),
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),

              // Delete Button (hindi magti-trigger ng onEdit)
              const SizedBox(width: 12),
              GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onDelete,
                child: const Padding(
                  padding: EdgeInsets.all(6),
                  child: Icon(
                    CupertinoIcons.trash,
                    size: 20,
                    color: CupertinoColors.systemRed,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
