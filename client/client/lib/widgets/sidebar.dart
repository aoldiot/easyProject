import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/navigation_provider.dart';
import '../providers/project_provider.dart';
import '../providers/auth_provider.dart';

class Sidebar extends ConsumerWidget {
  const Sidebar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationProvider);
    final menuItems = ref.watch(menuItemsProvider);
    final selectedProjectType = ref.watch(selectedProjectTypeProvider);
    final isCollapsed = ref.watch(sidebarCollapsedProvider);
    final authState = ref.watch(authProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;

    Widget sidebarContent = AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      width: isCollapsed ? 60 : 240,
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          right: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 0.5,
          ),
        ),
      ),
      child: Column(
        children: [
          // 顶部Logo区域
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: colorScheme.primary,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.work,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                if (!isCollapsed) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'EasyProject',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
          
          // 分割线
          Divider(
            height: 1,
            color: colorScheme.outline.withOpacity(0.2),
          ),
          
          // 菜单项列表
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                // 主要导航菜单
                ...menuItems.map((item) {
                  final isSelected = selectedIndex == item.index;
                  
                  return Container(
                    margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: ListTile(
                      leading: Icon(
                        item.icon,
                        size: 20,
                        color: isSelected 
                            ? colorScheme.primary 
                            : colorScheme.onSurface.withOpacity(0.6),
                      ),
                      title: isCollapsed ? null : Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                          color: isSelected 
                              ? colorScheme.primary 
                              : colorScheme.onSurface,
                        ),
                      ),
                      onTap: () {
                        ref.read(navigationProvider.notifier).state = item.index;
                      },
                      selected: isSelected,
                      selectedTileColor: colorScheme.primary.withOpacity(0.1),
                      hoverColor: colorScheme.primary.withOpacity(0.05),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      dense: isCollapsed,
                      contentPadding: isCollapsed 
                          ? const EdgeInsets.symmetric(horizontal: 16, vertical: 8)
                          : null,
                    ),
                  );
                }).toList(),
                
                // 项目分类（仅在项目管理页面显示且未折叠时）
                if (selectedIndex == 2 && !isCollapsed) ...[
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Text(
                      '项目分类',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: colorScheme.onSurface.withOpacity(0.6),
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  ..._buildProjectTypeItems(context, ref, selectedProjectType, colorScheme, isCollapsed),
                ],
              ],
            ),
          ),
          
          // 底部用户信息
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border(
                top: BorderSide(
                  color: colorScheme.outline.withOpacity(0.2),
                  width: 0.5,
                ),
              ),
            ),
            child: Column(
              children: [
                // 用户信息行
                Row(
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundColor: colorScheme.primary,
                      child: Text(
                        authState.user?['name']?[0] ?? 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (!isCollapsed) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              authState.user?['name'] ?? '用户',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: colorScheme.onSurface,
                              ),
                            ),
                            Text(
                              '在线',
                              style: TextStyle(
                                fontSize: 12,
                                color: colorScheme.onSurface.withOpacity(0.6),
                              ),
                            ),
                          ],
                        ),
                      ),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'logout') {
                            ref.read(authProvider.notifier).logout();
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'logout',
                            child: Row(
                              children: [
                                Icon(Icons.logout, size: 16),
                                SizedBox(width: 8),
                                Text('退出登录'),
                              ],
                            ),
                          ),
                        ],
                        child: Icon(
                          Icons.more_vert,
                          size: 16,
                          color: colorScheme.onSurface.withOpacity(0.6),
                        ),
                      ),
                    ],
                  ],
                ),
                
                // 折叠/展开按钮
                const SizedBox(height: 12),
                Center(
                  child: GestureDetector(
                    onTap: () {
                      ref.read(sidebarCollapsedProvider.notifier).state = !isCollapsed;
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: colorScheme.surface.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colorScheme.outline.withOpacity(0.2),
                        ),
                      ),
                      child: Icon(
                        isCollapsed ? Icons.chevron_right : Icons.chevron_left,
                        size: 16,
                        color: colorScheme.onSurface.withOpacity(0.6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    // 移动端处理
    if (isMobile) {
      return Stack(
        children: [
          // 背景遮罩
          if (!isCollapsed)
            Positioned.fill(
              child: GestureDetector(
                onTap: () {
                  ref.read(sidebarCollapsedProvider.notifier).state = true;
                },
                child: Container(
                  color: Colors.black.withOpacity(0.5),
                ),
              ),
            ),
          
          // 侧边栏内容
          Positioned(
            left: 0,
            top: 0,
            bottom: 0,
            child: sidebarContent,
          ),
        ],
      );
    }

    // 桌面端直接返回侧边栏内容
    return sidebarContent;
  }

  List<Widget> _buildProjectTypeItems(BuildContext context, WidgetRef ref, String selectedType, ColorScheme colorScheme, bool isCollapsed) {
    final projectTypes = [
      {'name': '全部项目', 'icon': Icons.list},
      {'name': '我参与的项目', 'icon': Icons.people},
      {'name': '我负责的项目', 'icon': Icons.person},
      {'name': '最近项目', 'icon': Icons.schedule},
    ];

    return projectTypes.map((type) {
      final isSelected = selectedType == type['name'] as String;
      
      return Container(
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        child: ListTile(
          leading: Icon(
            type['icon'] as IconData,
            size: 18,
            color: isSelected 
                ? colorScheme.primary 
                : colorScheme.onSurface.withOpacity(0.6),
          ),
          title: isCollapsed ? null : Text(
            type['name'] as String,
            style: TextStyle(
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
              color: isSelected 
                  ? colorScheme.primary 
                  : colorScheme.onSurface,
            ),
          ),
          onTap: () {
            ref.read(selectedProjectTypeProvider.notifier).state = type['name'] as String;
          },
          selected: isSelected,
          selectedTileColor: colorScheme.primary.withOpacity(0.1),
          hoverColor: colorScheme.primary.withOpacity(0.05),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          dense: true,
          contentPadding: isCollapsed 
              ? const EdgeInsets.symmetric(horizontal: 16, vertical: 6)
              : null,
        ),
      );
    }).toList();
  }
}
