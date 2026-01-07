import 'dart:ui'; // Required for blur
import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/chore.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/widgets/chore_card.dart';
import 'package:intl/intl.dart'; // Add this to pubspec.yaml for date formatting
import 'add_chore_screen.dart';
import 'edit_chore_screen.dart';

enum ChoreFilter { pending, done, overdue }

class ChoresTab extends StatefulWidget {
  final VoidCallback onLogout;

  const ChoresTab({
    super.key,
    required this.onLogout,
  });

  @override
  State<ChoresTab> createState() => _ChoresTabState();
}

class _ChoresTabState extends State<ChoresTab> {
  final Storage _storage = Storage();

  List<Chore> _chores = [];
  List<Member> _members = [];
  ChoreFilter _filter = ChoreFilter.pending;

  // Greeting State
  String _greetingName = '';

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

  Future<void> _loadData() async {
    // 1. Get Data
    final chores = _storage.getChores();
    final members = _storage.getMembers();

    // 2. Get Current User Email & Parse Name
    final email = await _storage.getCurrentUser() ?? '';
    String name = 'Friend';
    if (email.isNotEmpty) {
      // Take part before @ and capitalize first letter
      final rawName = email.split('@').first;
      if (rawName.isNotEmpty) {
        name = rawName[0].toUpperCase() + rawName.substring(1);
      }
    }

    if (!mounted) return;
    setState(() {
      _chores = chores;
      _members = members;
      _greetingName = name;
    });
  }

  Future<void> _toggleDone(Chore chore) async {
    final chores = List<Chore>.from(_chores);
    final index = chores.indexWhere((c) => c.id == chore.id);
    if (index == -1) return;

    chores[index] = chore.copyWith(done: !chore.done);
    await _storage.saveChores(chores);
  }

