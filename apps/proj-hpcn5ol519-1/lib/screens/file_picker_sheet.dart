import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../state.dart';
import '../theme.dart';
import '../widgets.dart';

const demoFiles = <DemoFile>[
  DemoFile('عرض المشروع.pdf', 2516582),
  DemoFile('صور الرحلة.zip', 19503513),
  DemoFile('ملاحظات الاجتماع.txt', 43008),
  DemoFile('تصميم الواجهة.png', 5347738),
  DemoFile('ميزانية الربع.xlsx', 884736),
];

Future<DemoFile?> showDemoFilePicker(BuildContext context) {
  return showModalBottomSheet<DemoFile>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => const FilePickerSheet(),
  );
}

class FilePickerSheet extends StatelessWidget {
  const FilePickerSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = context.scheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.88;

    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'اختر ملفًا لإرساله',
                          style: context.texts.headlineSmall,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'ملفات تجريبية جاهزة لإرسالها إلى الجهاز الموثوق.',
                          style: context.texts.bodyMedium?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'إغلاق',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Panel(
                padding: EdgeInsets.zero,
                radius: 22,
                child: Column(
                  children: [
                    for (var i = 0; i < demoFiles.length; i++) ...[
                      InkWell(
                        onTap: () {
                          HapticFeedback.selectionClick();
                          Navigator.of(context).pop(demoFiles[i]);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          child: Row(
                            children: [
                              FileGlyph(fileName: demoFiles[i].name),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      demoFiles[i].name,
                                      style: context.texts.titleSmall,
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      formatBytes(demoFiles[i].sizeBytes),
                                      style: context.texts.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Icon(
                                Icons.arrow_forward_rounded,
                                size: 20,
                                color: scheme.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (i != demoFiles.length - 1)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 14),
                          child: Divider(height: 1),
                        ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'لا يُرسل محتوى فعلي. التقدم المعروض محاكاة محلية ضمن الجلسة.',
                      style: context.texts.bodySmall,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
