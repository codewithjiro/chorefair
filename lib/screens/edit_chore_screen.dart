import 'dart:ui'; // Required for blur
import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/chore.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/validation.dart';
import 'package:intl/intl.dart';

class EditChoreScreen extends StatefulWidget {
  final Chore chore;
  final List<Member> members;
  final VoidCallback? onChoreUpdated;

  const EditChoreScreen({
    super.key,
    required this.chore,
    required this.members,
    this.onChoreUpdated,
  });

  @override
  State<EditChoreScreen> createState() => _EditChoreScreenState();
}

class _EditChoreScreenState extends State<EditChoreScreen> {
  late TextEditingController _titleController;
  late TextEditingController _dueDateController;
  final Storage _storage = Storage();

  late int _difficultyPoints;
  String? _selectedMemberId;
  late String _selectedCategory;
  DateTime? _selectedDate;

  final List<String> _categories = [
    'Cleaning', 'Laundry', 'Dishes', 'Groceries',
    'Cooking', 'Trash', 'Gardening', 'Other'
  ];

  @override
  void initState() {
    super.initState();

    _titleController = TextEditingController(text: widget.chore.title);
    _dueDateController = TextEditingController(
      text: widget.chore.dueDate != null
          ? DateFormat('MM/dd/yyyy').format(widget.chore.dueDate!)
          : '',
    );

    _difficultyPoints = widget.chore.difficultyPoints;
    _selectedMemberId = widget.chore.assignedToMemberId;
    _selectedCategory = widget.chore.category;
    _selectedDate = widget.chore.dueDate;
  }

  void _updateChore() {
    if (_selectedMemberId == null || _selectedMemberId!.isEmpty) {
      _showErrorDialog('Validation Error', 'Please select a member');
      return;
    }

    final titleError = Validation.validateChoreTitle(_titleController.text);
    final difficultyError = Validation.validateDifficultyPoints(_difficultyPoints);
    final memberError = Validation.validateAssignedMember(
      _selectedMemberId,
      widget.members.map((m) => m.id).toList(),
    );

    final dateError = _selectedDate != null && !Validation.validateDueDate(_selectedDate)
        ? 'Due date cannot be in the past'
        : null;

    if (titleError != null || difficultyError != null || memberError != null || dateError != null) {
      _showErrorDialog(
        'Please fix the following errors:',
        [titleError, difficultyError, memberError, dateError]
            .where((e) => e != null)
            .join('\n'),
      );
      return;
    }

    final updatedChore = widget.chore.copyWith(
      title: _titleController.text.trim(),
      difficultyPoints: _difficultyPoints,
      dueDate: _selectedDate,
      assignedToMemberId: _selectedMemberId!,
      category: _selectedCategory,
    );

    final chores = _storage.getChores();
    final index = chores.indexWhere((c) => c.id == widget.chore.id);
    if (index != -1) {
      chores[index] = updatedChore;
      _storage.saveChores(chores);
    }

    widget.onChoreUpdated?.call();
    Navigator.pop(context);
  }

