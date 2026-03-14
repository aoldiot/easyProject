import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../widgets/sidebar.dart';
import '../widgets/content_area.dart';
import '../providers/navigation_provider.dart';
import '../providers/auth_provider.dart';

class MainScreen extends ConsumerWidget {
  const MainScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedIndex = ref.watch(navigationProvider);
    final authState = ref.watch(authProvider);
    final isCollapsed = ref.watch(sidebarCollapsedProvider);
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 768;
    
    return Scaffold(
      body: Row(
        children: [
          // 左侧导航菜单 - 响应式处理
          if (!isMobile || !isCollapsed)
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: isMobile ? screenWidth * 0.8 : (isCollapsed ? 60 : 200),
              child: const Sidebar(),
            ),
          
          // 右侧内容区域
          Expanded(
            child: Column(
              children: [
                // 移动端顶部栏
                if (isMobile)
                  _buildMobileTopBar(context, ref, authState),
                
                // 主要内容区域
                Expanded(
                  child: ContentArea(selectedIndex: selectedIndex),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileTopBar(BuildContext context, WidgetRef ref, authState) {
    final colorScheme = Theme.of(context).colorScheme;
    final isCollapsed = ref.watch(sidebarCollapsedProvider);
    
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(
          bottom: BorderSide(
            color: colorScheme.outline.withOpacity(0.2),
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          // 菜单按钮
          IconButton(
            onPressed: () {
              ref.read(sidebarCollapsedProvider.notifier).state = !isCollapsed;
            },
            icon: Icon(
              isCollapsed ? Icons.menu : Icons.close,
              color: colorScheme.onSurface,
            ),
          ),
          const SizedBox(width: 8),
          
          // 应用标题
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
          
          // 用户信息
          if (authState.user != null) ...[
            CircleAvatar(
              radius: 16,
              backgroundColor: colorScheme.primary.withOpacity(0.1),
              child: Text(
                authState.user!['name']?[0] ?? 'U',
                style: TextStyle(
                  color: colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(width: 8),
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
                color: colorScheme.onSurface.withOpacity(0.6),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
