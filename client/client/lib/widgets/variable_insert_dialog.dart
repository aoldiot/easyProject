import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/points_formula.dart';
import '../providers/points_formula_provider.dart';

class VariableInsertDialog extends ConsumerWidget {
  final String currentFormula;
  final Function(String) onFormulaUpdated;

  const VariableInsertDialog({
    super.key,
    required this.currentFormula,
    required this.onFormulaUpdated,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final taskVariables = ref.watch(taskVariablesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    
    return Dialog(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: _VariableInsertDialogContent(
          currentFormula: currentFormula,
          onFormulaUpdated: onFormulaUpdated,
          taskVariables: taskVariables,
          colorScheme: colorScheme,
        ),
      ),
    );
  }
}

class _VariableInsertDialogContent extends StatefulWidget {
  final String currentFormula;
  final Function(String) onFormulaUpdated;
  final List<TaskVariable> taskVariables;
  final ColorScheme colorScheme;

  const _VariableInsertDialogContent({
    required this.currentFormula,
    required this.onFormulaUpdated,
    required this.taskVariables,
    required this.colorScheme,
  });

  @override
  State<_VariableInsertDialogContent> createState() => _VariableInsertDialogContentState();
}

class _VariableInsertDialogContentState extends State<_VariableInsertDialogContent> {
  final TextEditingController _formulaController = TextEditingController();
  String _selectedOperator = '+';

  @override
  void initState() {
    super.initState();
    _formulaController.text = widget.currentFormula;
  }

  @override
  void dispose() {
    _formulaController.dispose();
    super.dispose();
  }

  void _insertVariable(String variableName) {
    final currentFormula = _formulaController.text;
    final cursorPosition = _formulaController.selection.baseOffset;
    
    String newFormula;
    if (currentFormula.isEmpty) {
      newFormula = variableName;
    } else {
      // 在光标位置插入变量和操作符
      final beforeCursor = currentFormula.substring(0, cursorPosition);
      final afterCursor = currentFormula.substring(cursorPosition);
      
      // 如果光标前有内容且不是操作符，则添加操作符
      if (beforeCursor.isNotEmpty && 
          !beforeCursor.endsWith('+') && 
          !beforeCursor.endsWith('-') && 
          !beforeCursor.endsWith('*') && 
          !beforeCursor.endsWith('/') &&
          !beforeCursor.endsWith('(')) {
        newFormula = '$beforeCursor $_selectedOperator $variableName$afterCursor';
      } else {
        newFormula = '$beforeCursor$variableName$afterCursor';
      }
    }
    
    _formulaController.text = newFormula;
    _formulaController.selection = TextSelection.collapsed(
      offset: _formulaController.text.length,
    );
  }

  void _insertOperator(String operator) {
    final currentFormula = _formulaController.text;
    final cursorPosition = _formulaController.selection.baseOffset;
    
    final beforeCursor = currentFormula.substring(0, cursorPosition);
    final afterCursor = currentFormula.substring(cursorPosition);
    
    _formulaController.text = '$beforeCursor $operator $afterCursor';
    _formulaController.selection = TextSelection.collapsed(
      offset: cursorPosition + operator.length + 2,
    );
  }

  void _insertParentheses() {
    final currentFormula = _formulaController.text;
    final cursorPosition = _formulaController.selection.baseOffset;
    
    final beforeCursor = currentFormula.substring(0, cursorPosition);
    final afterCursor = currentFormula.substring(cursorPosition);
    
    _formulaController.text = '$beforeCursor($afterCursor)';
    _formulaController.selection = TextSelection.collapsed(
      offset: cursorPosition + 1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = widget.colorScheme;
    
    return Dialog(
      child: Container(
        width: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 标题
            Row(
              children: [
                Icon(Icons.functions, color: colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  '公式编辑器',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: colorScheme.onSurface,
                  ),
                ),
                const Spacer(),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 20),
            
            // 公式输入框
            TextField(
              controller: _formulaController,
              decoration: InputDecoration(
                labelText: '公式表达式',
                border: const OutlineInputBorder(),
                hintText: '例如: completed_tasks * 10 + task_quality_score',
                helperText: '点击下方变量和操作符快速插入',
              ),
              maxLines: 3,
              style: const TextStyle(
                fontFamily: 'monospace',
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 16),
            
            // 操作符选择
            Text(
              '操作符',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: ['+', '-', '*', '/', '(', ')'].map((op) {
                return ElevatedButton(
                  onPressed: () => _insertOperator(op),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: colorScheme.primary.withOpacity(0.1),
                    foregroundColor: colorScheme.primary,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                  child: Text(op),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            
            // 变量选择
            Text(
              '可用变量',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 14,
                color: colorScheme.onSurface,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                border: Border.all(color: colorScheme.outline.withOpacity(0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: widget.taskVariables.map((variable) {
                  return GestureDetector(
                    onTap: () => _insertVariable(variable.variableName),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.blue.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue.withOpacity(0.3)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(variable.icon, size: 14, color: Colors.blue),
                          const SizedBox(width: 4),
                          Text(
                            variable.name,
                            style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 20),
            
            // 操作按钮
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('取消'),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: () {
                    widget.onFormulaUpdated(_formulaController.text);
                    Navigator.of(context).pop();
                  },
                  child: const Text('确定'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
