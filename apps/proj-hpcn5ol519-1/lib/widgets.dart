import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'state.dart';
import 'theme.dart';

extension ConsentScopeUI on ConsentScope {
  String get label {
    switch (this) {
      case ConsentScope.screenView:
        return 'عرض الشاشة';
      case ConsentScope.inputControl:
        return 'التحكم باللمس';
      case ConsentScope.fileTransfer:
        return 'نقل الملفات';
    }
  }

  String get shortLabel {
    switch (this) {
      case ConsentScope.screenView:
        return 'عرض الشاشة';
      case ConsentScope.inputControl:
        return 'التحكم';
      case ConsentScope.fileTransfer:
        return 'نقل الملفات';
    }
  }

  String get description {
    switch (this) {
      case ConsentScope.screenView:
        return 'رؤية ما يظهر على شاشتك أثناء الجلسة فقط.';
      case ConsentScope.inputControl:
        return 'النقر والكتابة والتمرير على هذا الجهاز.';
      case ConsentScope.fileTransfer:
        return 'إرسال الملفات بين الجهازين ضمن الجلسة.';
    }
  }

  IconData get icon {
    switch (this) {
      case ConsentScope.screenView:
        return Icons.visibility_outlined;
      case ConsentScope.inputControl:
        return Icons.touch_app_outlined;
      case ConsentScope.fileTransfer:
        return Icons.swap_vert_rounded;
    }
  }
}

extension DevicePlatformUI on DevicePlatform {
  String get label {
    switch (this) {
      case DevicePlatform.phone:
        return 'هاتف';
      case DevicePlatform.tablet:
        return 'جهاز لوحي';
      case DevicePlatform.desktop:
        return 'حاسوب';
      case DevicePlatform.web:
        return 'متصفح';
    }
  }

  IconData get icon {
    switch (this) {
      case DevicePlatform.phone:
        return Icons.smartphone_rounded;
      case DevicePlatform.tablet:
        return Icons.tablet_mac_rounded;
      case DevicePlatform.desktop:
        return Icons.computer_rounded;
      case DevicePlatform.web:
        return Icons.language_rounded;
    }
  }
}

extension TransferStatusUI on TransferStatus {
  String get label {
    switch (this) {
      case TransferStatus.transferring:
        return 'جارٍ النقل';
      case TransferStatus.completed:
        return 'اكتمل';
      case TransferStatus.cancelled:
        return 'ملغى';
      case TransferStatus.failed:
        return 'تعذّر النقل';
    }
  }

  IconData get icon {
    switch (this) {
      case TransferStatus.transferring:
        return Icons.sync_rounded;
      case TransferStatus.completed:
        return Icons.check_circle_rounded;
      case TransferStatus.cancelled:
        return Icons.cancel_rounded;
      case TransferStatus.failed:
        return Icons.error_rounded;
    }
  }
}

extension ActivityKindUI on ActivityKind {
  String get filterLabel {
    switch (this) {
      case ActivityKind.consent:
        return 'الموافقات';
      case ActivityKind.file:
        return 'الملفات';
      case ActivityKind.security:
        return 'الأمان';
    }
  }

  IconData get icon {
    switch (this) {
      case ActivityKind.consent:
        return Icons.verified_user_rounded;
      case ActivityKind.file:
        return Icons.folder_copy_rounded;
      case ActivityKind.security:
        return Icons.shield_rounded;
    }
  }

  Color background(BuildContext context) {
    switch (this) {
      case ActivityKind.consent:
        return context.scheme.primaryContainer;
      case ActivityKind.file:
        return context.scheme.tertiaryContainer;
      case ActivityKind.security:
        return context.scheme.secondaryContainer;
    }
  }

  Color foreground(BuildContext context) {
    switch (this) {
      case ActivityKind.consent:
        return context.scheme.onPrimaryContainer;
      case ActivityKind.file:
        return context.scheme.onTertiaryContainer;
      case ActivityKind.security:
        return context.scheme.onSecondaryContainer;
    }
  }
}

extension ThemePreferenceUI on AppThemePreference {
  String get label {
    switch (this) {
      case AppThemePreference.system:
        return 'النظام';
      case AppThemePreference.light:
        return 'فاتح';
      case AppThemePreference.dark:
        return 'داكن';
    }
  }

  IconData get icon {
    switch (this) {
      case AppThemePreference.system:
        return Icons.brightness_auto_rounded;
      case AppThemePreference.light:
        return Icons.light_mode_rounded;
      case AppThemePreference.dark:
        return Icons.dark_mode_rounded;
    }
  }
}