  void _deleteChore(Chore chore) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Chore'),
        content: Text('Are you sure you want to delete "${chore.title}"?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            onPressed: () async {
              final chores = List<Chore>.from(_chores)
                ..removeWhere((c) => c.id == chore.id);
              await _storage.saveChores(chores);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  void _editChore(Chore chore) {
    Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => EditChoreScreen(
          chore: chore,
          members: _members,
          onChoreUpdated: _loadData,
        ),
      ),
    );
  }

  Future<void> _addChore() async {
    await Navigator.push(
      context,
      CupertinoPageRoute(
        builder: (context) => AddChoreScreen(
          members: _members,
          onChoreAdded: _loadData,
        ),
      ),
    );
  }

  List<Chore> _getFilteredChores() {
    switch (_filter) {
      case ChoreFilter.pending:
        return _chores.where((c) => !c.done).toList();
      case ChoreFilter.done:
        return _chores.where((c) => c.done).toList();
      case ChoreFilter.overdue:
        return _chores.where((c) => c.isOverdue && !c.done).toList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final filteredChores = _getFilteredChores();
    final today = DateFormat('EEEE, MMMM d').format(DateTime.now());

    final pendingCount = _chores.where((c) => !c.done).length;
    final doneCount = _chores.where((c) => c.done).length;
    final overdueCount = _chores.where((c) => c.isOverdue && !c.done).length;

    return CupertinoPageScaffold(
      // Transparent for gradient background from MainScreen
      backgroundColor: CupertinoColors.systemGroupedBackground,
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          // 1. Navigation Bar
          CupertinoSliverNavigationBar(
            largeTitle: const Text('ChoreFair'),
            backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.6),
            border: null,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
            CupertinoButton(
              padding: EdgeInsets.zero,
              onPressed: () async {
                if (_members.isEmpty) {
                  await showCupertinoDialog(
                    context: context,
                    builder: (c) => CupertinoAlertDialog(
                      title: const Text('Add a Member First'),
                      content: const Text(
                        'Before creating a chore, please add at least one member so you can assign it.',
                      ),
                      actions: [
                        CupertinoDialogAction(
                          child: const Text('OK'),
                          onPressed: () => Navigator.pop(c),
                        ),
                      ],
                    ),
                  );
                  return;
                }
                await _addChore();
              },
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: CupertinoColors.activeBlue.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  CupertinoIcons.add,
                  size: 24,
                  color: CupertinoColors.activeBlue,
                ),
              ),
            ),

                CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: widget.onLogout,
                  child: const Icon(CupertinoIcons.square_arrow_right, size: 24, color: CupertinoColors.systemBlue),
                ),
              ],
            ),
          ),

          CupertinoSliverRefreshControl(onRefresh: () async => _loadData()),

          // 2. GREETING HEADER (New!)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    today.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.secondaryLabel,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Text(
                        'Hello, ',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w400,
                          color: CupertinoColors.label.withOpacity(0.7),
                        ),
                      ),
                      Text(
                        _greetingName,
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // 3. Stats Row
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverToBoxAdapter(
              child: Row(
                children: [
                  Expanded(
                    child: _GlassStat(
                      label: 'Pending',
                      value: pendingCount.toString(),
                      icon: CupertinoIcons.clock_fill,
                      color: CupertinoColors.systemOrange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _GlassStat(
                      label: 'Done',
                      value: doneCount.toString(),
                      icon: CupertinoIcons.check_mark_circled_solid,
                      color: CupertinoColors.systemGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _GlassStat(
                      label: 'Overdue',
                      value: overdueCount.toString(),
                      icon: CupertinoIcons.exclamationmark_circle_fill,
                      color: CupertinoColors.systemRed,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // 4. Filter Segment
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
              child: SizedBox(
                width: double.infinity,
                child: CupertinoSlidingSegmentedControl<ChoreFilter>(
                  backgroundColor: CupertinoColors.tertiarySystemFill,
                  thumbColor: CupertinoColors.white,
                  groupValue: _filter,
                  onValueChanged: (value) {
                    if (value == null) return;
                    setState(() => _filter = value);
                  },
                  children: {
                    ChoreFilter.pending: _buildSegment('Pending'),
                    ChoreFilter.done: _buildSegment('Done'),
                    ChoreFilter.overdue: _buildSegment('Overdue'),
                  },
                ),
              ),
            ),
          ),

          // 5. Reminder Banner
          SliverToBoxAdapter(
            child: _buildTopReminderBanner(filteredChores),
          ),

          // 6. Content List
          if (_chores.isEmpty)
             SliverFillRemaining(
              hasScrollBody: false,
              child: _GlassEmptyState(
                title: _members.isEmpty ? 'No members yet' : 'No chores yet',
                subtitle: _members.isEmpty
                    ? 'Add a member first to start assigning.'
                    : 'Tap the + button to create your first chore.',
                icon: _members.isEmpty
                    ? CupertinoIcons.person_2_fill
                    : CupertinoIcons.sparkles,
                actionText: _members.isEmpty ? 'Go to Members' : 'Create Chore',
                onAction: () async {
                  if (_members.isEmpty) {
                     showCupertinoDialog(
                      context: context,
                      builder: (c) => CupertinoAlertDialog(
                        title: const Text('Add a Member'),
                        content: const Text('Please go to the Members tab to add people.'),
                        actions: [CupertinoDialogAction(child: const Text('OK'), onPressed: () => Navigator.pop(c))],
                      )
                    );
                  } else {
                    await _addChore();
                  }
                },
              ),
            )
          else if (filteredChores.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _GlassEmptyState(
                title: 'All caught up!',
                subtitle: 'No ${_filter.name} chores found.',
                icon: CupertinoIcons.tray_fill,
                actionText: 'Add New Chore',
                onAction: _members.isEmpty ? () async {} : _addChore,
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              sliver: SliverList.separated(
                itemCount: filteredChores.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final chore = filteredChores[index];
                  return ChoreCard(
                    chore: chore,
                    members: _members,
                    onToggleDone: () => _toggleDone(chore),
                    onDelete: () => _deleteChore(chore),
                    onEdit: () => _editChore(chore),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  // --- Helpers ---
  Widget _buildSegment(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Text(text, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    );
  }

  Widget _buildTopReminderBanner(List<Chore> filteredChores) {
    if (_members.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: _GlassBanner(
          icon: CupertinoIcons.person_badge_plus_fill,
          title: 'Welcome!',
          message: 'Add members to start assigning chores.',
          color: CupertinoColors.systemPurple,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}

// -----------------------------------------------------------------------------
// GLASS UI COMPONENTS
// -----------------------------------------------------------------------------

class _GlassStat extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  const _GlassStat({required this.label, required this.value, required this.icon, required this.color});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: isDark ? CupertinoColors.systemGrey6.withOpacity(0.5) : CupertinoColors.white.withOpacity(0.65),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CupertinoColors.systemGrey5.withOpacity(0.4)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: color, size: 22),
              const SizedBox(height: 8),
              Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
              const SizedBox(height: 2),
              Text(label.toUpperCase(), style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: CupertinoColors.secondaryLabel.withOpacity(0.8))),
            ],
          ),
        ),
      ),
    );
  }
}

class _GlassEmptyState extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final String actionText;
  final Future<void> Function() onAction;

  const _GlassEmptyState({required this.title, required this.subtitle, required this.icon, required this.actionText, required this.onAction});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    return Center(
      child: Container(
        margin: const EdgeInsets.all(32),
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: isDark ? CupertinoColors.systemGrey6.withOpacity(0.5) : CupertinoColors.white.withOpacity(0.5),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: CupertinoColors.systemGrey5.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(color: CupertinoColors.activeBlue.withOpacity(0.1), shape: BoxShape.circle),
              child: Icon(icon, size: 40, color: CupertinoColors.activeBlue),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700), textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle, style: const TextStyle(color: CupertinoColors.secondaryLabel, fontSize: 14, height: 1.3), textAlign: TextAlign.center),
            const SizedBox(height: 20),
            CupertinoButton.filled(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              borderRadius: BorderRadius.circular(12),
              onPressed: onAction,
              child: Text(actionText, style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlassBanner extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final Color color;

  const _GlassBanner({required this.icon, required this.title, required this.message, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                const SizedBox(height: 2),
                Text(message, style: TextStyle(fontSize: 13, color: color.withOpacity(0.8))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}