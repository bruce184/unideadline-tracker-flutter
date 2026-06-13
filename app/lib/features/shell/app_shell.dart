import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final destinations = const [
      _Destination('/dashboard', Icons.space_dashboard_outlined, 'Dashboard'),
      _Destination('/courses', Icons.menu_book_outlined, 'Courses'),
      _Destination('/deadlines', Icons.event_note_outlined, 'Deadlines'),
      _Destination('/profile', Icons.person_outline, 'Profile'),
    ];
    final index = destinations.indexWhere(
      (item) => location.startsWith(item.path),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('UniDeadline Tracker')),
      body: Row(
        children: [
          if (MediaQuery.sizeOf(context).width >= 760)
            NavigationRail(
              selectedIndex: index < 0 ? 0 : index,
              labelType: NavigationRailLabelType.all,
              onDestinationSelected: (selected) =>
                  context.go(destinations[selected].path),
              destinations: [
                for (final destination in destinations)
                  NavigationRailDestination(
                    icon: Icon(destination.icon),
                    label: Text(destination.label),
                  ),
              ],
            ),
          Expanded(child: child),
        ],
      ),
      bottomNavigationBar: MediaQuery.sizeOf(context).width < 760
          ? NavigationBar(
              selectedIndex: index < 0 ? 0 : index,
              onDestinationSelected: (selected) =>
                  context.go(destinations[selected].path),
              destinations: [
                for (final destination in destinations)
                  NavigationDestination(
                    icon: Icon(destination.icon),
                    label: destination.label,
                  ),
              ],
            )
          : null,
    );
  }
}

class _Destination {
  const _Destination(this.path, this.icon, this.label);

  final String path;
  final IconData icon;
  final String label;
}
