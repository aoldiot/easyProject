import 'package:flutter/material.dart';

/// 错误处理工具类
class ErrorHandler {
  /// 处理API错误并返回用户友好的错误消息
  static String getErrorMessage(dynamic error) {
    if (error is Exception) {
      final errorString = error.toString();
      
      // 检查是否是权限不足错误
      if (errorString.contains('403') || 
          errorString.contains('Forbidden') || 
          errorString.contains('权限不足')) {
        return '权限不足，无法执行此操作';
      }
      
      // 检查是否是网络错误
      if (errorString.contains('网络') || 
          errorString.contains('Network') ||
          errorString.contains('timeout')) {
        return '网络连接失败，请检查网络设置';
      }
      
      // 检查是否是服务器错误
      if (errorString.contains('500') || 
          errorString.contains('Internal Server Error')) {
        return '服务器内部错误，请稍后重试';
      }
      
      // 检查是否是未找到资源错误
      if (errorString.contains('404') || 
          errorString.contains('Not Found')) {
        return '请求的资源不存在';
      }
      
      // 检查是否是参数错误
      if (errorString.contains('400') || 
          errorString.contains('Bad Request')) {
        return '请求参数错误';
      }
      
      // 默认错误消息
      return '操作失败，请稍后重试';
    }
    
    return '未知错误';
  }
  
  /// 显示错误提示
  static void showErrorSnackBar(BuildContext context, dynamic error) {
    final message = getErrorMessage(error);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Theme.of(context).colorScheme.error,
        duration: const Duration(seconds: 3),
      ),
    );
  }
  
  /// 显示成功提示
  static void showSuccessSnackBar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }
  
  /// 检查是否是权限不足错误
  static bool isPermissionError(dynamic error) {
    if (error is Exception) {
      final errorString = error.toString();
      return errorString.contains('403') || 
             errorString.contains('Forbidden') || 
             errorString.contains('权限不足');
    }
    return false;
  }
}
