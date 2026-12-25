import 'package:flutter/material.dart';

import '../state/grammora_controller.dart';
import 'activity_dashboard_screen.dart';
import 'communication_screen.dart';
import 'grammar_hub_screen.dart';
import 'home_screen.dart';
import 'learning_journal_screen.dart';

/// Root Material 3 scaffold hosting the 5 bottom navigation destinations.
class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.controller,
  });

  final GrammoraController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final screens = [
          HomeScreen(controller: controller),
          GrammarHubScreen(controller: controller),
          CommunicationScreen(controller: controller),
          ActivityDashboardScreen(controller: controller),
          LearningJournalScreen(controller: controller),
        ];

        return Scaffold(
          body: IndexedStack(
            index: controller.selectedTabIndex,
            children: screens,
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: controller.selectedTabIndex,
            onDestinationSelected: controller.selectTab,
            destinations: const [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home_rounded),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book_rounded),
                label: 'Grammar',
              ),
              NavigationDestination(
                icon: Icon(Icons.forum_outlined),
                selectedIcon: Icon(Icons.forum_rounded),
                label: 'Speak',
              ),
              NavigationDestination(
                icon: Icon(Icons.insights_outlined),
                selectedIcon: Icon(Icons.insights_rounded),
                label: 'Activity',
              ),
              NavigationDestination(
                icon: Icon(Icons.bookmarks_outlined),
                selectedIcon: Icon(Icons.bookmarks_rounded),
                label: 'Journal',
              ),
            ],
          ),
        );
      },
    );
  }
}
