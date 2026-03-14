import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/points_formula_provider.dart';
import '../providers/project_provider.dart';
import '../models/points_formula.dart';
import '../widgets/formula_expression_field.dart';

class PointsFormulaManagementScreen extends ConsumerWidget {
  const PointsFormulaManagementScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Column(
      children: [
        // 顶部工具栏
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
              // 页面标题
              Text(
                '积分公式管理',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              // 操作按钮
              _buildActionButtons(context, ref, colorScheme),
            ],
          ),
        ),
        
        // 主要内容区域
        Expanded(
          child: _buildMainContent(context, ref),
        ),
      ],
    );
  }

  Widget _buildActionButtons(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    return Row(
      children: [
        // 新建公式按钮
        ElevatedButton.icon(
          onPressed: () {
            _showCreateFormulaDialog(context, ref);
          },
          icon: const Icon(Icons.add, size: 16),
          label: const Text('新建公式'),
          style: ElevatedButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 导入公式按钮
        OutlinedButton.icon(
          onPressed: () {
            // 导入公式
          },
          icon: const Icon(Icons.upload, size: 16),
          label: const Text('导入'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
        const SizedBox(width: 8),
        
        // 导出公式按钮
        OutlinedButton.icon(
          onPressed: () {
            // 导出公式
          },
          icon: const Icon(Icons.download, size: 16),
          label: const Text('导出'),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          ),
        ),
      ],
    );
  }

  Widget _buildMainContent(BuildContext context, WidgetRef ref) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 统计信息
          _buildStatsCards(context, ref, colorScheme),
          
          const SizedBox(height: 24),
          
          // 公式列表
          Expanded(
            child: _buildFormulaList(context, ref, colorScheme),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final stats = ref.watch(pointsFormulaStatsProvider);
    
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildStatCard(
                context,
                '总公式数',
                stats.totalFormulas.toString(),
                Icons.functions,
                Colors.blue,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '活跃公式',
                stats.activeFormulas.toString(),
                Icons.check_circle,
                Colors.green,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '停用公式',
                stats.inactiveFormulas.toString(),
                Icons.pause_circle,
                Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatCard(
                context,
                '公式总数',
                stats.totalFormulas.toString(),
                Icons.calculate,
                Colors.purple,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        // 刷新按钮
        Row(
          children: [
            const Spacer(),
            OutlinedButton.icon(
              onPressed: () async {
                try {
                  await ref.read(pointsFormulasProvider.notifier).loadFormulas();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('数据已刷新')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('刷新失败: $e')),
                    );
                  }
                }
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: const Text('刷新数据'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatCard(BuildContext context, String title, String value, IconData icon, Color color) {
    final colorScheme = Theme.of(context).colorScheme;
    
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: colorScheme.shadow.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                icon,
                color: color,
                size: 24,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormulaList(BuildContext context, WidgetRef ref, ColorScheme colorScheme) {
    final formulas = ref.watch(pointsFormulasProvider);
    
    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: colorScheme.outline.withOpacity(0.2),
        ),
      ),
      child: Column(
        children: [
          // 表格头部
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: colorScheme.surfaceVariant.withOpacity(0.3),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
            ),
            child: Row(
              children: [
                Expanded(flex: 2, child: Text('公式名称', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(flex: 3, child: Text('积分公式', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(flex: 2, child: Text('描述', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('分类', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('状态', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
                Expanded(child: Text('操作', style: TextStyle(fontWeight: FontWeight.w600, color: colorScheme.onSurface))),
              ],
            ),
          ),
          
          // 表格内容
          Expanded(
            child: formulas.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.functions,
                          size: 64,
                          color: colorScheme.onSurface.withOpacity(0.3),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          '暂无积分公式',
                          style: TextStyle(
                            fontSize: 16,
                            color: colorScheme.onSurface.withOpacity(0.6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '点击"新建公式"创建第一个积分公式',
                          style: TextStyle(
                            fontSize: 14,
                            color: colorScheme.onSurface.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: formulas.length,
                    itemBuilder: (context, index) {
                      final formula = formulas[index];
                      final isEnabled = formula.isActive;
                      
                      return Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: colorScheme.outline.withOpacity(0.1),
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                formula.name,
                                style: TextStyle(
                                  color: colorScheme.onSurface,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: colorScheme.surfaceVariant.withOpacity(0.3),
                                  borderRadius: BorderRadius.circular(6),
                                  border: Border.all(
                                    color: colorScheme.outline.withOpacity(0.2),
                                  ),
                                ),
                                child: Text(
                                  formula.formula,
                                  style: TextStyle(
                                    color: colorScheme.onSurface,
                                    fontSize: 12,
                                    fontFamily: 'monospace',
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                formula.description,
                                style: TextStyle(
                                  color: colorScheme.onSurface.withOpacity(0.8),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: formula.isActive ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  formula.isActive ? '启用' : '停用',
                                  style: TextStyle(
                                    color: formula.isActive ? Colors.green : Colors.red,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: isEnabled ? Colors.green.withOpacity(0.1) : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  isEnabled ? '启用' : '停用',
                                  style: TextStyle(
                                    color: isEnabled ? Colors.green : Colors.orange,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                            Expanded(
                              child: Row(
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      _showFormulaDetails(context, formula);
                                    },
                                    icon: const Icon(Icons.visibility, size: 16),
                                    tooltip: '查看详情',
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      _showEditFormulaDialog(context, ref, formula);
                                    },
                                    icon: const Icon(Icons.edit, size: 16),
                                    tooltip: '编辑公式',
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      _toggleFormulaStatus(context, ref, formula);
                                    },
                                    icon: Icon(
                                      isEnabled ? Icons.pause : Icons.play_arrow,
                                      size: 16,
                                    ),
                                    tooltip: isEnabled ? '停用' : '启用',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showCreateFormulaDialog(BuildContext context, WidgetRef ref) {
    final taskVariables = ref.read(taskVariablesProvider);
    final nameController = TextEditingController();
    final descriptionController = TextEditingController();
    final formulaController = TextEditingController();
    
    // 获取第一个可用的项目ID
    String selectedProjectId = '';
    final projectsAsync = ref.read(projectProvider);
    projectsAsync.whenData((projects) {
      if (projects.isNotEmpty) {
        selectedProjectId = projects.first.id;
      }
    });

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('新建积分公式'),
          content: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '公式名称',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: '公式描述',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // 公式表达式输入框
                FormulaExpressionField(
                  initialValue: formulaController.text,
                  onChanged: (value) {
                    formulaController.text = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入公式表达式';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || 
                    descriptionController.text.isEmpty || 
                    formulaController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写所有必填字段')),
                  );
                  return;
                }

                try {
                  final formula = PointsFormula(
                    id: '', // 将由Manifest生成
                    name: nameController.text,
                    description: descriptionController.text,
                    formula: formulaController.text,
                    isActive: true,
                    usersId: '', // 暂时为空，后续可以关联到具体用户
                    createdBy: 'system', // 系统创建
                    createdAt: DateTime.now(),
                    updatedAt: DateTime.now(),
                  );

                  await ref.read(pointsFormulasProvider.notifier).createFormula(formula);
                  Navigator.of(context).pop();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('积分公式创建成功')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('创建失败: $e')),
                  );
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditFormulaDialog(BuildContext context, WidgetRef ref, PointsFormula formula) {
    final taskVariables = ref.read(taskVariablesProvider);
    final nameController = TextEditingController(text: formula.name);
    final descriptionController = TextEditingController(text: formula.description);
    final formulaController = TextEditingController(text: formula.formula);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('编辑积分公式'),
          content: SizedBox(
            width: 600,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: '公式名称',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: descriptionController,
                  decoration: const InputDecoration(
                    labelText: '公式描述',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                
                // 公式表达式输入框
                FormulaExpressionField(
                  initialValue: formulaController.text,
                  onChanged: (value) {
                    formulaController.text = value;
                  },
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return '请输入公式表达式';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('取消'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (nameController.text.isEmpty || 
                    descriptionController.text.isEmpty || 
                    formulaController.text.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('请填写所有必填字段')),
                  );
                  return;
                }

                try {
                  final updatedFormula = formula.copyWith(
                    name: nameController.text,
                    description: descriptionController.text,
                    formula: formulaController.text,
                    updatedAt: DateTime.now(),
                  );

                  await ref.read(pointsFormulasProvider.notifier).updateFormula(updatedFormula);
                  Navigator.of(context).pop();
                  
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('积分公式更新成功')),
                  );
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('更新失败: $e')),
                  );
                }
              },
              child: const Text('保存'),
            ),
          ],
        ),
      ),
    );
  }

  void _showFormulaDetails(BuildContext context, PointsFormula formula) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(formula.name),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildDetailRow('描述', formula.description),
              _buildDetailRow('公式表达式', formula.formula),
              _buildDetailRow('状态', formula.isActive ? '启用' : '停用'),
              _buildDetailRow('创建时间', formula.createdAt != null 
                  ? '${formula.createdAt!.year}-${formula.createdAt!.month.toString().padLeft(2, '0')}-${formula.createdAt!.day.toString().padLeft(2, '0')}'
                  : '未知'),
              _buildDetailRow('更新时间', formula.updatedAt != null 
                  ? '${formula.updatedAt!.year}-${formula.updatedAt!.month.toString().padLeft(2, '0')}-${formula.updatedAt!.day.toString().padLeft(2, '0')}'
                  : '未知'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('关闭'),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 80,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value),
          ),
        ],
      ),
    );
  }

  void _toggleFormulaStatus(BuildContext context, WidgetRef ref, PointsFormula formula) {
    final currentStatus = formula.isActive;
    final newStatus = !currentStatus;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('${newStatus ? '启用' : '停用'}公式'),
        content: Text('确定要${newStatus ? '启用' : '停用'}公式"${formula.name}"吗？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('取消'),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                await ref.read(pointsFormulasProvider.notifier).toggleFormulaStatus(formula.id);
                Navigator.of(context).pop();
                
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('公式已${newStatus ? '启用' : '停用'}')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('操作失败: $e')),
                );
              }
            },
            child: Text(newStatus ? '启用' : '停用'),
          ),
        ],
      ),
    );
  }
}
