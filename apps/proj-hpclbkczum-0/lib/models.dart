import 'package:flutter/material.dart';

enum Mood {
  calm(
    'مطمئن',
    Icons.spa_rounded,
    'الطمأنينة نعمة؛ حافظ عليها بلطف ولا تُثقلها بالانتظار.',
  ),
  hopeful(
    'متفائل',
    Icons.wb_sunny_rounded,
    'الأمل ليس إنكاراً للوجع، بل اختيار أن تكمل بهدوء.',
  ),
  sad(
    'حزين',
    Icons.water_drop_rounded,
    'الحزن لا يحتاج أن تشرحه لتشعر أنه حقيقي. خذ وقتك.',
  ),
  broken(
    'منكسر',
    Icons.heart_broken_rounded,
    'خذلانهم لا يقلل من قيمتك. أنت تستحق من يثبت معك.',
  ),
  angry(
    'غاضب',
    Icons.local_fire_department_rounded,
    'الغضب يحمي شيئاً عزيزاً لديك. اسمعه قبل أن تتصرف.',
  ),
  tired(
    'متعب',
    Icons.bedtime_rounded,
    'التعب ليس ضعفاً. خطوة صغيرة اليوم تكفي.',
  );

  const Mood(this.label, this.icon, this.supportLine);

  final String label;
  final IconData icon;
  final String supportLine;
}

class JournalEntry {
  const JournalEntry({
    required this.id,
    required this.text,
    required this.mood,
    required this.createdAt,
    this.source,
  });

  final String id;
  final String text;
  final Mood mood;
  final DateTime createdAt;
  final String? source;
}

class EntryDraft {
  const EntryDraft({required this.text, required this.mood});

  final String text;
  final Mood mood;
}

enum GuidanceTone { growth, patience, comfort, firm, space, safety, clarity }

class GuidanceCase {
  const GuidanceCase({
    required this.id,
    required this.choiceLabel,
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.reframe,
    required this.steps,
    required this.keep,
    required this.release,
    required this.mood,
  });

  final String id;
  final String choiceLabel;
  final IconData icon;
  final GuidanceTone tone;
  final String title;
  final String subtitle;
  final String reframe;
  final List<String> steps;
  final String keep;
  final String release;
  final Mood mood;
}

const List<String> dailyPrompts = [
  'ما الذي أثقل صدرك اليوم؟ وما الذي تستطيع تركه هنا؟',
  'لو تكلّم قلبك بهدوء، ماذا سيقول الآن؟',
  'ما الدرس اللطيف الذي تعلّمته من موقف صعب مرّ بك؟',
  'اكتب عن شخص أحسن إليك، وعن شعورك حينها.',
  'ما الحدود التي تحتاج أن تحميها بلطف هذا الأسبوع؟',
  'ما الشيء الصغير الذي تستطيع فعله اليوم ليهدأ قلبك؟',
  'تذكّر لحظة شعرت فيها باليسر بعد عسر، واكتب ما ساعدك.',
  'ما الذي تحتاج أن تسامح نفسك عليه اليوم؟',
  'ما الكلمات التي كنت تحتاج أن تسمعها اليوم؟ اكتبها لنفسك.',
  'صف يومك بكلمات قليلة، ثم اختر كلمة واحدة تشكرها.',
];

