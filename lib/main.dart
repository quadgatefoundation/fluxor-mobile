import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'features/mobile_workflow/presentation/pages/workflow_home_page.dart';
import 'features/mobile_coding_agent/presentation/pages/coding_agent_home_page.dart';
import 'features/messaging/presentation/pages/messaging_home_page.dart';

void main() {
  runApp(const FluxorApp());
}

class FluxorApp extends StatelessWidget {
  const FluxorApp({super.key});

  bool get _isApplePlatform {
    try {
      return Platform.isIOS || Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Use Cupertino theme for iOS/macOS
    if (_isApplePlatform) {
      return CupertinoApp.router(
        title: 'Fluxor',
        theme: const CupertinoThemeData(
          primaryColor: CupertinoColors.activeBlue,
          brightness: Brightness.light,
        ),
        routerConfig: _router,
      );
    }

    return MaterialApp.router(
      title: 'Fluxor',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: ThemeMode.system,
      routerConfig: _router,
    );
  }
}

final GoRouter _router = GoRouter(
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const MainNavigationPage(),
    ),
    GoRoute(
      path: '/messaging',
      builder: (context, state) => const MessagingHomePage(),
    ),
    GoRoute(
      path: '/workflow',
      builder: (context, state) => const WorkflowHomePage(),
    ),
    GoRoute(
      path: '/coding-agent',
      builder: (context, state) => const CodingAgentHomePage(),
    ),
  ],
);

class MainNavigationPage extends StatefulWidget {
  const MainNavigationPage({super.key});

  @override
  State<MainNavigationPage> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationPage> {
  int _selectedIndex = 0;

  bool get _isApplePlatform {
    try {
      return Platform.isIOS || Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  bool get _isMacOS {
    try {
      return Platform.isMacOS;
    } catch (_) {
      return false;
    }
  }

  final List<Widget> _pages = [
    const MessagingHomePage(),
    const WorkflowHomePage(),
    const CodingAgentHomePage(),
  ];

  @override
  Widget build(BuildContext context) {
    // For macOS, use a sidebar navigation
    if (_isMacOS) {
      return _buildMacOSLayout();
    }

    // For iOS/iPad, use tab bar
    if (_isApplePlatform) {
      return _buildCupertinoLayout();
    }

    // For other platforms, use Material bottom navigation
    return _buildMaterialLayout();
  }

  Widget _buildMaterialLayout() {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.message_outlined),
            selectedIcon: Icon(Icons.message),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.work_outline),
            selectedIcon: Icon(Icons.work),
            label: 'Workflow',
          ),
          NavigationDestination(
            icon: Icon(Icons.code_outlined),
            selectedIcon: Icon(Icons.code),
            label: 'Agent',
          ),
        ],
      ),
    );
  }

  Widget _buildCupertinoLayout() {
    return CupertinoTabScaffold(
      tabBar: CupertinoTabBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chat_bubble),
            activeIcon: Icon(CupertinoIcons.chat_bubble_fill),
            label: 'Messages',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.square_list),
            activeIcon: Icon(CupertinoIcons.square_list_fill),
            label: 'Workflow',
          ),
          BottomNavigationBarItem(
            icon: Icon(CupertinoIcons.chevron_left_slash_chevron_right),
            activeIcon: Icon(CupertinoIcons.chevron_left_slash_chevron_right),
            label: 'Agent',
          ),
        ],
      ),
      tabBuilder: (context, index) {
        return CupertinoTabView(
          builder: (context) => _pages[index],
        );
      },
    );
  }

  Widget _buildMacOSLayout() {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar navigation for macOS
          NavigationRail(
            extended: MediaQuery.of(context).size.width > 800,
            selectedIndex: _selectedIndex,
            onDestinationSelected: (int index) {
              setState(() {
                _selectedIndex = index;
              });
            },
            leading: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Icon(
                    Icons.message,
                    size: 32,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Fluxor',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ),
            destinations: const [
              NavigationRailDestination(
                icon: Icon(Icons.message_outlined),
                selectedIcon: Icon(Icons.message),
                label: Text('Messages'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.work_outline),
                selectedIcon: Icon(Icons.work),
                label: Text('Workflow'),
              ),
              NavigationRailDestination(
                icon: Icon(Icons.code_outlined),
                selectedIcon: Icon(Icons.code),
                label: Text('Coding Agent'),
              ),
            ],
          ),
          // Divider
          const VerticalDivider(thickness: 1, width: 1),
          // Main content
          Expanded(
            child: IndexedStack(
              index: _selectedIndex,
              children: _pages,
            ),
          ),
        ],
      ),
    );
  }
}

