import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_sizes.dart';

class SidebarItem {
  const SidebarItem({required this.label, required this.icon});

  final String label;
  final IconData icon;
}

class Sidebar extends StatelessWidget {
  const Sidebar({
    required this.items,
    required this.selectedIndex,
    required this.onSelected,
    super.key,
  });

  final List<SidebarItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      width: AppSizes.sidebarWidth,
      color: colorScheme.tertiary,
      padding: const EdgeInsets.all(AppSizes.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.all(AppSizes.md),
            child: Text(
              'Core SMS',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
          ),
          for (var i = 0; i < items.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSizes.xs),
              child: ListTile(
                selected: selectedIndex == i,
                selectedTileColor: colorScheme.primary,
                iconColor: Colors.white,
                textColor: Colors.white,
                selectedColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppSizes.cardRadius),
                ),
                leading: Icon(items[i].icon),
                title: Text(items[i].label),
                onTap: () => onSelected(i),
              ),
            ),
        ],
      ),
    );
  }
}
