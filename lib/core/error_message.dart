import 'dart:async';
import 'dart:io';
import 'package:dartssh2/dartssh2.dart';

/// User-facing messages never expose arbitrary server responses or credentials.
String errorMessage(Object error) {
  final raw = error.toString();
  final text = raw.toLowerCase();
  if (error is SSHAuthFailError) {
    return '身份验证失败，请检查用户名、密码或私钥，并确认服务器允许该登录方式';
  }
  if (error is SftpStatusError) {
    return switch (error.code) {
      2 => '文件或目录不存在，请刷新后重试',
      3 => '权限不足，请检查当前账号的文件访问权限',
      6 || 7 => '文件连接已断开，请重新连接服务器',
      8 => '服务器不支持此文件操作',
      _ => '文件操作失败，请检查路径、权限及服务器状态',
    };
  }
  if (error is TimeoutException ||
      text.contains('timed out') ||
      text.contains('timeout')) {
    return '连接或操作超时，请检查网络和服务器状态后重试';
  }
  if (text.contains('failed host lookup') ||
      text.contains('name or service not known') ||
      text.contains('nodename nor servname')) {
    return '域名解析失败，请检查服务器地址和网络';
  }
  if (text.contains('connection refused')) {
    return '服务器拒绝连接，请检查端口及服务器是否开启 SSH 服务';
  }
  if (text.contains('network is unreachable') ||
      text.contains('no route to host')) {
    return '无法访问服务器，请检查网络、路由或防火墙';
  }
  if (text.contains('permission denied') || text.contains('access denied')) {
    return '权限不足，请检查账号或文件访问权限';
  }
  if (text.contains('connection reset') ||
      text.contains('broken pipe') ||
      text.contains('connection closed')) {
    return '连接已中断，请重新连接服务器';
  }
  if (text.contains('no space left')) return '存储空间不足，请清理空间后重试';
  if (text.contains('no such file')) return '文件或目录不存在，请检查路径';
  if (error is SocketException) return '网络连接失败，请检查服务器地址、端口和网络';
  if (text.contains('platformexception')) return '系统服务访问失败，请检查系统授权后重试';
  if (text.contains('secretbox') || text.contains('authenticationerror')) {
    return '备份解密失败，请检查备份密码及文件完整性';
  }
  // Preserve deliberate application messages, including paths and command names.
  if (error is StateError &&
      RegExp(r'[\u4e00-\u9fff]').hasMatch(error.message)) {
    return error.message;
  }
  if (error is FormatException &&
      RegExp(r'[\u4e00-\u9fff]').hasMatch(error.message)) {
    return error.message;
  }
  if (RegExp(r'^[\u4e00-\u9fff]').hasMatch(raw) &&
      !RegExp(r'Exception|Error\(').hasMatch(raw)) {
    return raw;
  }
  return '操作失败，请检查连接、输入内容和系统权限后重试';
}
