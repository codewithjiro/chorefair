import 'dart:ui'; // ImageFilter
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart'; // HapticFeedback
import 'package:chorefair/utils/storage.dart';

import 'chores_tab.dart';
import 'members_tab.dart';
import 'fairness_tab.dart';
import 'login_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  final Storage _storage = Storage();

  late final List<Widget> _tabs;

  @override
  void initState() {
    super.initState();

    _tabs = [
      ChoresTab(onLogout: _logout),
      MembersTab(onLogout: _logout),
      FairnessTab(onLogout: _logout),
    ];
  }

  Future<void> _logout() async {
    final shouldLogout = await showCupertinoModalPopup<bool>(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Log out?'),
        message: const Text('You will need to sign in again to access your chores.'),
        actions: [
          CupertinoActionSheetAction(
            isDestructiveAction: true,
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Log Out'),
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('Cancel'),
          onPressed: () => Navigator.pop(context, false),
        ),
      ),
    );

    if (shouldLogout != true) return;

    await _storage.logout();
    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Background gradient blobs
        Container(color: CupertinoColors.systemBackground),
        Positioned(
          top: -100,
          left: -50,
          child: _BlurBlob(color: CupertinoColors.systemBlue, size: 300),
        ),
        Positioned(
          bottom: 200,
          right: -50,
          child: _BlurBlob(color: CupertinoColors.systemPurple, size: 250),
        ),
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 80, sigmaY: 80),
            child: Container(
              color: CupertinoColors.systemBackground.withOpacity(0.55),
            ),
          ),
        ),

        // Tabs
        CupertinoTabScaffold(
          tabBar: CupertinoTabBar(
            backgroundColor: CupertinoColors.systemGrey6.withOpacity(0.85),
            border: Border(
              top: BorderSide(
                color: CupertinoColors.systemGrey4.withOpacity(0.4),
                width: 0.5,
              ),
            ),
            activeColor: CupertinoColors.activeBlue,
            inactiveColor: CupertinoColors.systemGrey,
            iconSize: 26,
            onTap: (_) => HapticFeedback.selectionClick(),
            items: const [
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.square_list),
                activeIcon: Icon(CupertinoIcons.square_list_fill),
                label: 'Chores',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.person_2),
                activeIcon: Icon(CupertinoIcons.person_2_fill),
                label: 'Members',
              ),
              BottomNavigationBarItem(
                icon: Icon(CupertinoIcons.chart_bar),
                activeIcon: Icon(CupertinoIcons.chart_bar_fill),
                label: 'Fairness',
              ),
            ],
          ),
          tabBuilder: (context, index) {
            return CupertinoTabView(
              builder: (_) => _tabs[index],
            );
          },
        ),
      ],
    );
  }
}

// helper blob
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
        color: color.withOpacity(0.2),
      ),
    );
  }
}
