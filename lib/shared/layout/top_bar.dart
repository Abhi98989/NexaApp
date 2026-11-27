import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_strings.dart';

class TopBar extends StatelessWidget implements PreferredSizeWidget {
  const TopBar({this.actions = const [], super.key});

  final List<Widget> actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(title: const Text(AppStrings.appName), actions: actions);
  }
}
