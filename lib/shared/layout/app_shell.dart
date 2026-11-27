import 'package:material_ui/material_ui.dart';

import 'sidebar.dart';
import 'top_bar.dart';

class AppShell extends StatelessWidget {
  const AppShell({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    required this.child,
    this.actions = const [],
    super.key,
  });

  final List<SidebarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final Widget child;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        return Scaffold(
          appBar: TopBar(actions: actions),
          body: Row(
            children: [
              if (wide)
                Sidebar(
                  items: items,
                  selectedIndex: selectedIndex,
                  onSelected: onSelected,
                ),
              Expanded(child: child),
            ],
          ),
          bottomNavigationBar: wide
              ? null
              : NavigationBar(
                  selectedIndex: selectedIndex,
                  onDestinationSelected: onSelected,
                  destinations: [
                    for (final item in items.take(5))
                      NavigationDestination(
                        icon: Icon(item.icon),
                        label: item.label,
                      ),
                  ],
                ),
        );
      },
    );
  }
}
