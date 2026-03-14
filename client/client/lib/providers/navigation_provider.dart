import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/project.dart';

// 导航状态管理
final navigationProvider = StateProvider<int>((ref) => 0);

// 侧边栏折叠状态管理
final sidebarCollapsedProvider = StateProvider<bool>((ref) => false);

// 当前选中的项目（用于项目详情页面）
final selectedProjectProvider = StateProvider<Project?>((ref) => null);

// 积分管理子页面状态管理
final pointsManagementSubPageProvider = StateProvider<int>((ref) => 0);

// 项目详情页面标签页提供者
final projectDetailTabProvider = StateProvider<int>((ref) => 0);

// 菜单项数据
class MenuItem {
  final String title;
  final IconData icon;
  final int index;

  const MenuItem({
    required this.title,
    required this.icon,
    required this.index,
  });
}

// 菜单项列表
final menuItemsProvider = Provider<List<MenuItem>>((ref) => [
  const MenuItem(
    title: '仪表板',
    icon: Icons.dashboard,
    index: 0,
  ),
  const MenuItem(
    title: '个人待办',
    icon: Icons.assignment,
    index: 1,
  ),
  const MenuItem(
    title: '项目管理',
    icon: Icons.folder,
    index: 2,
  ),
  // const MenuItem(
  //   title: '产品管理',
  //   icon: Icons.inventory,
  //   index: 3,
  // ),
  // const MenuItem(
  //   title: '数据分析',
  //   icon: Icons.analytics,
  //   index: 5,
  // ),
  const MenuItem(
    title: '积分系统',
    icon: Icons.stars,
    index: 4,
  ),
  const MenuItem(
    title: '个人中心',
    icon: Icons.person,
    index: 5,
  ),
  // const MenuItem(
  //   title: '系统设置',
  //   icon: Icons.settings,
  //   index: 8,
  // ),
]);