  Future<void> _showErrorDialog(String title, String message) async {
    return showCupertinoDialog(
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

  Future<void> _pickDate() async {
    final DateTime? picked = await showCupertinoModalPopup<DateTime>(
      context: context,
      builder: (context) {
        final now = DateTime.now();
        final minDate = DateTime(now.year, now.month, now.day);

        final initial = () {
          final candidate = _selectedDate ?? minDate;
          return candidate.isBefore(minDate) ? minDate : candidate;
        }();

        return Container(
          height: 300,
          color: CupertinoColors.systemBackground.resolveFrom(context),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: CupertinoColors.systemGrey3),
                  ),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cancel'),
                    ),
                    CupertinoButton(
                      padding: EdgeInsets.zero,
                      onPressed: () {
                        Navigator.pop(context, _selectedDate ?? initial);
                      },
                      child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.date,
                  minimumDate: minDate,
                  initialDateTime: initial,
                  onDateTimeChanged: (DateTime newDate) {
                    // Logic preserved: local variable update handled by picker state usually,
                    // but here we rely on the done button or this callback.
                    _selectedDate = newDate;
                  },
                ),
              ),
            ],
          ),
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dueDateController.text = DateFormat('MM/dd/yyyy').format(picked);
      });
    }
  }

  void _pickMember() {
    if (widget.members.isEmpty) return;

    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        int tempIndex = widget.members.indexWhere((m) => m.id == _selectedMemberId);
        if (tempIndex < 0) tempIndex = 0;

        final controller = FixedExtentScrollController(initialItem: tempIndex);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: 300,
              color: CupertinoColors.systemBackground.resolveFrom(context),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: CupertinoColors.systemGrey3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const Text('Select Member', style: TextStyle(fontWeight: FontWeight.w600)),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() {
                              _selectedMemberId = widget.members[tempIndex].id;
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: controller,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        setModalState(() => tempIndex = index);
                      },
                      children: widget.members.map((m) => Center(child: Text(m.name))).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _pickCategory() {
    showCupertinoModalPopup(
      context: context,
      builder: (context) {
        int tempIndex = _categories.indexOf(_selectedCategory);
        if (tempIndex < 0) tempIndex = 0;
        final controller = FixedExtentScrollController(initialItem: tempIndex);

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: 300,
              color: CupertinoColors.systemBackground.resolveFrom(context),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: CupertinoColors.systemGrey3)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancel'),
                        ),
                        const Text('Select Category', style: TextStyle(fontWeight: FontWeight.w600)),
                        CupertinoButton(
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            setState(() {
                              _selectedCategory = _categories[tempIndex];
                            });
                            Navigator.pop(context);
                          },
                          child: const Text('Done', style: TextStyle(fontWeight: FontWeight.w700)),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: CupertinoPicker(
                      scrollController: controller,
                      itemExtent: 40,
                      onSelectedItemChanged: (index) {
                        setModalState(() => tempIndex = index);
                      },
                      children: _categories.map((c) => Center(child: Text(c))).toList(),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = CupertinoTheme.of(context).brightness == Brightness.dark;

    // Helper to get member name safely
    final memberName = _selectedMemberId == null
        ? 'Select a member'
        : widget.members.firstWhere(
            (m) => m.id == _selectedMemberId!,
            orElse: () => Member(id: '', name: 'Unknown', iconKey: ''),
          ).name;

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.transparent, // Transparent for gradient
      child: Stack(
        children: [
          // 1. BACKGROUND GRADIENT
          Positioned(top: -50, right: -50, child: _BlurBlob(color: CupertinoColors.systemBlue, size: 250)),
          Positioned(bottom: 100, left: -50, child: _BlurBlob(color: CupertinoColors.systemPurple, size: 250)),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(
              color: isDark ? CupertinoColors.black.withOpacity(0.3) : CupertinoColors.white.withOpacity(0.3),
            ),
          ),

          // 2. CONTENT
          CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('Edit Chore'),
                backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.7),
                border: null,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _updateChore,
                  child: const Text('Save', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.all(20),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // --- TITLE ---
                    _SectionLabel('Task Details'),
                    _GlassContainer(
                      child: CupertinoTextField(
                        controller: _titleController,
                        placeholder: 'e.g., Wash dishes',
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                        decoration: null, // Removed default border
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        placeholderStyle: TextStyle(color: CupertinoColors.secondaryLabel.withOpacity(0.6)),
                        textCapitalization: TextCapitalization.sentences,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // --- DIFFICULTY BUBBLES ---
                    _SectionLabel('Difficulty Points'),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: List.generate(5, (index) {
                        int points = index + 1;
                        bool isSelected = _difficultyPoints == points;
                        return GestureDetector(
                          onTap: () => setState(() => _difficultyPoints = points),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: 55,
                            height: 55,
                            decoration: BoxDecoration(
                              color: isSelected
                                ? _getColorForPoints(points)
                                : _getColorForPoints(points).withOpacity(0.1),
                              shape: BoxShape.circle,
                              boxShadow: isSelected
                                ? [BoxShadow(color: _getColorForPoints(points).withOpacity(0.4), blurRadius: 10, offset: const Offset(0, 4))]
                                : [],
                            ),
                            child: Center(
                              child: Text(
                                '$points',
                                style: TextStyle(
                                  color: isSelected ? CupertinoColors.white : _getColorForPoints(points),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 22,
                                ),
                              ),
                            ),
                          ),
                        );
                      }),
                    ),

                    const SizedBox(height: 24),

                    // --- ASSIGNMENT & DETAILS ---
                    _SectionLabel('Assignment'),

                    // Member Tile
                    _SelectionTile(
                      icon: CupertinoIcons.person_crop_circle_fill,
                      label: 'Assign to',
                      value: memberName,
                      color: CupertinoColors.systemIndigo,
                      onTap: _pickMember,
                      isPlaceholder: _selectedMemberId == null,
                    ),
                    const SizedBox(height: 12),

                    // Category Tile
                    _SelectionTile(
                      icon: CupertinoIcons.tag_fill,
                      label: 'Category',
                      value: _selectedCategory,
                      color: CupertinoColors.systemOrange,
                      onTap: _pickCategory,
                    ),
                    const SizedBox(height: 12),

                    // Date Tile (Custom implementation to include the X button)
                    GestureDetector(
                      onTap: _pickDate,
                      child: _GlassContainer(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: CupertinoColors.systemPink.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: const Icon(CupertinoIcons.calendar_today, size: 20, color: CupertinoColors.systemPink),
                              ),
                              const SizedBox(width: 14),
                              const Text(
                                'Due Date',
                                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                              ),
                              const Spacer(),

                              // Value or Placeholder
                              Text(
                                _selectedDate == null ? 'No due date' : _dueDateController.text,
                                style: TextStyle(
                                  color: _selectedDate == null ? CupertinoColors.secondaryLabel : CupertinoColors.label,
                                  fontSize: 16,
                                ),
                              ),

                              // Clear Button or Chevron
                              if (_selectedDate != null) ...[
                                const SizedBox(width: 8),
                                CupertinoButton(
                                  padding: EdgeInsets.zero,
                                  minSize: 0,
                                  onPressed: () {
                                    setState(() {
                                      _selectedDate = null;
                                      _dueDateController.clear();
                                    });
                                  },
                                  child: const Icon(
                                    CupertinoIcons.xmark_circle_fill,
                                    size: 22,
                                    color: CupertinoColors.systemRed,
                                  ),
                                ),
                              ] else ...[
                                const SizedBox(width: 8),
                                const Icon(CupertinoIcons.chevron_right, size: 16, color: CupertinoColors.systemGrey3),
                              ]
                            ],
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // --- SAVE BUTTON ---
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
                        onPressed: _updateChore,
                        borderRadius: BorderRadius.circular(16),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: const Text(
                          'Update Chore',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getColorForPoints(int points) {
    switch (points) {
      case 1: return CupertinoColors.systemGreen;
      case 2: return CupertinoColors.systemTeal;
      case 3: return CupertinoColors.systemBlue;
      case 4: return CupertinoColors.systemOrange;
      case 5: return CupertinoColors.systemRed;
      default: return CupertinoColors.systemBlue;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _dueDateController.dispose();
    super.dispose();
  }
}

// -----------------------------------------------------------------------------
// UI HELPERS (Copied from AddChoreScreen for consistency)
// -----------------------------------------------------------------------------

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

class _SelectionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final VoidCallback onTap;
  final bool isPlaceholder;

  const _SelectionTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.onTap,
    this.isPlaceholder = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: _GlassContainer(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 20, color: color),
              ),
              const SizedBox(width: 14),
              Text(
                label,
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              const Spacer(),
              Text(
                value,
                style: TextStyle(
                  color: isPlaceholder ? CupertinoColors.secondaryLabel : CupertinoColors.label,
                  fontSize: 16,
                ),
              ),
              const SizedBox(width: 8),
              const Icon(CupertinoIcons.chevron_right, size: 16, color: CupertinoColors.systemGrey3),
            ],
          ),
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