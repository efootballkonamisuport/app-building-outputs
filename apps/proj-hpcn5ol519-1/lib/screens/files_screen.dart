import 'package:flutter/material.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

class FilesScreen extends StatelessWidget {
  const FilesScreen({
    super.key,
    required this.state,
    required this.onOpenSession,
  });

  final AppState state;
  final VoidCallback onOpenSession;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final session = state.session;
    final device = state.sessionDevice;
    final hasSession = session != null && device != null;
    final hasFileScope =
        session?.scopes.contains(ConsentScope.fileTransfer) ?? false;
    final allowed = state.allowFileTransfers;
    final canSend = state.canTransferFiles;
    final tasks = state.transfers;
    final running = tasks
        .where((task) => task.status == TransferStatus.transferring)
        .toList();
    final history = tasks
        .where((task) => task.status != TransferStatus.transferring)
        .toList();

    final subtitle = hasSession
        ? 'جلسة نشطة مع ${device.name}.'
        : 'سجلّ النقل والملفات المرسلة على هذا الجهاز.';

    return ListView(
      padding: const EdgeInsets.only(bottom: 28),
      children: [
        ScreenHeader(title: 'نقل الملفات', subtitle: subtitle),
        if (!hasSession)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SessionCallout(
              icon: Icons.link_off_rounded,
              title: 'لا توجد جلسة نشطة',
              message:
                  'ابدأ جلسة تحكم بموافقتك لتتمكن من إرسال الملفات. سجلّك السابق محفوظ هنا.',
            ),
          )
        else if (!hasFileScope)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _SessionCallout(
              icon: Icons.swap_vert_rounded,
              title: 'نقل الملفات غير مشمول',
              message:
                  'جلسة ${device.name} لا تتضمن صلاحية نقل الملفات. راجع الجلسة أو أنهِها وابدأ جلسة جديدة مع الموافقة على النقل.',
              action: TextButton.icon(
                onPressed: onOpenSession,
                icon: const Icon(Icons.tune_rounded, size: 18),
                label: const Text('مراجعة الجلسة'),
              ),
            ),
          )
        else if (!allowed)
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: _SessionCallout(
              icon: Icons.lock_outline_rounded,
              title: 'نقل الملفات متوقف مؤقتًا',
              message:
                  'أوقفتَ السماح بنقل الملفات من إعدادات الخصوصية. فعّل الخيار هناك لعودة الإرسال.',
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _ActiveSessionStrip(deviceName: device.name),
          ),
        if (running.isNotEmpty) ...[
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SectionTitle(
              title: 'قيد النقل',
              trailing: Pill(
                label: running.length == 1 ? 'ملف واحد' : '${running.length} ملفات',
                foreground: scheme.onPrimaryContainer,
                background: scheme.primaryContainer,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _TransferPanel(
              state: state,
              tasks: running,
              onCancel: (task) {
                state.cancelTransfer(task.id);
                showRtxSnack(
                  context,
                  'تم إلغاء نقل ${task.fileName}.',
                  icon: Icons.cancel_outlined,
                );
              },
            ),
          ),
        ],
        if (history.isNotEmpty) ...[
          const SizedBox(height: 24),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: SectionTitle(title: 'آخر العمليات'),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _TransferPanel(
              state: state,
              tasks: history,
              onRetry: canSend
                  ? (task) {
                      final ok = state.retryTransfer(task.id);
                      if (ok) {
                        showRtxSnack(
                          context,
                          'استؤنف نقل ${task.fileName}.',
                          icon: Icons.sync_rounded,
                        );
                      }
                    }
                  : null,
            ),
          ),
        ],
        if (hasSession && canSend && tasks.isEmpty) ...[
          const SizedBox(height: 28),
          const EmptyState(
            icon: Icons.upload_file_rounded,
            title: 'ابدأ بنقل ملف',
            message:
                'اختر ملفًا تجريبيًا من الزر بالأسفل، وسيظهر تقدم الإرسال هنا حتى يكتمل.',
          ),
        ],
        const SizedBox(height: 20),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.info_outline_rounded,
                size: 16,
                color: scheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'نقل الملفات محاكاة محلية لأغراض العرض. لا يُرسل أي محتوى عبر الشبكة.',
                  style: context.texts.bodySmall,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ActiveSessionStrip extends StatelessWidget {
  const _ActiveSessionStrip({required this.deviceName});

  final String deviceName;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.sensors_rounded,
            size: 20,
            color: scheme.onPrimaryContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'جلسة نشطة مع $deviceName. يمكنك إرسال الملفات الآن ضمن موافقتك.',
              style: context.texts.bodyMedium?.copyWith(
                color: scheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionCallout extends StatelessWidget {
  const _SessionCallout({
    required this.icon,
    required this.title,
    required this.message,
    this.action,
  });

  final IconData icon;
  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: scheme.surfaceContainerHigh,
              borderRadius: BorderRadius.circular(15),
            ),
            child: Icon(icon, size: 23, color: scheme.onSurfaceVariant),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.titleMedium),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: context.texts.bodySmall?.copyWith(height: 1.5),
                ),
                if (action != null) ...[
                  const SizedBox(height: 6),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TransferPanel extends StatelessWidget {
  const _TransferPanel({
    required this.state,
    required this.tasks,
    this.onCancel,
    this.onRetry,
  });

  final AppState state;
  final List<TransferTask> tasks;
  final ValueChanged<TransferTask>? onCancel;
  final ValueChanged<TransferTask>? onRetry;

  @override
  Widget build(BuildContext context) {
    return Panel(
      padding: EdgeInsets.zero,
      radius: 22,
      child: Column(
        children: [
          for (var i = 0; i < tasks.length; i++) ...[
            TransferTile(
              task: tasks[i],
              deviceName: state.deviceById(tasks[i].deviceId)?.name ?? 'جهاز موثوق',
              onCancel: tasks[i].status == TransferStatus.transferring &&
                      onCancel != null
                  ? () => onCancel!(tasks[i])
                  : null,
              onRetry: (tasks[i].status == TransferStatus.cancelled ||
                          tasks[i].status == TransferStatus.failed) &&
                      onRetry != null
                  ? () => onRetry!(tasks[i])
                  : null,
            ),
            if (i != tasks.length - 1)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 14),
                child: Divider(height: 1),
              ),
          ],
        ],
      ),
    );
  }
}
