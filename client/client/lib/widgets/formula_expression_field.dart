import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/points_formula.dart';
import '../providers/points_formula_provider.dart';

class FormulaExpressionField extends ConsumerStatefulWidget {
  final String initialValue;
  final Function(String) onChanged;
  final String? Function(String?)? validator;

  const FormulaExpressionField({
    super.key,
    required this.initialValue,
    required this.onChanged,
    this.validator,
  });

  @override
  ConsumerState<FormulaExpressionField> createState() => _FormulaExpressionFieldState();
}

class _FormulaExpressionFieldState extends ConsumerState<FormulaExpressionField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _showSelection = true; // 固定显示选择区域
  String _currentExpression = '';

  // 支持的运算符号
  final List<String> _operators = ['+', '-', '*', '/', '(', ')', '==', '!=', '>', '<', '>=', '<='];

  @override
  void initState() {
    super.initState();
    _controller.text = widget.initialValue;
    _currentExpression = widget.initialValue;
  }

  @override
  void didUpdateWidget(FormulaExpressionField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _controller.text = widget.initialValue;
      _currentExpression = widget.initialValue;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }


  void _insertVariable(String variableName) {
    final text = _controller.text;
    final cursor = _controller.selection.baseOffset;
    
    // 简单插入：在光标位置插入变量
    final newText = text.substring(0, cursor) + variableName + text.substring(cursor);
    
    _controller.text = newText;
    _controller.selection = TextSelection.collapsed(offset: cursor + variableName.length);
    
    setState(() {
      _currentExpression = newText;
    });
    
    // 通知父组件
    widget.onChanged(newText);
  }

  void _insertOperator(String operator) {
    final text = _controller.text;
    final cursor = _controller.selection.baseOffset;
    
    final newText = text.substring(0, cursor) + operator + text.substring(cursor);
    
    _controller.text = newText;
    _controller.selection = TextSelection.collapsed(offset: cursor + operator.length);
    
    setState(() {
      _currentExpression = newText;
    });
    
    widget.onChanged(newText);
  }

  void _clearFormula() {
    _controller.clear();
    setState(() {
      _currentExpression = '';
    });
    widget.onChanged('');
  }

  bool _validateExpression(String expression) {
    if (expression.isEmpty) return true;
    
    try {
      // 检查括号匹配
      int parentheses = 0;
      for (int i = 0; i < expression.length; i++) {
        if (expression[i] == '(') parentheses++;
        if (expression[i] == ')') parentheses--;
        if (parentheses < 0) return false;
      }
      if (parentheses != 0) return false;
      
      return true;
    } catch (e) {
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final taskVariables = ref.watch(taskVariablesProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isValid = _validateExpression(_currentExpression);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 公式表达式输入框
        Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: isValid ? Colors.grey.withOpacity(0.5) : Colors.red,
              width: 1,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focusNode,
            decoration: InputDecoration(
              hintText: '例如: completed_tasks * 10 + delayed_tasks * (-5)',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: _currentExpression.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 20),
                      onPressed: _clearFormula,
                    )
                  : null,
            ),
            style: const TextStyle(
              fontFamily: 'monospace',
              fontSize: 14,
            ),
            maxLines: null,
            onChanged: (value) {
              setState(() {
                _currentExpression = value;
              });
              widget.onChanged(value);
            },
          ),
        ),
        
        // 变量和运算符选择区域
        if (_showSelection) ...[
          const SizedBox(height: 8),
          
          // 变量选择
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '选择变量',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: taskVariables.map((variable) {
                    return GestureDetector(
                      onTap: () => _insertVariable(variable.name),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.1),
                          border: Border.all(color: colorScheme.primary.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              variable.icon,
                              size: 14,
                              color: colorScheme.primary,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              variable.name,
                              style: TextStyle(
                                color: colorScheme.primary,
                                fontWeight: FontWeight.w500,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 8),
          
          // 运算符选择
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.grey.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '选择运算符',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey[700],
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _operators.map((op) {
                    return GestureDetector(
                      onTap: () => _insertOperator(op),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.blue.withOpacity(0.1),
                          border: Border.all(color: Colors.blue.withOpacity(0.3)),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          op,
                          style: const TextStyle(
                            color: Colors.blue,
                            fontWeight: FontWeight.w500,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ],
        
        // 验证错误提示
        if (!isValid && _currentExpression.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, size: 16, color: Colors.red[700]),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '公式表达式语法错误，请检查运算符和括号',
                    style: TextStyle(
                      color: Colors.red[700],
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        
        // 帮助文本
        const SizedBox(height: 4),
        Text(
          '点击输入框显示变量和运算符选择，支持手动输入',
          style: TextStyle(
            fontSize: 12,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }
}