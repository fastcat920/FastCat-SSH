import 'dart:async';
import 'dart:io';
import 'package:dartssh2/dartssh2.dart';
import 'package:fastcat_ssh/core/error_message.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'authentication, network and SFTP errors have actionable Chinese messages',
    () {
      expect(
        errorMessage(SSHAuthFailError('All authentication methods failed')),
        contains('身份验证失败'),
      );
      expect(
        errorMessage(
          const SocketException('Failed host lookup: secret.example'),
        ),
        contains('域名解析失败'),
      );
      expect(errorMessage(TimeoutException('timeout')), contains('超时'));
      expect(
        errorMessage(SftpStatusError(3, 'Permission denied')),
        contains('权限不足'),
      );
      expect(errorMessage(SftpStatusError(2, 'No such file')), contains('不存在'));
      expect(errorMessage(StateError('请先连接服务器')), '请先连接服务器');
      expect(
        errorMessage(Exception('password=secret')),
        isNot(contains('secret')),
      );
      expect(errorMessage(Exception('unrecognized error')), contains('操作失败'));
    },
  );
}
