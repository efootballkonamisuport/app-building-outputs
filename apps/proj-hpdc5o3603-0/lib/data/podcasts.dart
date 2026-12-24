import '../models.dart';

const List<Podcast> catalogPodcasts = [
  Podcast(
    id: 'pod-diwan',
    title: 'بودكاست الديوان',
    host: 'سلمى العمري',
    tagline: 'رحلة في الأدب العربي',
    description:
        'جلسات أسبوعية هادئة في فضاء الأدب: روايات، شعر، وسِيَر كتّابٍ غيّروا ذائقتنا. حلقة كل أربعاء.',
    palette: 2,
    episodes: [
      PodcastEpisode(
        id: 'pd-1',
        title: 'لماذا نحب الروايات؟',
        description: 'عن الحاجة إلى حكايةٍ نعيش فيها حياةً أخرى، وعن الرواية العربية التي تُشبهنا.',
        minutes: 32,
      ),
      PodcastEpisode(
        id: 'pd-2',
        title: 'المتنبي ووجع العبقرية',
        description: 'شاعرٌ عاش وحيدًا ومات وحيدًا، وترك لنا أعظم ما قيل في الطموح والجرح.',
        minutes: 41,
      ),
      PodcastEpisode(
        id: 'pd-3',
        title: 'نجيب محفوظ والمقهى الذي صنع حكاية',
        description: 'كيف صارت الحارة المصرية عالَمًا روائيًا كاملًا على يد أستاذ الرواية العربية.',
        minutes: 38,
      ),
      PodcastEpisode(
        id: 'pd-4',
        title: 'الطيب صالح: صوت من الجنوب',
        description: 'قراءة في أدبٍ سودانيٍّ يجعل القرية قريبةً من القلب ومسافةً من الدهشة.',
        minutes: 44,
      ),
      PodcastEpisode(
        id: 'pd-5',
        title: 'الكتابة عند النساء العربيات',
        description: 'أصواتٌ نسائية أعادت تشكيل اللغة، وحكت ما لم يُحكَ من قبل.',
        minutes: 36,
      ),
    ],
  ),
  Podcast(
    id: 'pod-finjan',
    title: 'فنجان أدب',
    host: 'خالد بهجت',
    tagline: 'قراءات قصيرة مع رائحة القهوة',
    description: 'فنجانٌ من القهوة وكتابٌ واحد في كل حلقة. أحاديث قصيرة عن القراءة والكتب ومكتباتنا المنزلية.',
    palette: 0,
    episodes: [
      PodcastEpisode(
        id: 'pf-1',
        title: 'كتاب يستحق نهارك كله',
        description: 'لماذا بعض الكتب تطلب أن نقرأها على مهل، وكيف نمنحها الوقت الذي تستحق؟',
        minutes: 24,
      ),
      PodcastEpisode(
        id: 'pf-2',
        title: 'عن القراءة البطيئة',
        description: 'ليست كل صفحةٍ يجب أن تُنهى، وليس كل كتابٍ يجب أن يُقرأ مرة واحدة.',
        minutes: 19,
      ),
      PodcastEpisode(
        id: 'pf-3',
        title: 'متى نترك الكتاب؟',
        description: 'حديث عن حق القارئ في التوقف، وعن الكتب التي تعود إلينا في وقتها.',
        minutes: 22,
      ),
      PodcastEpisode(
        id: 'pf-4',
        title: 'مكتباتنا المنزلية',
        description: 'الرفوف ليست خشبًا وكتبًا؛ إنها سيرة صاحب البيت وأسراره الصغيرة.',
        minutes: 27,
      ),
    ],
  ),
  Podcast(
    id: 'pod-naqd',
    title: 'نقد بلا حدود',
    host: 'د. هالة سرور',
    tagline: 'رؤية فكرية في الأدب والفن',
    description: 'أكاديمية وناقدة أدبية تفتح أبواب التحليل: الرواية البوليسية، الكلاسيكيات، والترجمة كجسرٍ ثقافي.',
    palette: 5,
    episodes: [
      PodcastEpisode(
        id: 'pn-1',
        title: 'الرواية البوليسية العربية: بين اللغز والعدالة',
        description: 'هل نحتاج إلى محققٍ عربيٍّ جديد؟ وكيف تحل الرواية البوليسية أسئلة المجتمع؟',
        minutes: 36,
      ),
      PodcastEpisode(
        id: 'pn-2',
        title: 'لماذا نعود إلى الكلاسيكيات؟',
        description: 'عن النصوص القديمة التي لا تشيخ، وعن القراءة المعاصرة للتراث.',
        minutes: 33,
      ),
      PodcastEpisode(
        id: 'pn-3',
        title: 'الترجمة كجسر مائل',
        description: 'ما الذي يضيع في الترجمة، وما الذي يُكتسب حين نقرأ العالم بلغةٍ أخرى؟',
        minutes: 29,
      ),
      PodcastEpisode(
        id: 'pn-4',
        title: 'المدينة في الأدب',
        description: 'من بغداد إلى الإسكندرية: كيف تتحول المدينة إلى شخصيةٍ روائية.',
        minutes: 40,
      ),
    ],
  ),
  Podcast(
    id: 'pod-sawt',
    title: 'صوت من الضفة',
    host: 'بابكر الطيب',
    tagline: 'حكايات وذكريات من السودان',
    description: 'حكايات قصيرة من ضفاف النيل: قطارات، أغانٍ، ونخيل الشمال، بصوت الكاتب السوداني بابكر الطيب.',
    palette: 10,
    episodes: [
      PodcastEpisode(
        id: 'ps-1',
        title: 'قطار شندي',
        description: 'حكاية سائق قطارٍ في رحلته الأخيرة بين الخرطوم وشندي.',
        minutes: 28,
      ),
      PodcastEpisode(
        id: 'ps-2',
        title: 'أغاني الخرطوم القديمة',
        description: 'عن أغانٍ سكنت البيوت، وعن مدينةٍ تتذكّر بصوت العود.',
        minutes: 31,
      ),
      PodcastEpisode(
        id: 'ps-3',
        title: 'نخل الشمال',
        description: 'موسم جني التمر، والجدة، والأرض التي لا تُباع.',
        minutes: 26,
      ),
    ],
  ),
  Podcast(
    id: 'pod-falsafa',
    title: 'فلسفة على الماشي',
    host: 'يوسف كامل',
    tagline: 'أسئلة كبيرة في وقت قصير',
    description: 'كل حلقة سؤالٌ فلسفي واحد، وإجابةٌ بسيطة يمكن أن ترافقك في طريقك إلى العمل.',
    palette: 9,
    episodes: [
      PodcastEpisode(
        id: 'pfl-1',
        title: 'لماذا يوجد شر؟',
        description: 'أقدم سؤال في الفلسفة، من دون تعقيدٍ ولا مبالغة.',
        minutes: 18,
      ),
      PodcastEpisode(
        id: 'pfl-2',
        title: 'ما معنى أن تكون حرًا؟',
        description: 'بين الحرية كفعلٍ والحرية كشعور: قراءة بسيطة في سؤالٍ كبير.',
        minutes: 21,
      ),
      PodcastEpisode(
        id: 'pfl-3',
        title: 'الوله بالمعنى',
        description: 'لماذا لا يكفينا الطعام والمسكن، ولماذا نسأل دائمًا: لماذا؟',
        minutes: 17,
      ),
      PodcastEpisode(
        id: 'pfl-4',
        title: 'السعادة: بين الرغبة والرضا',
        description: 'هل نسعى إلى السعادة أم نصنعها؟ رحلة قصيرة مع بعض الحكماء.',
        minutes: 23,
      ),
    ],
  ),
];
