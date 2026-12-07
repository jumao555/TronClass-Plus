import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:tronclass/auth/account_note_dialog.dart';
import 'package:tronclass/auth/login_controller.dart';
import 'package:tronclass/auth/login_error_history_dialog.dart';
import 'package:tronclass/routes.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  Future<void> _openIssue(BuildContext context) async {
    var opened = false;
    try {
      opened = await launchUrl(
        Uri.parse('https://github.com/jumao555/TronClass-Plus/issues/new'),
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      // A missing browser must not interrupt the login page.
    }
    if (!opened &&
        context.mounted &&
        ModalRoute.of(context)?.isCurrent == true) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('无法打开 GitHub，请稍后重试')));
    }
  }

  @override
  Widget build(BuildContext context) {
    String? initialUsername;
    String? initialPassword;
    var addingAccount = false;
    final args = Get.arguments;
    if (args is String) {
      initialUsername = args;
    } else if (args is Map) {
      final map = Map<String, dynamic>.from(args);
      final user = map['username'];
      final pass = map['password'];
      addingAccount = map['addingAccount'] == true;
      if (user is String) initialUsername = user;
      if (pass is String) initialPassword = pass;
    }

    return GetBuilder<LoginController>(
      global: false,
      autoRemove: false,
      dispose: (state) => state.controller?.onDelete(),
      init: LoginController(
        initialUsername: initialUsername,
        initialPassword: initialPassword,
        addingAccount: addingAccount,
      ),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: Text(addingAccount ? '添加账号' : '登录'),
            actions: [
              Obx(
                () => IconButton(
                  tooltip: '登录报错历史',
                  icon: const Icon(Icons.history),
                  onPressed: controller.isSubmitting.value
                      ? null
                      : () => showDialog<void>(
                          context: context,
                          builder: (_) => const LoginErrorHistoryDialog(),
                        ),
                ),
              ),
            ],
          ),
          bottomNavigationBar: MediaQuery.viewInsetsOf(context).bottom > 0
              ? null
              : SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12, bottom: 4),
                    child: Align(
                      alignment: Alignment.centerRight,
                      heightFactor: 1,
                      child: Tooltip(
                        message: '在 GitHub 提交 Issue',
                        child: TextButton.icon(
                          onPressed: () => _openIssue(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Theme.of(
                              context,
                            ).colorScheme.onSurfaceVariant,
                            textStyle: const TextStyle(fontSize: 11),
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(0, 40),
                          ),
                          icon: const Icon(Icons.open_in_new, size: 12),
                          label: const Text('反馈问题'),
                        ),
                      ),
                    ),
                  ),
                ),
          body: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: controller.formKey,
                    autovalidateMode: AutovalidateMode.disabled,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Column(
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary.withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary.withOpacity(0.3),
                                        width: 1.5,
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.qr_code_scanner,
                                      size: 24,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Flexible(
                                    child: Text(
                                      '登录 TronClass Plus',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleLarge,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),
                              Text(
                                '使用教务系统账户登录 TronClass Plus，进行扫码签到',
                                style: Theme.of(context).textTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                        TextFormField(
                          controller: controller.usernameController,
                          autofocus: false,
                          decoration: const InputDecoration(
                            labelText: '统一认证码',
                            hintText: '统一认证码',
                            prefixIcon: Icon(Icons.person),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.all(
                                Radius.circular(16),
                              ),
                            ),
                          ),
                          validator: (v) {
                            return v!.trim().isNotEmpty ? null : '统一认证码不能为空';
                          },
                        ),
                        const SizedBox(height: 16),
                        Obx(
                          () => TextFormField(
                            controller: controller.passwordController,
                            obscureText: !controller.passwordVisible.value,
                            autofocus: false,
                            decoration: InputDecoration(
                              labelText: '智慧校园密码',
                              prefixIcon: const Icon(Icons.lock),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  controller.passwordVisible.value
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                ),
                                onPressed: controller.togglePasswordVisibility,
                              ),
                              border: const OutlineInputBorder(
                                borderRadius: BorderRadius.all(
                                  Radius.circular(16),
                                ),
                              ),
                            ),
                            validator: (v) {
                              return v!.trim().isNotEmpty ? null : '密码不能为空';
                            },
                          ),
                        ),
                        if (addingAccount) ...[
                          const SizedBox(height: 12),
                          Obx(() {
                            final note = controller.accountNote.value;
                            return ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: IconButton(
                                tooltip: note.isEmpty ? '添加备注' : '编辑备注',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: controller.isSubmitting.value
                                    ? null
                                    : () async {
                                        final value = await showDialog<String>(
                                          context: context,
                                          builder: (_) => AccountNoteDialog(
                                            initialNote: note,
                                          ),
                                        );
                                        if (value != null &&
                                            context.mounted &&
                                            !controller.isClosed) {
                                          controller.accountNote.value = value;
                                        }
                                      },
                              ),
                              title: Text(
                                note.isEmpty ? '备注（选填）' : note,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }),
                        ],
                        const SizedBox(height: 24),
                        Obx(
                          () => ElevatedButton(
                            onPressed: controller.isSubmitting.value
                                ? null
                                : controller.submit,
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size(double.infinity, 50),
                            ),
                            child: controller.isSubmitting.value
                                ? const Text('正在登录...')
                                : const Text('登录'),
                          ),
                        ),
                        TextButton(
                          onPressed: () async {
                            final result = await Get.toNamed(
                              AppRoute.accountManagerPage,
                            );
                            if (result == true &&
                                context.mounted &&
                                ModalRoute.of(context)?.isCurrent == true) {
                              Get.back(result: true);
                            }
                          },
                          child: const Text('管理已保存账号'),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
