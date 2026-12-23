import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';
import 'file_picker_sheet.dart';

class SessionScreen extends StatelessWidget {
  const SessionScreen({
    super.key,
    required this.state,
    required this.onOpenFiles,
  });

  final AppState state;
  final VoidCallback onOpenFiles;

  Future<void> _sendFile(BuildContext context) async {
    final file = await showDemoFilePicker(context);
    if (file == null || !context.mounted) return;
    final started = state.sendFile(file);
    if (!started) {
      showRtxSnack(
        context,
        'نقل الملفات غير متاح في هذه الجلسة.',
        icon: Icons.info_outline_rounded,
      );
      return;
    }
    HapticFeedback.lightImpact();
    showRtxSnack(
      context,
      'بدأ إرسال ${file.name}',
      icon: Icons.upload_file_rounded,
    );
  }

  Future<void> _endSession(BuildContext context, RemoteDevice device) async {
    final confirmed = await showRtxConfirmDialog(
      context,
      title: 'إنهاء الجلسة؟',
      message:
          'سيتوقف تحكم ${device.name} في هذا الجهاز فورًا، وتُلغى أي عمليات نقل جارية.',
      confirmLabel: 'إنهاء الجلسة',
      destructive: true,
      icon: Icons.stop_circle_outlined,
    );
    if (!confirmed || !context.mounted) return;
    HapticFeedback.mediumImpact();
    state.endSession();
    if (context.mounted) Navigator.of(context).pop();
  }

  void _revokeScope(BuildContext context, ConsentScope scope) {
    HapticFeedback.selectionClick();
    final stillActive = state.revokeScope(scope);
    if (!stillActive) {
      showRtxSnack(
        context,
        'تم سحب آخر صلاحية، فانتهت الجلسة.',
        icon: Icons.shield_outlined,
      );
      Navigator.of(context).pop();
      return;
    }
    showRtxSnack(
      context,
      'تم سحب صلاحية ${scope.label}.',
      icon: Icons.check_circle_outline_rounded,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final session = state.session;
        final device = state.sessionDevice;
        if (session == null || device == null) {
          return _EndedSessionView(onBack: () => Navigator.of(context).pop());
        }

        final grantedScopes = session.scopes.toList()
          ..sort((a, b) => a.index.compareTo(b.index));

        return Scaffold(
          appBar: AppBar(
            leading: const BackButton(),
            title: const Text('جلسة تحكم'),
            actions: [
              Center(
                child: Padding(
                  padding: const EdgeInsetsDirectional.only(end: 16),
                  child: Pill(
                    label: 'نشطة',
                    icon: Icons.sensors_rounded,
                    foreground: context.scheme.onPrimaryContainer,
                    background: context.scheme.primaryContainer,
                  ),
                ),
              ),
            ],
          ),
          body: SafeArea(
            top: false,
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 980),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  children: [
                    _SessionHero(device: device, session: session),
                    const SizedBox(height: 24),
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final permissions = _PermissionsSection(
                          scopes: grantedScopes,
                          onRevoke: (scope) => _revokeScope(context, scope),
                        );
                        final transfers = _SessionTransferPanel(
                          state: state,
                          device: device,
                          session: session,
                          onOpenFiles: () {
                            Navigator.of(context).pop();
                            onOpenFiles();
                          },
                          onCancel: (task) {
                            state.cancelTransfer(task.id);
                            showRtxSnack(
                              context,
                              'تم إلغاء نقل ${task.fileName}.',
                              icon: Icons.cancel_outlined,
                            );
                          },
                          onRetry: (task) {
                            final ok = state.retryTransfer(task.id);
                            if (ok) {
                              showRtxSnack(
                                context,
                                'استؤنف نقل ${task.fileName}.',
                                icon: Icons.sync_rounded,
                              );
                            }
                          },
                        );
                        if (constraints.maxWidth >= 740) {
                          return Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: permissions),
                              const SizedBox(width: 20),
                              Expanded(child: transfers),
                            ],
                          );
                        }
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            permissions,
                            const SizedBox(height: 24),
                            transfers,
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: _SessionActionBar(
            state: state,
            session: session,
            onSend: () => _sendFile(context),
            onEnd: () => _endSession(context, device),
          ),
        );
      },
    );
  }
}

