import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/member_provider.dart';
import '../providers/auth_provider.dart';
import '../services/manifest_service.dart';

class AddMemberDialog extends ConsumerStatefulWidget {
  const AddMemberDialog({super.key});

  @override
  ConsumerState<AddMemberDialog> createState() => _AddMemberDialogState();
}

class _AddMemberDialogState extends ConsumerState<AddMemberDialog> {
  final _formKey = GlobalKey<FormState>();
  final _searchController = TextEditingController();
  
  String _selectedRole = 'member';
  String? _selectedUserId;
  String? _selectedUserName;
  String? _selectedUserEmail;
  
  bool _isLoading = false;
  bool _isSearching = false;
  List<Map<String, dynamic>> _searchResults = [];
  
  final ManifestService _manifestService = ManifestService();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('添加成员'),
      content: SizedBox(
        width: 400,
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 搜索用户
              _buildUserSearchField(),
              const SizedBox(height: 16),
              
              // 搜索结果
              if (_isSearching)
                const Center(child: CircularProgressIndicator())
              else if (_searchResults.isNotEmpty)
                _buildSearchResults()
              else if (_searchController.text.isNotEmpty && !_isSearching)
                const Text('未找到用户', style: TextStyle(color: Colors.grey)),
              
              // 选中的用户信息
              if (_selectedUserId != null) ...[
                _buildSelectedUserInfo(),
                const SizedBox(height: 16),
              ],
              
              // 角色选择
              _buildRoleSelector(),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _isLoading ? null : () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        ElevatedButton(
          onPressed: _isLoading ? null : _addMember,
          child: _isLoading
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Text('添加'),
        ),
      ],
    );
  }

  Widget _buildUserSearchField() {
    return TextFormField(
      controller: _searchController,
      decoration: InputDecoration(
        labelText: '搜索用户',
        hintText: '输入用户名或邮箱',
        prefixIcon: const Icon(Icons.search),
        suffixIcon: _searchController.text.isNotEmpty
            ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  setState(() {
                    _searchResults = [];
                    _selectedUserId = null;
                    _selectedUserName = null;
                    _selectedUserEmail = null;
                  });
                },
              )
            : null,
        border: const OutlineInputBorder(),
      ),
      onChanged: _searchUsers,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '请输入搜索关键词';
        }
        if (_selectedUserId == null) {
          return '请选择一个用户';
        }
        return null;
      },
    );
  }

  Widget _buildSearchResults() {
    return Container(
      height: 200,
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: ListView.builder(
        itemCount: _searchResults.length,
        itemBuilder: (context, index) {
          final user = _searchResults[index];
          final isSelected = _selectedUserId == user['id'];
          
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: Text(
                (user['name'] ?? 'U').substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Colors.white),
              ),
            ),
            title: Text(user['name'] ?? '未知用户'),
            subtitle: Text(user['email'] ?? ''),
            trailing: isSelected ? const Icon(Icons.check, color: Colors.green) : null,
            selected: isSelected,
            onTap: () {
              setState(() {
                _selectedUserId = user['id'];
                _selectedUserName = user['name'];
                _selectedUserEmail = user['email'];
              });
            },
          );
        },
      ),
    );
  }

  Widget _buildSelectedUserInfo() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.blue.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue.shade200),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: Theme.of(context).colorScheme.primary,
            child: Text(
              (_selectedUserName ?? 'U').substring(0, 1).toUpperCase(),
              style: const TextStyle(color: Colors.white),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _selectedUserName ?? '未知用户',
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  _selectedUserEmail ?? '',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 20),
            onPressed: () {
              setState(() {
                _selectedUserId = null;
                _selectedUserName = null;
                _selectedUserEmail = null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRoleSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('角色', style: TextStyle(fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _selectedRole,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
          items: const [
            DropdownMenuItem(value: 'member', child: Text('成员')),
            DropdownMenuItem(value: 'admin', child: Text('管理员')),
            DropdownMenuItem(value: 'viewer', child: Text('访客')),
          ],
          onChanged: (value) {
            setState(() {
              _selectedRole = value ?? 'member';
            });
          },
        ),
      ],
    );
  }


  Future<void> _searchUsers(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _isSearching = false;
      });
      return;
    }

    setState(() {
      _isSearching = true;
    });

    try {
      final response = await _manifestService.searchUsers(query.trim());
      final users = response['data'] as List? ?? [];
      
      setState(() {
        _searchResults = users.cast<Map<String, dynamic>>();
        _isSearching = false;
      });
    } catch (e) {
      setState(() {
        _isSearching = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('搜索用户失败: $e')),
        );
      }
    }
  }

  Future<void> _addMember() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final authState = ref.read(authProvider);
      if (authState.token == null) {
        throw Exception('用户未登录');
      }

      await ref.read(memberListProvider.notifier).addMember(
        userId: _selectedUserId!,
        role: _selectedRole,
        token: authState.token!,
      );

      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('成员添加成功')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('添加成员失败: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }
}
