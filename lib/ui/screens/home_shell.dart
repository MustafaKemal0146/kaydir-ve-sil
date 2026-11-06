import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../state/app_state.dart';
import '../widgets/ambient_background.dart';
import '../widgets/floating_nav_bar.dart';
import 'settings_screen.dart';
import 'swipe_screen.dart';
import 'trash_screen.dart';

/// Üç sekmeli ana kabuk.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  void _select(int index) {
    if (index == _index) return;
    setState(() => _index = index);
  }

  @override
  Widget build(BuildContext context) {
    final AppState state = context.watch<AppState>();
    final double bottom = 12 + MediaQuery.viewPaddingOf(context).bottom;

    return Scaffold(
      backgroundColor: AppColors.black,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: <Widget>[
          AmbientBackground(
            child: IndexedStack(
              index: _index,
              children: <Widget>[
                SwipeScreen(onOpenTrash: () => _select(1)),
                const TrashScreen(),
                const SettingsScreen(),
              ],
            ),
          ),
          Positioned(
            left: 18,
            right: 18,
            bottom: bottom,
            child: FloatingNavBar(
              index: _index,
              onChanged: _select,
              trashCount: state.trashCount,
            ),
          ),
        ],
      ),
    );
  }
}