class _EndedSessionView extends StatelessWidget {
  const _EndedSessionView({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const BackButton(),
        title: const Text('جلسة تحكم'),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: EmptyState(
            icon: Icons.shield_outlined,
            title: 'لا توجد جلسة نشطة',
            message:
                'انتهت الجلسة. يمكنك العودة إلى الأجهزة لبدء جلسة جديدة بموافقتك.',
            action: FilledButton(
              onPressed: onBack,
              child: const Text('العودة إلى الأجهزة'),
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionHero extends StatelessWidget {
  const _SessionHero({required this.device, required this.session});

  final RemoteDevice device;
  final ActiveSession session;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.primary,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: scheme.primary.withValues(alpha: 0.22),
            blurRadius: 26,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: _SessionRingsPainter(
                  color: scheme.onPrimary.withValues(alpha: 0.11),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              size: 16,
                              color: scheme.onPrimary.withValues(alpha: 0.86),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                'جلسة مبنية على موافقتك',
                                style: context.texts.labelMedium?.copyWith(
                                  color: scheme.onPrimary.withValues(alpha: 0.86),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          device.name,
                          style: context.texts.headlineMedium?.copyWith(
                            color: scheme.onPrimary,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${device.platformDetail} · يمكنك سحب أي صلاحية فورًا.',
                          style: context.texts.bodyMedium?.copyWith(
                            color: scheme.onPrimary.withValues(alpha: 0.88),
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            Pill(
                              label: 'موافقتك سارية',
                              icon: Icons.verified_rounded,
                              foreground: scheme.onPrimary,
                              background:
                                  scheme.onPrimary.withValues(alpha: 0.15),
                            ),
                            Pill(
                              label: scopeCountLabel(session.scopes.length),
                              icon: Icons.tune_rounded,
                              foreground: scheme.onPrimary,
                              background:
                                  scheme.onPrimary.withValues(alpha: 0.15),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  _SessionMark(size: 66),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionMark extends StatelessWidget {
  const _SessionMark({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.onPrimary.withValues(alpha: 0.09),
              border: Border.all(
                color: scheme.onPrimary.withValues(alpha: 0.22),
              ),
            ),
          ),
          Container(
            width: size * 0.64,
            height: size * 0.64,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: scheme.onPrimary,
            ),
            child: Icon(
              Icons.verified_user_rounded,
              color: scheme.primary,
              size: size * 0.32,
            ),
          ),
        ],
      ),
    );
  }
}

class _SessionRingsPainter extends CustomPainter {
  const _SessionRingsPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final center = Offset(size.width * 0.88, size.height * 0.08);
    for (final radius in <double>[80, 135, 195, 260]) {
      canvas.drawCircle(center, radius, paint);
    }
    final dotPaint = Paint()..color = color;
    canvas.drawCircle(
      Offset(size.width * 0.16, size.height * 0.72),
      3.2,
      dotPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _SessionRingsPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}

class _PermissionsSection extends StatelessWidget {
  const _PermissionsSection({
    required this.scopes,
    required this.onRevoke,
  });

  final List<ConsentScope> scopes;
  final ValueChanged<ConsentScope> onRevoke;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'الصلاحيات الممنوحة'),
        const SizedBox(height: 6),
        Text(
          'أوقف أي صلاحية فورًا. سحب آخر صلاحية ينهي الجلسة، وسحب نقل الملفات يلغي النقل الجاري.',
          style: context.texts.bodySmall?.copyWith(height: 1.5),
        ),
        const SizedBox(height: 12),
        Panel(
          padding: EdgeInsets.zero,
          radius: 22,
          child: Column(
            children: [
              for (var i = 0; i < scopes.length; i++) ...[
                _GrantedScopeRow(
                  scope: scopes[i],
                  onRevoke: () => onRevoke(scopes[i]),
                ),
                if (i != scopes.length - 1)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: Divider(height: 1, color: scheme.outlineVariant),
                  ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _GrantedScopeRow extends StatelessWidget {
  const _GrantedScopeRow({required this.scope, required this.onRevoke});

  final ConsentScope scope;
  final VoidCallback onRevoke;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Semantics(
      container: true,
      label: 'صلاحية ${scope.label}',
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 10, 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                scope.icon,
                size: 22,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(scope.label, style: context.texts.titleSmall),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    scope.description,
                    style: context.texts.bodySmall?.copyWith(height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 4),
            Switch(
              value: true,
              onChanged: (_) => onRevoke(),
            ),
          ],
        ),
      ),
    );
  }
}

class _SessionTransferPanel extends StatelessWidget {
  const _SessionTransferPanel({
    required this.state,
    required this.device,
    required this.session,
    required this.onOpenFiles,
    required this.onCancel,
    required this.onRetry,
  });

  final AppState state;
  final RemoteDevice device;
  final ActiveSession session;
  final VoidCallback onOpenFiles;
  final ValueChanged<TransferTask> onCancel;
  final ValueChanged<TransferTask> onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final hasFileScope = session.scopes.contains(ConsentScope.fileTransfer);
    final allowed = state.allowFileTransfers;

    if (!hasFileScope) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'نقل الملفات'),
          const SizedBox(height: 6),
          Text(
            'نقل الملفات غير مشمول في هذه الجلسة.',
            style: context.texts.bodySmall,
          ),
          const SizedBox(height: 12),
          Panel(
            padding: const EdgeInsets.all(16),
            radius: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DisabledGlyph(icon: Icons.swap_vert_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'لا يمكن إرسال ملفات الآن',
                        style: context.texts.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'أنهِ الجلسة وابدأ جلسة جديدة مع تفعيل صلاحية نقل الملفات.',
                        style: context.texts.bodySmall?.copyWith(height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    if (!allowed) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SectionTitle(title: 'نقل الملفات'),
          const SizedBox(height: 6),
          Text(
            'نقل الملفات معطّل من إعدادات الخصوصية.',
            style: context.texts.bodySmall,
          ),
          const SizedBox(height: 12),
          Panel(
            padding: const EdgeInsets.all(16),
            radius: 22,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _DisabledGlyph(icon: Icons.lock_outline_rounded),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'النقل متوقف مؤقتًا',
                        style: context.texts.titleSmall,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'فعّل خيار السماح بنقل الملفات من تبويب الخصوصية لعودة زر الإرسال.',
                        style: context.texts.bodySmall?.copyWith(height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    }

    final tasks = state.transfers
        .where((task) => task.deviceId == session.deviceId)
        .take(3)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(title: 'نقل الملفات'),
        const SizedBox(height: 6),
        Text(
          'أرسل الملفات إلى ${device.name} ضمن هذه الجلسة.',
          style: context.texts.bodySmall,
        ),
        const SizedBox(height: 12),
        Panel(
          padding: EdgeInsets.zero,
          radius: 22,
          child: tasks.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: scheme.tertiaryContainer,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          Icons.upload_file_rounded,
                          size: 22,
                          color: scheme.onTertiaryContainer,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'لا ملفات في هذه الجلسة بعد',
                              style: context.texts.titleSmall,
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'اضغط إرسال ملف لبدء أول عملية نقل.',
                              style: context.texts.bodySmall?.copyWith(
                                height: 1.45,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    for (var i = 0; i < tasks.length; i++) ...[
                      TransferTile(
                        task: tasks[i],
                        deviceName: device.name,
                        onCancel: tasks[i].status == TransferStatus.transferring
                            ? () => onCancel(tasks[i])
                            : null,
                        onRetry:
                            (tasks[i].status == TransferStatus.cancelled ||
                                    tasks[i].status == TransferStatus.failed) &&
                                state.canTransferFiles
                            ? () => onRetry(tasks[i])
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
        ),
        const SizedBox(height: 8),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: onOpenFiles,
            icon: const Icon(Icons.folder_open_rounded, size: 19),
            label: const Text('فتح مركز الملفات'),
          ),
        ),
      ],
    );
  }
}

class _DisabledGlyph extends StatelessWidget {
  const _DisabledGlyph({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(icon, size: 22, color: scheme.onSurfaceVariant),
    );
  }
}

class _SessionActionBar extends StatelessWidget {
  const _SessionActionBar({
    required this.state,
    required this.session,
    required this.onSend,
    required this.onEnd,
  });

  final AppState state;
  final ActiveSession session;
  final VoidCallback onSend;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final hasFileScope = session.scopes.contains(ConsentScope.fileTransfer);
    final canSend = state.canTransferFiles;
    String? helper;
    if (!hasFileScope) {
      helper = 'نقل الملفات غير مشمول في هذه الجلسة.';
    } else if (!state.allowFileTransfers) {
      helper = 'نقل الملفات معطّل من إعدادات الخصوصية.';
    }

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: scheme.surface,
          border: Border(top: BorderSide(color: scheme.outlineVariant)),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (helper != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      helper,
                      textAlign: TextAlign.center,
                      style: context.texts.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: canSend ? onSend : null,
                    icon: const Icon(Icons.upload_file_rounded, size: 19),
                    label: const Text('إرسال ملف'),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: onEnd,
                    icon: const Icon(Icons.stop_circle_outlined, size: 19),
                    label: const Text('إنهاء الجلسة'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
