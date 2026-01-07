import 'dart:ui'; // Required for blur
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart' show Icons; // Keep Material Icons
import 'package:chorefair/models/member.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/validation.dart';

class EditMemberScreen extends StatefulWidget {
  final Member member;
  final VoidCallback? onMemberUpdated;

  const EditMemberScreen({
    super.key,
    required this.member,
    this.onMemberUpdated,
  });

  @override
  State<EditMemberScreen> createState() => _EditMemberScreenState();
}

class _EditMemberScreenState extends State<EditMemberScreen> {
  final TextEditingController _nameController = TextEditingController();
  final Storage _storage = Storage();

  String _selectedIcon = 'person.circle';

  final List<String> _availableIcons = [
    'person.circle', 'person.circle.fill', 'person.2', 'person.2.fill',
    'person.3', 'person.3.fill', 'person.badge.plus', 'person.badge.minus',
    'person.crop.circle', 'person.crop.circle.fill', 'person.fill',
    'person.fill.checkmark', 'person.fill.xmark', 'person.fill.questionmark',
    'person.fill.turn.down', 'person.fill.turn.right', 'person.wave.2.fill',
    'person.wave.2', 'figure.wave', 'figure.stand', 'figure.walk', 'figure.run',
  ];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.member.name;
    _selectedIcon = widget.member.iconKey;
  }

  // --- LOGIC METHODS (Preserved) ---

  Future<void> _updateMember() async {
    final nameError = Validation.validateMemberName(_nameController.text);
    if (nameError != null) {
      await _showErrorDialog('Validation Error', nameError);
      return;
    }

    final updatedMember = Member(
      id: widget.member.id,
      name: _nameController.text.trim(),
      iconKey: _selectedIcon,
      assignedChores: widget.member.assignedChores,
    );

    final members = _storage.getMembers();
    final index = members.indexWhere((m) => m.id == widget.member.id);
    if (index == -1) return;

    members[index] = updatedMember;
    await _storage.saveMembers(members);
    widget.onMemberUpdated?.call();

    if (mounted) Navigator.pop(context);
  }

  Future<void> _deleteMember() async {
    final chores = _storage.getChores();
    final hasAssignedPending = chores.any(
      (c) => c.assignedToMemberId == widget.member.id && !c.done,
    );

    if (hasAssignedPending) {
      await _showErrorDialog(
        'Cannot Delete Member',
        '${widget.member.name} has pending chores. Please reassign or complete them first.',
      );
      return;
    }

    await showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Delete Member'),
        content: Text('Are you sure you want to delete "${widget.member.name}"?'),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Cancel'),
            onPressed: () => Navigator.pop(context),
          ),
          CupertinoDialogAction(
            isDestructiveAction: true,
            child: const Text('Delete'),
            onPressed: () async {
              final members = _storage.getMembers()
                ..removeWhere((m) => m.id == widget.member.id);
              await _storage.saveMembers(members);
              widget.onMemberUpdated?.call();

              if (context.mounted) Navigator.pop(context);
              if (mounted) Navigator.pop(context);
            },
          ),
        ],
      ),
    );
  }

  Future<void> _reassignChores() async {
    final chores = _storage.getChores();
    final assignedChores = chores
        .where((c) => c.assignedToMemberId == widget.member.id && !c.done)
        .toList();

    if (assignedChores.isEmpty) {
      await _showErrorDialog(
        'No Chores to Reassign',
        '${widget.member.name} has no pending chores to reassign.',
      );
      return;
    }

    final otherMembers = _storage
        .getMembers()
        .where((m) => m.id != widget.member.id)
        .toList();

    if (otherMembers.isEmpty) {
      await _showErrorDialog('No Other Members', 'There are no other members to reassign chores to.');
      return;
    }

    final selectedMember = await showCupertinoModalPopup<Member>(
      context: context,
      builder: (context) {
        return CupertinoActionSheet(
          title: const Text('Reassign All Chores'),
          message: Text(
            'Reassign ${assignedChores.length} pending chores from ${widget.member.name} to:',
          ),
          actions: otherMembers.map((m) {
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

    if (selectedMember == null) return;

    final updatedChores = chores.map((c) {
      if (c.assignedToMemberId == widget.member.id && !c.done) {
        return c.copyWith(assignedToMemberId: selectedMember.id);
      }
      return c;
    }).toList();

    await _storage.saveChores(updatedChores);
    widget.onMemberUpdated?.call();

    await _showErrorDialog(
      'Success',
      '${assignedChores.length} chores reassigned to ${selectedMember.name}',
    );
  }

  Future<void> _showErrorDialog(String title, String message) async {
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

  void _showIconPicker() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        return Container(
          height: 400,
          decoration: BoxDecoration(
            color: CupertinoColors.systemBackground.resolveFrom(context),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: CupertinoColors.systemGrey5)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    const Text('Select Icon', style: TextStyle(fontWeight: FontWeight.w600)),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: GridView.builder(
                  padding: const EdgeInsets.all(24),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 4,
                    crossAxisSpacing: 20,
                    mainAxisSpacing: 20,
                  ),
                  itemCount: _availableIcons.length,
                  itemBuilder: (context, index) {
                    final key = _availableIcons[index];
                    final isSelected = _selectedIcon == key;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedIcon = key);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? CupertinoColors.activeBlue
                              : CupertinoColors.secondarySystemFill,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Center(
                          child: Icon(
                            _getIconFromKey(key),
                            size: 32,
                            color: isSelected ? CupertinoColors.white : CupertinoColors.label,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    // Stats Calculations
    final chores = _storage.getChores();
    final assignedPending = chores.where((c) => c.assignedToMemberId == widget.member.id && !c.done).length;
    final assignedTotal = chores.where((c) => c.assignedToMemberId == widget.member.id).length;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.transparent, // Transparent for gradient
      child: Stack(
        children: [
          // 1. BACKGROUND
          Positioned(top: -50, right: -50, child: _BlurBlob(color: CupertinoColors.systemBlue, size: 250)),
          Positioned(bottom: 100, left: -50, child: _BlurBlob(color: CupertinoColors.systemPurple, size: 250)),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(color: isDark ? CupertinoColors.black.withOpacity(0.3) : CupertinoColors.white.withOpacity(0.3)),
          ),

          // 2. CONTENT
          CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: Text(widget.member.name),
                backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.7),
                border: null,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _reassignChores,
                  child: const Icon(CupertinoIcons.arrow_right_arrow_left_square_fill, size: 24),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // --- AVATAR EDITOR ---
                    const SizedBox(height: 10),
                    Center(
                      child: GestureDetector(
                        onTap: _showIconPicker,
                        child: Stack(
                          children: [
                            Container(
                              width: 110,
                              height: 110,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: CupertinoColors.systemBackground,
                                boxShadow: [
                                  BoxShadow(
                                    color: CupertinoColors.systemBlue.withOpacity(0.2),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10),
                                  ),
                                ],
                              ),
                              child: Center(
                                child: Icon(
                                  _getIconFromKey(_selectedIcon),
                                  size: 56,
                                  color: CupertinoColors.activeBlue,
                                ),
                              ),
                            ),
                            Positioned(
                              bottom: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.activeBlue,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: CupertinoColors.white, width: 3),
                                ),
                                child: const Icon(CupertinoIcons.pencil, size: 14, color: CupertinoColors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Center(
                      child: Text(
                        'Tap to change icon',
                        style: TextStyle(color: CupertinoColors.secondaryLabel, fontSize: 13),
                      ),
                    ),

                    const SizedBox(height: 30),

                    // --- STATS CARD ---
                    _GlassContainer(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 10),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _StatItem(
                              value: assignedTotal.toString(),
                              label: 'Total Assigned',
                              color: CupertinoColors.systemBlue,
                            ),
                            Container(width: 1, height: 40, color: CupertinoColors.separator),
                            _StatItem(
                              value: assignedPending.toString(),
                              label: 'Pending',
                              color: assignedPending > 0 ? CupertinoColors.systemRed : CupertinoColors.systemGreen,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- NAME INPUT ---
                    _SectionLabel('Edit Name'),
                    _GlassContainer(
                      child: CupertinoTextField(
                        controller: _nameController,
                        padding: const EdgeInsets.all(16),
                        decoration: null,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        placeholder: 'Member name',
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- ACTIONS ---

                    // Update Button
                    Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: CupertinoColors.activeBlue.withOpacity(0.3),
                            blurRadius: 15,
                            offset: const Offset(0, 8),
                          )
                        ],
                      ),
                      child: CupertinoButton.filled(
                        onPressed: _updateMember,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        borderRadius: BorderRadius.circular(16),
                        child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Reassign Button (Conditional)
                    if (assignedPending > 0)
                      CupertinoButton(
                        onPressed: _reassignChores,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        borderRadius: BorderRadius.circular(16),
                        color: CupertinoColors.activeBlue.withOpacity(0.1),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(CupertinoIcons.arrow_right_arrow_left, size: 18, color: CupertinoColors.activeBlue),
                            const SizedBox(width: 8),
                            Text(
                              'Reassign Pending ($assignedPending)',
                              style: const TextStyle(color: CupertinoColors.activeBlue, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),

                    const SizedBox(height: 16),

                    // Delete Button
                    CupertinoButton(
                      onPressed: _deleteMember,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      borderRadius: BorderRadius.circular(16),
                      child: const Text(
                        'Delete Member',
                        style: TextStyle(color: CupertinoColors.systemRed, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // --- MATERIAL ICON MAPPING (Preserved) ---
  IconData _getIconFromKey(String key) {
    switch (key) {
      case 'person.circle': return CupertinoIcons.person_circle;
      case 'person.circle.fill': return CupertinoIcons.person_circle_fill;
      case 'person.2': return CupertinoIcons.person_2;
      case 'person.2.fill': return CupertinoIcons.person_2_fill;
      case 'person.3': return CupertinoIcons.person_3;
      case 'person.3.fill': return CupertinoIcons.person_3_fill;
      case 'person.badge.plus': return CupertinoIcons.person_badge_plus;
      case 'person.badge.minus': return CupertinoIcons.person_badge_minus;
      case 'person.crop.circle': return CupertinoIcons.person_crop_circle;
      case 'person.crop.circle.fill': return CupertinoIcons.person_crop_circle_fill;
      case 'person.fill': return CupertinoIcons.person_fill;
      // material fallbacks
      case 'person.fill.checkmark': return Icons.check_circle;
      case 'person.fill.xmark': return Icons.cancel;
      case 'person.fill.questionmark': return Icons.help;
      case 'person.fill.turn.down': return Icons.turn_left;
      case 'person.fill.turn.right': return Icons.turn_right;
      case 'person.wave.2.fill': return Icons.pan_tool;
      case 'person.wave.2': return Icons.pan_tool_outlined;
      case 'figure.wave': return Icons.emoji_people;
      case 'figure.stand': return Icons.accessibility_new;
      case 'figure.walk': return Icons.directions_walk;
      case 'figure.run': return Icons.directions_run;
      default: return CupertinoIcons.person_circle;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// UI COMPONENTS
// -----------------------------------------------------------------------------

class _StatItem extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatItem({required this.value, required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w800,
            color: color,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: CupertinoColors.secondaryLabel,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

class _GlassContainer extends StatelessWidget {
  final Widget child;
  const _GlassContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: isDark ? CupertinoColors.systemGrey6.withOpacity(0.5) : CupertinoColors.white.withOpacity(0.7),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CupertinoColors.systemGrey4.withOpacity(0.3)),
          ),
          child: child,
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 8, bottom: 8),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: CupertinoColors.secondaryLabel,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}

class _BlurBlob extends StatelessWidget {
  final Color color;
  final double size;
  const _BlurBlob({required this.color, required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(0.25),
      ),
    );
  }
}