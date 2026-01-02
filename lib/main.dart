import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'features/mobile_workflow/presentation/pages/workflow_home_page.dart';
import 'features/mobile_coding_agent/presentation/pages/coding_agent_home_page.dart';

void main() {
  runApp(const FluxorApp());
}

class FluxorApp extends StatelessWidget {
  const FluxorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Fluxor Mobile',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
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

  final List<NavigationDestination> _destinations = [
    const NavigationDestination(
      icon: Icon(Icons.work_outline),
      selectedIcon: Icon(Icons.work),
      label: 'Workflow',
    ),
    const NavigationDestination(
      icon: Icon(Icons.code_outlined),
      selectedIcon: Icon(Icons.code),
      label: 'Coding Agent',
    ),
  ];

  final List<Widget> _pages = [
    const WorkflowHomePage(),
    const CodingAgentHomePage(),
  ];

  @override
  Widget build(BuildContext context) {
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
        destinations: _destinations,
      ),
    );
  }
}

