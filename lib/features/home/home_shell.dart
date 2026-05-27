import 'package:flutter/material.dart';

import '../cases/cases_screen.dart';
import '../chat/chat_screen.dart';
import '../community/community_screen.dart';

/// 3개 핵심 기능을 잇는 하단 네비게이션 셸.
/// 탭은 3개로 라벨 + 아이콘을 함께 제공(최대 5개 권장 준수).
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  // IndexedStack으로 탭 전환 시 각 화면 상태를 보존.
  static const _screens = [
    ChatScreen(),
    CommunityScreen(),
    CasesScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(index: _index, children: _screens),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.shield_outlined),
            selectedIcon: Icon(Icons.shield),
            label: 'AI 분석',
          ),
          NavigationDestination(
            icon: Icon(Icons.forum_outlined),
            selectedIcon: Icon(Icons.forum),
            label: '커뮤니티',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '분석 사례',
          ),
        ],
      ),
    );
  }
}
