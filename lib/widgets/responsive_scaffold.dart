// lib/widgets/responsive_scaffold.dart
import 'package:flutter/material.dart';
import '../utils/responsive_utils.dart';
import 'sidebar.dart';

class ResponsiveScaffold extends StatelessWidget {
  final Widget body;
  final String title;
  final List<Widget>? actions;
  final int currentIndex;
  final Function(int) onItemTap;
  final bool showAppBar;
  final PreferredSizeWidget? customAppBar;
  final Color? backgroundColor;

  const ResponsiveScaffold({
    super.key,
    required this.body,
    required this.title,
    this.actions,
    required this.currentIndex,
    required this.onItemTap,
    this.showAppBar = true,
    this.customAppBar,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveUtils.isDesktop(context);
    final isSmallScreen = ResponsiveUtils.isSmallScreen(context);
    final scaffoldKey = GlobalKey<ScaffoldState>();

    return Scaffold(
      key: scaffoldKey,
      backgroundColor: backgroundColor ?? Colors.grey.shade50,
      drawer: isDesktop ? null : Sidebar(
        selectedIndex: currentIndex,
        onItemTap: (index) {
          onItemTap(index);
          scaffoldKey.currentState?.closeDrawer();
        },
      ),
      appBar: showAppBar ? (customAppBar ?? _buildAppBar(context, scaffoldKey, isSmallScreen)) : null,
      body: isDesktop
          ? Row(
              children: [
                Sidebar(
                  selectedIndex: currentIndex,
                  onItemTap: onItemTap,
                ),
                Expanded(
                  child: Container(
                    color: backgroundColor ?? Colors.grey.shade50,
                    child: body,
                  ),
                ),
              ],
            )
          : Container(
              color: backgroundColor ?? Colors.grey.shade50,
              child: body,
            ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    GlobalKey<ScaffoldState> scaffoldKey,
    bool isSmallScreen,
  ) {
    return AppBar(
      backgroundColor: Colors.white,
      elevation: 0,
      leading: IconButton(
        icon: Icon(Icons.menu, color: const Color(0xFF12324A), size: 28),
        onPressed: () {
          scaffoldKey.currentState?.openDrawer();
        },
        tooltip: 'Ouvrir le menu',
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: isSmallScreen ? 18 : 22,
          fontWeight: FontWeight.bold,
          color: const Color(0xFF12324A),
        ),
      ),
      actions: actions,
    );
  }
}