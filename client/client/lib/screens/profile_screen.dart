import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/auth_provider.dart';
import '../providers/organization_provider.dart';
import '../providers/member_provider.dart';
import '../models/organization.dart';
import '../models/user_organization.dart';
import 'organization_management_screen.dart';
import '../widgets/add_member_dialog.dart';

// 个人中心标签页状态管理
final profileTabProvider = StateProvider<int>((ref) => 0);

// 组织初始化状态管理
final organizationInitializedProvider = StateProvider<bool>((ref) => false);

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final authState = ref.watch(authProvider);
    final selectedTab = ref.watch(profileTabProvider);

    return Column(
      children: [
        // 顶部菜单栏
        Container(
          height: 60,
          padding: const EdgeInsets.symmetric(horizontal: 24),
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
              // 个人中心标题
              Text(
                '个人中心',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 24),
              // 标签页
              _buildTabBar(context, ref),
              const Spacer(),
              // 更多菜单
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) {
                  _handleMenuAction(context, value);
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'settings',
                    child: Row(
                      children: [
                        Icon(Icons.settings, size: 16),
                        SizedBox(width: 8),
                        Text('设置'),
                      ],
                    ),
                  ),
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
              ),
            ],
          ),
        ),
        // 内容区域
        Expanded(
          child: _buildTabContent(context, selectedTab, authState),
        ),
      ],
    );
  }

  Widget _buildTabBar(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    final selectedTab = ref.watch(profileTabProvider);
    
    return Row(
      children: [
        _buildTab(context, ref, '概览', 0, selectedTab, colorScheme),
        const SizedBox(width: 8),
        _buildTab(context, ref, '成员', 1, selectedTab, colorScheme),
      ],
    );
  }

  Widget _buildTab(BuildContext context, WidgetRef ref, String title, int tabIndex, int selectedTab, ColorScheme colorScheme) {
    final isSelected = selectedTab == tabIndex;
    
    return GestureDetector(
      onTap: () {
        ref.read(profileTabProvider.notifier).state = tabIndex;
        
        // 当切换到成员标签页时，自动加载成员列表
        if (tabIndex == 1) {
          final selectedOrganization = ref.read(selectedOrganizationProvider);
          if (selectedOrganization != null) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              ref.read(memberListProvider.notifier).loadMembers();
            });
          }
        }
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? colorScheme.onPrimary : colorScheme.onSurface,
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(BuildContext context, int selectedTab, AuthState authState) {
    switch (selectedTab) {
      case 0:
        return _buildOverviewTab(context, authState);
      case 1:
        return _buildMembersTab(context, authState);
      default:
        return _buildOverviewTab(context, authState);
    }
  }

  Widget _buildOverviewTab(BuildContext context, AuthState authState) {
    final selectedOrganization = ref.watch(selectedOrganizationProvider);
    final organizationsAsync = ref.watch(organizationListProvider);
    final isInitialized = ref.watch(organizationInitializedProvider);
    
    // 只在未初始化且组织列表为空时加载组织，避免循环请求
    if (!isInitialized && 
        organizationsAsync is AsyncValue<List<Organization>> && 
        organizationsAsync.value?.isEmpty == true &&
        !organizationsAsync.isLoading) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(organizationInitializedProvider.notifier).state = true;
        ref.read(organizationListProvider.notifier).loadOrganizations();
      });
    }
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 用户信息卡片
          _buildUserInfoCard(context, authState),
          const SizedBox(height: 24),
          
          // 当前组织信息
          _buildCurrentOrganizationCard(context, selectedOrganization),
          const SizedBox(height: 24),
          
          // 功能菜单
          _buildMenuSection(context),
        ],
      ),
    );
  }

  Widget _buildMembersTab(BuildContext context, AuthState authState) {
    final selectedOrganization = ref.watch(selectedOrganizationProvider);
    final membersAsync = ref.watch(memberListProvider);
    
    if (selectedOrganization == null) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.business_outlined,
                size: 64,
                color: Colors.grey,
              ),
              SizedBox(height: 16),
              Text(
                '请先选择组织',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey,
                ),
              ),
              SizedBox(height: 8),
              Text(
                '需要选择组织后才能管理成员',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 成员管理头部
          Row(
            children: [
              Text(
                '成员管理',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // 刷新按钮
              IconButton(
                onPressed: () {
                  ref.read(memberListProvider.notifier).loadMembers();
                },
                icon: const Icon(Icons.refresh),
                tooltip: '刷新成员列表',
              ),
              const SizedBox(width: 8),
              // 添加成员按钮
              ElevatedButton.icon(
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (context) => const AddMemberDialog(),
                  );
                },
                icon: const Icon(Icons.person_add),
                label: const Text('添加成员'),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // 成员列表
          Expanded(
            child: membersAsync.when(
              data: (members) => _buildMembersList(context, members, authState),
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, stack) => Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, size: 64, color: Colors.red),
                    const SizedBox(height: 16),
                    Text('加载成员失败: $error'),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        ref.read(memberListProvider.notifier).loadMembers();
                      },
                      child: const Text('重试'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMembersList(BuildContext context, List<UserOrganization> members, AuthState authState) {
    if (members.isEmpty) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.people_outline,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              '暂无成员',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w500,
                color: Colors.grey,
              ),
            ),
            SizedBox(height: 8),
            Text(
              '点击"添加成员"邀请用户加入组织',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      itemCount: members.length,
      itemBuilder: (context, index) {
        final member = members[index];
        final isOwner = member.role == 'owner';
        final isCurrentUser = member.userId == authState.user?['id'];
        final canRemove = isOwner || (!isCurrentUser && member.role != 'owner');

        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: member.roleColor,
              child: Text(
                (member.userName ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Row(
              children: [
                Text(member.userName ?? '未知用户'),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: member.roleColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    member.roleDisplayName,
                    style: TextStyle(
                      color: member.roleColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(member.userEmail ?? ''),
                const SizedBox(height: 4),
                Text(
                  '加入时间: ${_formatDate(member.joinedAt)}',
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            trailing: canRemove
                ? PopupMenuButton<String>(
                    onSelected: (value) {
                      if (value == 'remove') {
                        _showRemoveMemberDialog(context, member);
                      } else if (value == 'change_role') {
                        _showChangeRoleDialog(context, member);
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem(
                        value: 'change_role',
                        child: Row(
                          children: [
                            Icon(Icons.edit, size: 16),
                            SizedBox(width: 8),
                            Text('修改角色'),
                          ],
                        ),
                      ),
                      const PopupMenuItem(
                        value: 'remove',
                        child: Row(
                          children: [
                            Icon(Icons.person_remove, size: 16, color: Colors.red),
                            SizedBox(width: 8),
                            Text('移除成员', style: TextStyle(color: Colors.red)),
                          ],
                        ),
                      ),
                    ],
                  )
                : null,
          ),
        );
      },
    );
  }

  void _showRemoveMemberDialog(BuildContext context, UserOrganization member) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('移除成员'),
        content: Text('确定要移除成员 "${member.userName}" 吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              
              try {
                final authState = ref.read(authProvider);
                if (authState.token == null) {
                  throw Exception('用户未登录');
                }

                await ref.read(memberListProvider.notifier).removeMember(
                  memberId: member.id,
                  token: authState.token!,
                );

                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('成员移除成功')),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('移除成员失败: $e')),
                  );
                }
              }
            },
            child: const Text('确定', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showChangeRoleDialog(BuildContext context, UserOrganization member) {
    String selectedRole = member.role;
    
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('修改角色'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('为 "${member.userName}" 选择新角色：'),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: selectedRole,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'member', child: Text('成员')),
                  DropdownMenuItem(value: 'admin', child: Text('管理员')),
                  DropdownMenuItem(value: 'viewer', child: Text('访客')),
                ],
                onChanged: (value) {
                  setState(() {
                    selectedRole = value ?? 'member';
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                
                try {
                  final authState = ref.read(authProvider);
                  if (authState.token == null) {
                    throw Exception('用户未登录');
                  }

                  await ref.read(memberListProvider.notifier).updateMemberRole(
                    memberId: member.id,
                    role: selectedRole,
                    token: authState.token!,
                  );

                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('角色修改成功')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('修改角色失败: $e')),
                    );
                  }
                }
              },
              child: const Text('确定'),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildUserInfoCard(BuildContext context, AuthState authState) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  child: Text(
                    authState.user?['name']?.toString().substring(0, 1).toUpperCase() ?? 'U',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        authState.user?['name'] ?? '未知用户',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        authState.user?['email'] ?? '未知邮箱',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Text(
                          '在线',
                          style: TextStyle(
                            color: Colors.green,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 16),
            _buildInfoRow('用户ID', authState.user?['id'] ?? '未知'),
            _buildInfoRow('手机号', authState.user?['phone'] ?? '未设置'),
            _buildInfoRow('部门', authState.user?['department'] ?? '未设置'),
            _buildInfoRow('职位', authState.user?['position'] ?? '未设置'),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 80,
            child: Text(
              label,
              style: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentOrganizationCard(BuildContext context, Organization? organization) {
    // 添加调试信息
    print('🔍 _buildCurrentOrganizationCard: organization=$organization');
    print('🔍 organization?.name: ${organization?.name}');
    print('🔍 organization?.id: ${organization?.id}');
    
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.business,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  '当前组织',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (organization != null) ...[
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                    child: Text(
                      organization.name.substring(0, 1).toUpperCase(),
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          organization.name,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        if (organization.description != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            organization.description!,
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ] else ...[
              const Text(
                '未选择组织',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const OrganizationManagementScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.business_center),
                label: const Text('管理组织'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuSection(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '功能菜单',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            _buildMenuItem(
              context,
              Icons.settings,
              '设置',
              '个人设置和偏好',
              () {
                // 处理设置
              },
            ),
            _buildMenuItem(
              context,
              Icons.notifications,
              '通知',
              '消息和通知设置',
              () {
                // 处理通知
              },
            ),
            _buildMenuItem(
              context,
              Icons.security,
              '安全',
              '密码和安全设置',
              () {
                // 处理安全
              },
            ),
            _buildMenuItem(
              context,
              Icons.help_outline,
              '帮助',
              '帮助文档和支持',
              () {
                // 处理帮助
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'settings':
        // 处理设置
        break;
      case 'logout':
        _showLogoutDialog(context);
        break;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('退出登录'),
        content: const Text('确定要退出登录吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              ref.read(authProvider.notifier).logout();
            },
            child: const Text('确定'),
          ),
        ],
      ),
    );
  }
}