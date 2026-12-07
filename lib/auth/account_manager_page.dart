import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:tronclass/auth/account_manager_controller.dart';
import 'package:tronclass/auth/account_note_dialog.dart';
import 'package:tronclass/auth/saved_account_storage.dart';
import 'package:tronclass/routes.dart';

enum _AccountAction { note, delete }

class AccountManagerPage extends StatelessWidget {
  const AccountManagerPage({super.key});

  @override
  Widget build(BuildContext context) {
    return GetBuilder<AccountManagerController>(
      init: AccountManagerController(),
      builder: (controller) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('管理账号'),
            actions: [
              IconButton(
                onPressed: controller.loadAccounts,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          body: Obx(() {
            final accounts = controller.accounts;
            final isProcessing = controller.isProcessing.value;
            final currentUser = controller.currentUsername.value;
            if (accounts.isEmpty) {
              return const Center(child: Text('暂无保存的账号，登录后可自动保存'));
            }
            return ListView.separated(
              padding: const EdgeInsets.all(16),
              itemBuilder: (context, index) {
                final account = accounts[index];
                final isCurrent = account.username == currentUser;
                final hasNote = account.note.isNotEmpty;
                return Card(
                  child: ListTile(
                    onTap: isProcessing
                        ? null
                        : () => controller.loginWithAccount(account),
                    leading: const Icon(Icons.person),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            hasNote ? account.note : account.username,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: hasNote
                                ? const TextStyle(fontWeight: FontWeight.w600)
                                : null,
                          ),
                        ),
                        if (isCurrent)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Theme.of(
                                context,
                              ).colorScheme.primary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '当前',
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontSize: 12,
                              ),
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (hasNote)
                          Text(
                            account.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        Text(
                          '最近更新：${account.updatedAt.toLocal().toString().split('.').first}',
                        ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          tooltip: '使用此账号登录',
                          icon: const Icon(Icons.arrow_forward),
                          onPressed: isProcessing
                              ? null
                              : () => controller.loginWithAccount(account),
                        ),
                        PopupMenuButton<_AccountAction>(
                          tooltip: '账号操作',
                          enabled: !isProcessing,
                          onSelected: (action) => _handleAccountAction(
                            context,
                            controller,
                            account,
                            action,
                          ),
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              value: _AccountAction.note,
                              child: Text(hasNote ? '编辑备注' : '添加备注'),
                            ),
                            const PopupMenuItem(
                              value: _AccountAction.delete,
                              child: Text('删除账号'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemCount: accounts.length,
            );
          }),
          bottomNavigationBar: Obx(
            () => controller.isProcessing.value
                ? const LinearProgressIndicator()
                : const SizedBox.shrink(),
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final result = await Get.toNamed(
                AppRoute.loginPage,
                arguments: const {'addingAccount': true},
              );
              if (result == true && context.mounted && !controller.isClosed) {
                controller.loadAccounts();
                Get.back(result: true);
              }
            },
            icon: const Icon(Icons.add),
            label: const Text('添加账号'),
          ),
        );
      },
    );
  }

  Future<void> _handleAccountAction(
    BuildContext context,
    AccountManagerController controller,
    SavedAccount account,
    _AccountAction action,
  ) async {
    if (action == _AccountAction.delete) {
      final confirmed = await _confirmDeletion(context, account.username);
      if (confirmed == true && context.mounted) {
        await controller.deleteAccount(account.username);
      }
      return;
    }
    final note = await showDialog<String>(
      context: context,
      builder: (_) => AccountNoteDialog(initialNote: account.note),
    );
    if (note == null || !context.mounted) return;
    try {
      await controller.updateNote(account.username, note);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('备注保存失败，请重试')));
    }
  }

  Future<bool?> _confirmDeletion(BuildContext context, String username) {
    return showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('删除账号'),
          content: Text('确定要删除账号 $username 吗？此操作不可撤销。'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('取消'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('删除'),
            ),
          ],
        );
      },
    );
  }
}
