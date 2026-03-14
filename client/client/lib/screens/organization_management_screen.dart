import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/organization.dart';
import '../providers/organization_provider.dart';
import '../providers/auth_provider.dart';
import '../services/manifest_service.dart';
import '../widgets/create_organization_dialog.dart';
import '../widgets/edit_organization_dialog.dart';

class OrganizationManagementScreen extends ConsumerStatefulWidget {
  const OrganizationManagementScreen({super.key});

  @override
  ConsumerState<OrganizationManagementScreen> createState() => _OrganizationManagementScreenState();
}

class _OrganizationManagementScreenState extends ConsumerState<OrganizationManagementScreen> {
  @override
  void initState() {
    super.initState();
    // 加载组织列表
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(organizationListProvider.notifier).loadOrganizations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final organizationsAsync = ref.watch(organizationListProvider);
    final selectedOrganizationId = ref.watch(selectedOrganizationIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('我的组织'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.read(organizationListProvider.notifier).loadOrganizations();
            },
            tooltip: '刷新',
          ),
        ],
      ),
      body: organizationsAsync.when(
        data: (organizations) => _buildOrganizationList(organizations, selectedOrganizationId),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: Colors.red.withOpacity(0.6),
              ),
              const SizedBox(height: 16),
              Text(
                '加载我的组织失败',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                error.toString(),
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () {
                  ref.read(organizationListProvider.notifier).loadOrganizations();
                },
                icon: const Icon(Icons.refresh),
                label: const Text('重试'),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreateOrganizationDialog(context),
        icon: const Icon(Icons.add),
        label: const Text('创建组织'),
      ),
    );
  }

  Widget _buildOrganizationList(List<Organization> organizations, String? selectedId) {
    if (organizations.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.business_outlined,
              size: 64,
              color: Colors.grey.withOpacity(0.6),
            ),
            const SizedBox(height: 16),
            Text(
              '暂无组织',
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '您还没有加入任何组织\n点击右下角按钮创建第一个组织',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: organizations.length,
      itemBuilder: (context, index) {
        final organization = organizations[index];
        final isSelected = selectedId == organization.id;

        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          elevation: isSelected ? 4 : 1,
          color: isSelected 
              ? Theme.of(context).colorScheme.primaryContainer
              : null,
          child: ListTile(
            leading: CircleAvatar(
              backgroundColor: isSelected 
                  ? Theme.of(context).colorScheme.primary
                  : Colors.grey[400],
              child: Icon(
                Icons.business,
                color: isSelected 
                    ? Theme.of(context).colorScheme.onPrimary
                    : Colors.white,
              ),
            ),
            title: Text(
              organization.name,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected 
                    ? Theme.of(context).colorScheme.onPrimaryContainer
                    : null,
              ),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (organization.description != null && organization.description!.isNotEmpty)
                  Text(
                    organization.description!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.8)
                          : Colors.grey[600],
                    ),
                  ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(
                      Icons.people_outline,
                      size: 14,
                      color: isSelected 
                          ? Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.6)
                          : Colors.grey[500],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      organization.isActive ? '活跃' : '非活跃',
                      style: TextStyle(
                        fontSize: 12,
                        color: isSelected 
                            ? Theme.of(context).colorScheme.onPrimaryContainer.withOpacity(0.6)
                            : Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '当前组织',
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (value) => _handleMenuAction(value, organization),
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit, size: 20),
                          SizedBox(width: 8),
                          Text('编辑'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'switch',
                      child: Row(
                        children: [
                          Icon(Icons.swap_horiz, size: 20),
                          SizedBox(width: 8),
                          Text('切换到此组织'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('删除', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
            onTap: () => _switchToOrganization(organization),
          ),
        );
      },
    );
  }

  void _handleMenuAction(String action, Organization organization) {
    switch (action) {
      case 'edit':
        _showEditOrganizationDialog(context, organization);
        break;
      case 'switch':
        _switchToOrganization(organization);
        break;
      case 'delete':
        _showDeleteConfirmation(organization);
        break;
    }
  }

  void _switchToOrganization(Organization organization) async {
    try {
      print('🔄 开始切换组织: ${organization.name} (ID: ${organization.id})');
      
      // 更新本地状态
      ref.read(selectedOrganizationIdProvider.notifier).state = organization.id;
      print('✅ 已更新本地状态');
      
      // 获取当前用户信息
      final authState = ref.read(authProvider);
      print('🔍 认证状态: user=${authState.user != null}, token=${authState.token != null}');
      
      if (authState.user != null && authState.token != null) {
        final userId = authState.user!['id'] as String;
        print('🔍 用户ID: $userId');
        print('🔍 当前用户信息: ${authState.user}');
        print('🔍 当前token: ${authState.token?.substring(0, 20)}...');
        
        // 更新用户表中的currentOrganizationId
        print('🚀 发起PATCH请求更新用户组织...');
        final manifestService = ManifestService();
        try {
          await manifestService.updateUserCurrentOrganization(
            userId, 
            organization.id, 
            token: authState.token!
          );
          print('✅ PATCH请求完成');
        } catch (e) {
          print('❌ PATCH请求失败: $e');
          throw e; // 重新抛出异常以便上层处理
        }
        
        // 更新认证状态中的用户信息
        print('🔄 刷新用户信息...');
        try {
          await ref.read(authProvider.notifier).refreshUserInfo();
          print('✅ 用户信息刷新完成');
        } catch (e) {
          print('❌ 刷新用户信息失败: $e');
          // 不重新抛出异常，因为PATCH请求已经成功
        }
      } else {
        print('❌ 认证信息不完整，跳过PATCH请求');
        print('❌ user: ${authState.user}, token: ${authState.token != null}');
      }
      
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('已切换到组织: ${organization.name}'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      print('❌ 切换组织失败: $e');
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('切换组织失败: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  void _showCreateOrganizationDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => const CreateOrganizationDialog(),
    );
  }

  void _showEditOrganizationDialog(BuildContext context, Organization organization) {
    showDialog(
      context: context,
      builder: (context) => EditOrganizationDialog(organization: organization),
    );
  }

  void _showDeleteConfirmation(Organization organization) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('确认删除'),
        content: Text('确定要删除组织 "${organization.name}" 吗？此操作不可撤销。'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.of(context).pop();
              try {
                await ref.read(organizationListProvider.notifier).deleteOrganization(organization.id);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('组织 "${organization.name}" 已删除'),
                      backgroundColor: Colors.green,
                    ),
                  );
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('删除失败: $e'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('删除'),
          ),
        ],
      ),
    );
  }
}