const List<GuidanceCase> guidanceCases = [
  GuidanceCase(
    id: 'let_down',
    choiceLabel: 'خذلوك',
    icon: Icons.heart_broken_rounded,
    tone: GuidanceTone.comfort,
    title: 'خذلوك',
    subtitle: 'الخذلان موجع، لكنه لا يُعرّف قيمتك.',
    reframe: 'خذلانهم خبر عن حدودهم في تلك اللحظة، وليس حكماً على قيمتك ولا على كل الناس.',
    steps: [
      'سمِّ الألم بصدق: «كنت أتوقع منهم الوقوف معي، وقد آلمني غيابهم».',
      'لا تطالبهم باعتذار يبرئ قلبك؛ بعض الاعتذار لا يأتي، والشفاء لا ينتظره.',
      'أعد ترتيب الثقة تدريجياً: قرّب من يثبت حضوره، ووسّع المسافة عمّن غاب.',
      'اختر شخصاً آمناً تحكي له، ولا تحمل الخذلان وحدك.',
    ],
    keep: 'ذاكرتك بما تستحق، وقلبك القادر على الثقة من جديد.',
    release: 'تعميم الخذلان على الجميع، أو لوم نفسك على ثقتك السابقة.',
    mood: Mood.broken,
  ),
  GuidanceCase(
    id: 'kind',
    choiceLabel: 'أحسنوا إليك',
    icon: Icons.volunteer_activism_rounded,
    tone: GuidanceTone.growth,
    title: 'أحسنوا إليك',
    subtitle: 'الإحسان يستحق أن يُرى ويُشكر.',
    reframe:
        'قابل اللطف بمثله، واذكر الجميل، ولا تجعل عطاءك ديناً تنتظر سداده.',
    steps: [
      'اشكرهم بكلمة صريحة تخبرهم بأثر فعلهم، لا بمجاملة عامة.',
      'ردّ الإحسان بما تستطيع بلا إنفاق يُرهقك أو يُشعرك بالدين.',
      'حافظ على الحدود نفسها التي تضعها مع الآخرين، فالكرم لا يعني الموافقة على كل شيء.',
    ],
    keep: 'أشخاصاً يزيدونك أماناً، ويقفون معك دون مقابل.',
    release: 'مقارنة عطائهم بعطاء غيرهم، أو اختبار نواياهم.',
    mood: Mood.hopeful,
  ),
  GuidanceCase(
    id: 'fell_short',
    choiceLabel: 'قصّروا معك',
    icon: Icons.hourglass_bottom_rounded,
    tone: GuidanceTone.patience,
    title: 'قصّروا معك',
    subtitle: 'ليس كل تقصير إساءة، ولا كل وعد يُنجز.',
    reframe:
        'خفّف التوقع، وأوضح الحاجة مرة واحدة، ثم انظر إلى الفعل لا إلى الوعود.',
    steps: [
      'اطلب ما تريد بوضوح وبجملة واحدة، من دون تلميح أو لوم.',
      'إن تكرر التقصير، فعدّل توقعاتك بما يناسب واقعهم لا بما تتمناه.',
      'قدّم ما تستطيع من عون، ثم اترك لهم مسؤولية اختيارهم.',
    ],
    keep: 'علاقة تسمح بالصدق الهادئ، لا محاسبة دائمة.',
    release: 'جمع الغلّ في صدرك ثم الانفجار دفعة واحدة.',
    mood: Mood.tired,
  ),
  GuidanceCase(
    id: 'boundary',
    choiceLabel: 'تجاوزوا حدودك',
    icon: Icons.fence_rounded,
    tone: GuidanceTone.firm,
    title: 'تجاوزوا حدودك',
    subtitle: 'الحدّ ليس عقاباً، بل توضيح لطريقة العيش معك.',
    reframe: 'قل الحدّ مرة بهدوء، ووضّح النتيجة، ثم نفّذها دون خطاب طويل.',
    steps: [
      'سمِّ السلوك لا الشخص: «رفع الصوت أمامي لا يناسبني» بدل «أنت وقح».',
      'اذكر النتيجة العملية: «إن تكرر ذلك، سأنهي الحديث الآن».',
      'نفّذ ما قلت بهدوء، فالتكرار بلا نتيجة يجعل الحدّ مجرد تهديد.',
    ],
    keep: 'أشخاصاً يحترمون «لا» عندما تكون واضحة.',
    release: 'الجدال لإقناعهم بأنك محق، أو تبرير حدّك عشر مرات.',
    mood: Mood.angry,
  ),
  GuidanceCase(
    id: 'distance',
    choiceLabel: 'أعرضوا عنك',
    icon: Icons.directions_walk_rounded,
    tone: GuidanceTone.space,
    title: 'أعرضوا عنك أو ابتعدوا',
    subtitle: 'المسافة رسالة، حتى لو لم تُكتب.',
    reframe: 'لا تطارد من اختار الغياب. احترم اختياره، واحفظ كرامتك، واترك الباب لمن يطرقه.',
    steps: [
      'لا تفسّر الصمت بأكثر مما يحتمل: قد يكون انشغالاً، وقد يكون انسحاباً.',
      'اسأل مرة واحدة بلطف، وإن جاء الجواب بارداً فلا تكرر السؤال.',
      'أعطِ المسافة نفسها، واملأ وقتك بما يشبهك لا بما يذكّرك بهم.',
    ],
    keep: 'علاقات تسير في الاتجاهين، لا علاقات تتطلب مطاردة.',
    release: 'مراقبة التفاصيل وانتظار إشارة لا تأتي.',
    mood: Mood.sad,
  ),
  GuidanceCase(
    id: 'hurt',
    choiceLabel: 'أساءوا إليك',
    icon: Icons.shield_outlined,
    tone: GuidanceTone.safety,
    title: 'أساءوا إليك',
    subtitle: 'حمايتك أولى من كسب معركة.',
    reframe: 'الإساءة لا تُقابل بإساءة، ولا تُترك بلا حدود. أوقف الضرر أولاً، ثم قرّر كيف تكمل.',
    steps: [
      'أوقف الحوار المؤذي أو غادر المكان، فهدوءك ليس انسحاباً بل حماية.',
      'اطلب مساندة شخص تثق به إن شعرت أن الموقف أكبر من طاقتك.',
      'لا تردّ الإساءة بمثلها، ولا تشرح للشخص الذي جاء ليجرح فقط.',
      'بعد أن تهدأ، اسأل: هل أبقي العلاقة بحدود جديدة، أم أوسّع المسافة أكثر؟',
    ],
    keep: 'حقك في أن تُعامل باحترام، وحقك في طلب المساعدة.',
    release: 'معاقبة نفسك على ثقتك أو لطفك السابق.',
    mood: Mood.angry,
  ),
  GuidanceCase(
    id: 'misunderstood',
    choiceLabel: 'لم يفهموك',
    icon: Icons.forum_outlined,
    tone: GuidanceTone.clarity,
    title: 'لم يفهموك',
    subtitle: 'ليس كل اختلاف سوء نية.',
    reframe: 'وضّح نيتك مرة بهدوء، ثم اترك لمن يريد أن يفهم مساحة، ولا تجعل راحتك رهينة تصديق الجميع.',
    steps: [
      'أعد صياغة موقفك بجملة واحدة قصيرة، من دون تبرير طويل.',
      'اسأل عمّا سمعوه فعلاً، فكثير من الخلاف يبدأ من فهم ناقص.',
      'إن استمر سوء الفهم مع تكرار الشرح، فتوقف. أفعالك أوضح من جدال لا ينتهي.',
    ],
    keep: 'من يسأل ليفهم، لا من يجمع الأدلة ليحكم.',
    release: 'إعادة شرح نفسك بطرق مختلفة طلباً للتصديق.',
    mood: Mood.sad,
  ),
];