class AppBrand extends StatelessWidget {
  const AppBrand({super.key, this.showTagline = true});

  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: scheme.onPrimary.withValues(alpha: 0.28),
                    width: 1.4,
                  ),
                ),
              ),
              Icon(Icons.sensors_rounded, color: scheme.onPrimary, size: 23),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'RTX',
              style: context.texts.titleLarge?.copyWith(
                fontWeight: FontWeight.w800,
                letterSpacing: 1.6,
              ),
            ),
            if (showTagline)
              Text(
                'مركز التحكم الآمن',
                style: context.texts.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class ScreenHeader extends StatelessWidget {
  const ScreenHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.trailing,
  });

  final String title;
  final String subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.texts.headlineMedium),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: context.texts.bodyMedium?.copyWith(
                    color: context.scheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: 12),
            trailing!,
          ],
        ],
      ),
    );
  }
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color,
    this.borderColor,
    this.radius = 24,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;
  final double radius;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(radius),
      side: BorderSide(color: borderColor ?? scheme.outlineVariant),
    );
    final content = Padding(padding: padding, child: child);

    return Material(
      color: color ?? scheme.surface,
      shape: shape,
      clipBehavior: Clip.antiAlias,
      child: onTap == null
          ? content
          : InkWell(onTap: onTap, child: content),
    );
  }
}

class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.foreground,
    this.background,
  });

  final String label;
  final IconData? icon;
  final Color? foreground;
  final Color? background;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final fg = foreground ?? scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: fg),
            const SizedBox(width: 5),
          ],
          Text(
            label,
            style: context.texts.labelSmall?.copyWith(
              color: fg,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class ConsentSeal extends StatelessWidget {
  const ConsentSeal({
    super.key,
    required this.approved,
    this.size = 92,
  });

  final bool approved;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final duration = context.motionMedium;
    final ringColor =
        approved ? scheme.primary : scheme.secondary;
    return Semantics(
      label: approved ? 'الموافقة سارية' : 'بانتظار الموافقة',
      child: SizedBox(
        width: size,
        height: size,
        child: Stack(
          alignment: Alignment.center,
          children: [
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutBack,
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ringColor.withValues(alpha: 0.08),
                border: Border.all(
                  color: ringColor.withValues(alpha: 0.28),
                  width: 1.2,
                ),
              ),
            ),
            AnimatedContainer(
              duration: duration,
              curve: Curves.easeOutBack,
              width: size * 0.76,
              height: size * 0.76,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: approved ? scheme.primary : scheme.secondaryContainer,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.12),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Center(
                child: AnimatedSwitcher(
                  duration: duration,
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    approved
                        ? Icons.verified_user_rounded
                        : Icons.shield_outlined,
                    key: ValueKey<bool>(approved),
                    color: approved ? scheme.onPrimary : scheme.secondary,
                    size: size * 0.36,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlatformBadge extends StatelessWidget {
  const PlatformBadge({
    super.key,
    required this.platform,
    this.size = 48,
    this.background,
    this.foreground,
  });

  final DevicePlatform platform;
  final double size;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background ?? scheme.surfaceContainerHigh,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        platform.icon,
        size: size * 0.48,
        color: foreground ?? scheme.onSurface,
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle({
    super.key,
    required this.title,
    this.trailing,
  });

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(title, style: context.texts.titleLarge),
        ),
        if (trailing != null) ...[
          const SizedBox(width: 8),
          trailing!,
        ],
      ],
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({
    super.key,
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 92,
            height: 92,
            decoration: BoxDecoration(
              color: scheme.primaryContainer,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Icon(icon, size: 40, color: scheme.onPrimaryContainer),
          ),
          const SizedBox(height: 20),
          Text(
            title,
            textAlign: TextAlign.center,
            style: context.texts.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: context.texts.bodyMedium?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
          if (action != null) ...[
            const SizedBox(height: 20),
            action!,
          ],
        ],
      ),
    );
  }
}

void showRtxSnack(
  BuildContext context,
  String message, {
  IconData? icon,
}) {
  final messenger = ScaffoldMessenger.maybeOf(context);
  if (messenger == null) return;
  final scheme = context.scheme;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 19, color: scheme.onInverseSurface),
            const SizedBox(width: 10),
          ],
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<bool> showRtxConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
  bool destructive = false,
  IconData icon = Icons.info_outline_rounded,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final scheme = dialogContext.scheme;
      return Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.symmetric(horizontal: 24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: scheme.surface,
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: scheme.outlineVariant),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.18),
                  blurRadius: 32,
                  offset: const Offset(0, 14),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 64,
                  height: 64,
                  decoration: BoxDecoration(
                    color: destructive
                        ? scheme.errorContainer
                        : scheme.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Icon(
                    icon,
                    size: 30,
                    color: destructive
                        ? scheme.onErrorContainer
                        : scheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.texts.titleLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: context.texts.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: destructive
                        ? FilledButton.styleFrom(
                            backgroundColor: scheme.error,
                            foregroundColor: scheme.onError,
                          )
                        : null,
                    onPressed: () {
                      HapticFeedback.mediumImpact();
                      Navigator.of(dialogContext).pop(true);
                    },
                    child: Text(confirmLabel),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(false),
                    child: const Text('إلغاء'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    },
  );
  return result ?? false;
}

IconData fileIconForName(String name) {
  final lower = name.toLowerCase();
  if (lower.endsWith('.pdf')) return Icons.picture_as_pdf_rounded;
  if (lower.endsWith('.zip') || lower.endsWith('.rar')) {
    return Icons.folder_zip_rounded;
  }
  if (lower.endsWith('.png') ||
      lower.endsWith('.jpg') ||
      lower.endsWith('.jpeg')) {
    return Icons.image_rounded;
  }
  if (lower.endsWith('.xlsx') || lower.endsWith('.csv')) {
    return Icons.table_chart_rounded;
  }
  if (lower.endsWith('.txt') || lower.endsWith('.md')) {
    return Icons.description_rounded;
  }
  return Icons.insert_drive_file_rounded;
}

class FileGlyph extends StatelessWidget {
  const FileGlyph({
    super.key,
    required this.fileName,
    this.size = 44,
  });

  final String fileName;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final lower = fileName.toLowerCase();
    Color background;
    Color foreground;
    if (lower.endsWith('.zip') || lower.endsWith('.rar')) {
      background = scheme.tertiaryContainer;
      foreground = scheme.onTertiaryContainer;
    } else if (lower.endsWith('.pdf') || lower.endsWith('.txt')) {
      background = scheme.secondaryContainer;
      foreground = scheme.onSecondaryContainer;
    } else if (lower.endsWith('.png') ||
        lower.endsWith('.jpg') ||
        lower.endsWith('.jpeg')) {
      background = scheme.primaryContainer;
      foreground = scheme.onPrimaryContainer;
    } else {
      background = context.status.successContainer;
      foreground = context.status.onSuccessContainer;
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(size * 0.32),
      ),
      child: Icon(
        fileIconForName(fileName),
        size: size * 0.5,
        color: foreground,
      ),
    );
  }
}

