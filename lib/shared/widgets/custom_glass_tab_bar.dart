import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import 'glass_container.dart';

class CustomGlassTabBar extends StatelessWidget {
  final TabController tabController;
  final List<String> tabs;

  const CustomGlassTabBar({
    super.key,
    required this.tabController,
    required this.tabs,
  });

  @override
  Widget build(BuildContext context) {
    return GlassContainer(
      padding: const EdgeInsets.all(4),
      borderRadius: 30,
      child: TabBar(
        controller: tabController,
        indicator: BoxDecoration(
          color: AppColors.accent,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: AppColors.accent.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        labelColor: Colors.white,
        unselectedLabelColor: AppColors.textGrey,
        dividerColor: Colors.transparent,
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        tabs: tabs.map((t) => Tab(text: t, height: 32)).toList(),
      ),
    );
  }
}