const List<String> _arabicMonths = [
  'يناير',
  'فبراير',
  'مارس',
  'أبريل',
  'مايو',
  'يونيو',
  'يوليو',
  'أغسطس',
  'سبتمبر',
  'أكتوبر',
  'نوفمبر',
  'ديسمبر',
];

const List<String> _arabicWeekdays = [
  'الاثنين',
  'الثلاثاء',
  'الأربعاء',
  'الخميس',
  'الجمعة',
  'السبت',
  'الأحد',
];

String toArabicDigits(Object value) {
  const western = '0123456789';
  const eastern = '٠١٢٣٤٥٦٧٨٩';
  final source = value.toString();
  final buffer = StringBuffer();
  for (final rune in source.runes) {
    final char = String.fromCharCode(rune);
    final index = western.indexOf(char);
    buffer.write(index == -1 ? char : eastern[index]);
  }
  return buffer.toString();
}

String formatLongDate(DateTime date) {
  final weekday = _arabicWeekdays[date.weekday - 1];
  final month = _arabicMonths[date.month - 1];
  return '$weekday، ${toArabicDigits(date.day)} $month ${toArabicDigits(date.year)}';
}

String _formatTime(DateTime date) {
  final hour24 = date.hour;
  final isMorning = hour24 < 12;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;
  final minute = date.minute.toString().padLeft(2, '0');
  return '${toArabicDigits(hour12)}:${toArabicDigits(minute)} ${isMorning ? 'ص' : 'م'}';
}

String formatEntryDate(DateTime date, {DateTime? now}) {
  final reference = now ?? DateTime.now();
  final today = DateTime(reference.year, reference.month, reference.day);
  final day = DateTime(date.year, date.month, date.day);
  final difference = today.difference(day).inDays;
  if (difference == 0) {
    return 'اليوم، ${_formatTime(date)}';
  }
  if (difference == 1) {
    return 'أمس، ${_formatTime(date)}';
  }
  if (difference > 1 && difference < 7) {
    return 'منذ ${toArabicDigits(difference)} أيام، ${_formatTime(date)}';
  }
  return '${toArabicDigits(date.day)} ${_arabicMonths[date.month - 1]} ${toArabicDigits(date.year)}';
}

String greetingFor(DateTime now) {
  if (now.hour < 12) {
    return 'صباح الطمأنينة';
  }
  if (now.hour < 17) {
    return 'نهارك هادئ';
  }
  return 'مساء السكينة';
}
