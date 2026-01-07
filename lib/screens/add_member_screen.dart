import 'dart:ui'; // Required for blur
import 'package:flutter/cupertino.dart';
import 'package:chorefair/models/member.dart';
import 'package:chorefair/utils/storage.dart';
import 'package:chorefair/utils/validation.dart';

class AddMemberScreen extends StatefulWidget {
  final VoidCallback? onMemberAdded;

  const AddMemberScreen({
    super.key,
    this.onMemberAdded,
  });

  @override
  State<AddMemberScreen> createState() => _AddMemberScreenState();
}

class _AddMemberScreenState extends State<AddMemberScreen> {
  final TextEditingController _nameController = TextEditingController();
  final Storage _storage = Storage();

  String _selectedIcon = 'person.crop.circle.fill'; // Default to a nicer filled icon
  final List<String> _availableIcons = [
    'person.crop.circle.fill',
    'person.crop.circle',
    'person.circle.fill',
    'person.circle',
    'person.2.fill',
    'person.2',
    'person.3.fill',
    'person.badge.plus',
    'heart.circle.fill', // Added a few fun ones
    'star.circle.fill',
    'smiley.fill',
    'tortoise.fill',
  ];

  void _saveMember() {
    final nameError = Validation.validateMemberName(_nameController.text);

    if (nameError != null) {
      _showErrorDialog('Missing Info', nameError);
      return;
    }

    final newMember = Member(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: _nameController.text.trim(),
      iconKey: _selectedIcon,
    );

    final members = _storage.getMembers();
    members.add(newMember);
    _storage.saveMembers(members);

    widget.onMemberAdded?.call();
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
                    const Text(
                      'Choose Avatar',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                    ),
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
                    final iconKey = _availableIcons[index];
                    final isSelected = _selectedIcon == iconKey;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedIcon = iconKey);
                        Navigator.pop(context);
                      },
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? CupertinoColors.activeBlue
                              : CupertinoColors.secondarySystemFill,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: isSelected
                              ? [BoxShadow(color: CupertinoColors.activeBlue.withOpacity(0.4), blurRadius: 10, offset: const Offset(0,4))]
                              : [],
                        ),
                        child: Center(
                          child: Icon(
                            _getIconFromKey(iconKey),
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

    return CupertinoPageScaffold(
      backgroundColor: CupertinoColors.transparent, // For gradient
      child: Stack(
        children: [
          // 1. BACKGROUND
          Positioned(top: -50, right: -50, child: _BlurBlob(color: CupertinoColors.systemBlue, size: 250)),
          Positioned(bottom: 100, left: -50, child: _BlurBlob(color: CupertinoColors.systemTeal, size: 250)),
          BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 50, sigmaY: 50),
            child: Container(color: isDark ? CupertinoColors.black.withOpacity(0.3) : CupertinoColors.white.withOpacity(0.3)),
          ),

          // 2. CONTENT
          CustomScrollView(
            slivers: [
              CupertinoSliverNavigationBar(
                largeTitle: const Text('New Member'),
                backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.7),
                border: null,
                trailing: CupertinoButton(
                  padding: EdgeInsets.zero,
                  onPressed: _saveMember,
                  child: const Text("Save", style: TextStyle(fontWeight: FontWeight.w700)),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.all(24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate([

                    // AVATAR SELECTION
                    const SizedBox(height: 20),
                    Center(
                      child: GestureDetector(
                        onTap: _showIconPicker,
                        child: Stack(
                          children: [
                            Container(
                              width: 120,
                              height: 120,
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
                                  size: 64,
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
                                  boxShadow: [
                                    BoxShadow(
                                      color: CupertinoColors.black.withOpacity(0.1),
                                      blurRadius: 5,
                                    ),
                                  ],
                                ),
                                child: const Icon(CupertinoIcons.pencil, size: 16, color: CupertinoColors.white),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Center(
                      child: Text(
                        'Tap icon to change',
                        style: TextStyle(color: CupertinoColors.secondaryLabel, fontSize: 13),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // NAME INPUT
                    _SectionLabel('Member Details'),
                    _GlassContainer(
                      child: CupertinoTextField(
                        controller: _nameController,
                        placeholder: 'Name (e.g. Mom, Dad, Sister)',
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
                        decoration: null,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                        textCapitalization: TextCapitalization.words,
                      ),
                    ),

                    const SizedBox(height: 40),

                    // SAVE BUTTON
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
                        onPressed: _saveMember,
                        borderRadius: BorderRadius.circular(16),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        child: const Text(
                          'Save Member',
                          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
                        ),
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
      case 'heart.circle.fill': return CupertinoIcons.heart_circle_fill;
      case 'star.circle.fill': return CupertinoIcons.star_circle_fill;
      case 'smiley.fill': return CupertinoIcons.smiley_fill;
      case 'tortoise.fill': return CupertinoIcons.tortoise_fill;
      default: return CupertinoIcons.person_crop_circle_fill;
    }
  }
}

// -----------------------------------------------------------------------------
// UI COMPONENTS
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