class TransferTile extends StatelessWidget {
  const TransferTile({
    super.key,
    required this.task,
    required this.deviceName,
    this.onCancel,
    this.onRetry,
  });

  final TransferTask task;
  final String deviceName;
  final VoidCallback? onCancel;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final transferring = task.status == TransferStatus.transferring;
    final retryable = task.status == TransferStatus.cancelled ||
        task.status == TransferStatus.failed;
    final directionLabel = task.direction == TransferDirection.send
        ? 'إلى $deviceName'
        : 'من $deviceName';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FileGlyph(fileName: task.fileName),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.fileName,
                      style: context.texts.titleSmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${formatBytes(task.sizeBytes)} · $directionLabel',
                      style: context.texts.bodySmall,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              if (transferring && onCancel != null)
                IconButton(
                  tooltip: 'إلغاء النقل',
                  onPressed: onCancel,
                  icon: const Icon(Icons.close_rounded),
                )
              else if (retryable && onRetry != null)
                TextButton(
                  onPressed: onRetry,
                  child: const Text('إعادة'),
                )
              else
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: _TransferStatusPill(status: task.status),
                ),
            ],
          ),
          if (transferring) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(end: task.progress),
                      duration: context.motionFast,
                      curve: Curves.easeOut,
                      builder: (context, value, _) {
                        return LinearProgressIndicator(
                          value: value,
                          minHeight: 8,
                          backgroundColor: scheme.surfaceContainerHighest,
                          color: scheme.primary,
                        );
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  '${(task.progress * 100).round()}%',
                  style: context.texts.labelSmall?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'جارٍ الإرسال. يمكنك إلغاء النقل في أي لحظة.',
              style: context.texts.bodySmall,
            ),
          ],
        ],
      ),
    );
  }
}

class _TransferStatusPill extends StatelessWidget {
  const _TransferStatusPill({required this.status});

  final TransferStatus status;

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final Color background;
    final Color foreground;
    switch (status) {
      case TransferStatus.completed:
        background = context.status.successContainer;
        foreground = context.status.onSuccessContainer;
        break;
      case TransferStatus.failed:
        background = scheme.errorContainer;
        foreground = scheme.onErrorContainer;
        break;
      case TransferStatus.cancelled:
        background = scheme.surfaceContainerHigh;
        foreground = scheme.onSurfaceVariant;
        break;
      case TransferStatus.transferring:
        background = scheme.primaryContainer;
        foreground = scheme.onPrimaryContainer;
        break;
    }
    return Pill(
      label: status.label,
      icon: status.icon,
      foreground: foreground,
      background: background,
    );
  }
}
