import 'package:flutter/material.dart';

import 'format.dart';

enum PostKind { photo, reel }

enum NotificationType { likes, comments, follows }

class Creator {
  Creator({
    required this.id,
    required this.name,
    required this.handle,
    required this.bio,
    required this.emoji,
    required this.paletteIndex,
    required this.followers,
    this.isFollowing = false,
  });

  final String id;
  final String name;
  final String handle;
  final String bio;
  final String emoji;
  final int paletteIndex;
  final int followers;
  bool isFollowing;
}

class FeedPost {
  FeedPost({
    required this.id,
    required this.creatorId,
    required this.caption,
    required this.emoji,
    required this.paletteIndex,
    required this.kind,
    required this.likes,
    required this.commentsCount,
    required this.saves,
    required this.tags,
    required this.timeLabel,
    this.location,
    this.music,
    this.liked = false,
    this.saved = false,
    this.isMine = false,
  });

  final String id;
  final String creatorId;
  final String caption;
  final String emoji;
  final int paletteIndex;
  final PostKind kind;
  final List<String> tags;
  final String? location;
  final String timeLabel;
  final String? music;
  final bool isMine;
  int likes;
  int commentsCount;
  int saves;
  bool liked;
  bool saved;
}

class CommentItem {
  const CommentItem({
    required this.id,
    required this.authorName,
    required this.emoji,
    required this.paletteIndex,
    required this.text,
    required this.timeLabel,
  });

  final String id;
  final String authorName;
  final String emoji;
  final int paletteIndex;
  final String text;
  final String timeLabel;
}

class NotificationActor {
  const NotificationActor({
    required this.name,
    required this.emoji,
    required this.paletteIndex,
    this.detail,
  });

  final String name;
  final String emoji;
  final int paletteIndex;
  final String? detail;
}

class NotificationGroup {
  NotificationGroup({
    required this.id,
    required this.type,
    required this.actors,
    required this.count,
    required this.timeLabel,
    required this.targetEmoji,
    required this.targetPaletteIndex,
    this.targetPostId,
    this.targetLabel,
    this.preview = '',
    this.targetIsReel = false,
    this.isRead = false,
  });

  final String id;
  final NotificationType type;
  final List<NotificationActor> actors;
  final int count;
  final String timeLabel;
  final String? targetPostId;
  final String? targetLabel;
  final String targetEmoji;
  final int targetPaletteIndex;
  final String preview;
  final bool targetIsReel;
  bool isRead;
}

/// A view model used by the notifications screen. When grouping is on, one
/// entry represents many identical actions; when off, every actor gets a row.
class NotificationEntry {
  const NotificationEntry({
    required this.id,
    required this.groupId,
    required this.type,
    required this.title,
    required this.timeLabel,
    required this.actors,
    required this.count,
    required this.targetEmoji,
    required this.targetPaletteIndex,
    this.body,
    this.targetPostId,
    this.targetLabel,
    this.targetIsReel = false,
    this.isRead = false,
  });

  final String id;
  final String groupId;
  final NotificationType type;
  final String title;
  final String? body;
  final String timeLabel;
  final List<NotificationActor> actors;
  final int count;
  final String? targetPostId;
  final String? targetLabel;
  final String targetEmoji;
  final int targetPaletteIndex;
  final bool targetIsReel;
  final bool isRead;
}

class AppState extends ChangeNotifier {
  AppState() {
    _seed();
  }

  final List<Creator> creators = [];
  final List<FeedPost> posts = [];
  final List<NotificationGroup> notifications = [];
  final Map<String, List<CommentItem>> _comments = {};

  String _category = 'لك';
  ThemeMode _themeMode = ThemeMode.system;
  bool _groupNotifications = true;
  bool _isRefreshing = false;
  bool _disposed = false;
  int _mineSequence = 0;

  String get category => _category;
  ThemeMode get themeMode => _themeMode;
  bool get groupNotifications => _groupNotifications;
  bool get isRefreshing => _isRefreshing;

  Creator get me => creators.firstWhere((creator) => creator.id == 'me');

  Map<String, Creator> get _creatorsById => {
        for (final creator in creators) creator.id: creator,
      };

  Creator creatorOf(FeedPost post) => _creatorsById[post.creatorId] ?? me;

  List<FeedPost> get reels =>
      posts.where((post) => post.kind == PostKind.reel).toList(growable: false);

  List<FeedPost> get myPosts =>
      posts.where((post) => post.isMine).toList(growable: false);

  List<FeedPost> get savedPosts =>
      posts.where((post) => post.saved).toList(growable: false);

  List<Creator> get spotlightCreators => creators
      .where((creator) => !creator.isMine)
      .take(5)
      .toList(growable: false);

  List<FeedPost> get filteredFeed {
    final photos = posts.where((post) => post.kind == PostKind.photo);
    switch (_category) {
      case 'محفوظات':
        return photos.where((post) => post.saved).toList(growable: false);
      case 'تصوير':
        return photos
            .where((post) => post.tags.contains('تصوير'))
            .toList(growable: false);
      case 'قريب منك':
        return photos
            .where((post) => (post.location ?? '').isNotEmpty)
            .toList(growable: false);
      default:
        return photos.toList(growable: false);
    }
  }

  List<CommentItem> commentsFor(String postId) => _comments[postId] ?? const [];

  int get unreadGroupCount =>
      notifications.where((group) => !group.isRead).length;

  int get unreadActionCount => notifications
      .where((group) => !group.isRead)
      .fold(0, (total, group) => total + group.count);

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    _emit();
  }

  void setThemeMode(ThemeMode mode) {
    if (_themeMode == mode) return;
    _themeMode = mode;
    _emit();
  }

  void setNotificationGrouping(bool value) {
    if (_groupNotifications == value) return;
    _groupNotifications = value;
    _emit();
  }

  void toggleLike(String postId) {
    final post = _postById(postId);
    if (post == null) return;
    post.liked = !post.liked;
    post.likes += post.liked ? 1 : -1;
    _emit();
  }

  void toggleSave(String postId) {
    final post = _postById(postId);
    if (post == null) return;
    post.saved = !post.saved;
    post.saves += post.saved ? 1 : -1;
    _emit();
  }

  void toggleFollow(String creatorId) {
    final creator = _creatorById(creatorId);
    if (creator == null || creator.id == 'me') return;
    creator.isFollowing = !creator.isFollowing;
    _emit();
  }

  void addComment(String postId, String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return;
    final post = _postById(postId);
    if (post == null) return;
    final list = List<CommentItem>.of(_comments[postId] ?? const []);
    _comments[postId] = list;
    list.add(
      CommentItem(
        id: 'c_${DateTime.now().microsecondsSinceEpoch}',
        authorName: me.name,
        emoji: me.emoji,
        paletteIndex: me.paletteIndex,
        text: cleaned,
        timeLabel: 'الآن',
      ),
    );
    post.commentsCount += 1;
    _emit();
  }

  FeedPost addPost({
    required String caption,
    required String emoji,
    required int paletteIndex,
    required PostKind kind,
  }) {
    final cleaned = caption.trim();
    final tags = RegExp(r'#[^\s#]+')
        .allMatches(cleaned)
        .map((match) => match.group(0)!.replaceFirst('#', ''))
        .toList(growable: false);
    final post = FeedPost(
      id: 'mine_${++_mineSequence}',
      creatorId: 'me',
      caption: cleaned,
      emoji: emoji,
      paletteIndex: paletteIndex,
      kind: kind,
      likes: 0,
      commentsCount: 0,
      saves: 0,
      tags: tags,
      location: 'الرياض',
      timeLabel: 'الآن',
      music: kind == PostKind.reel ? 'صوتك الأصلي' : null,
      isMine: true,
    );
    posts.insert(0, post);
    _emit();
    return post;
  }

  void markNotificationRead(String groupId) {
    final group = _groupById(groupId);
    if (group == null || group.isRead) return;
    group.isRead = true;
    _emit();
  }

  void markAllNotificationsRead() {
    var changed = false;
    for (final group in notifications) {
      if (!group.isRead) {
        group.isRead = true;
        changed = true;
      }
    }
    if (changed) _emit();
  }

  List<NotificationEntry> notificationEntries({
    NotificationType? filter,
    bool? grouped,
  }) {
    final useGroups = grouped ?? _groupNotifications;
    final entries = <NotificationEntry>[];
    for (final group in notifications) {
      if (filter != null && group.type != filter) continue;
      if (useGroups) {
        entries.add(_entryForGroup(group));
      } else {
        for (var i = 0; i < group.actors.length; i++) {
          entries.add(_entryForActor(group, group.actors[i], i));
        }
      }
    }
    return entries;
  }

  Future<void> refreshFeed() async {
    if (_isRefreshing) return;
    _isRefreshing = true;
    _emit();
    await Future<void>.delayed(const Duration(milliseconds: 750));
    _isRefreshing = false;
    _emit();
  }

  FeedPost? _postById(String id) {
    for (final post in posts) {
      if (post.id == id) return post;
    }
    return null;
  }

  Creator? _creatorById(String id) {
    for (final creator in creators) {
      if (creator.id == id) return creator;
    }
    return null;
  }

  NotificationGroup? _groupById(String id) {
    for (final group in notifications) {
      if (group.id == id) return group;
    }
    return null;
  }

  List<NotificationActor> _avatars(NotificationGroup group) =>
      group.actors.take(3).toList(growable: false);

  NotificationEntry _entryForGroup(NotificationGroup group) {
    final first = group.actors.first.name;
    final others = group.count - 1;
    late String title;
    switch (group.type) {
      case NotificationType.likes:
        title = others <= 0
            ? 'إعجاب جديد من $first بمنشورك'
            : '$first و${arDigits(others)} آخرون أرسلوا إعجابهم بمنشورك';
        break;
      case NotificationType.comments:
        title = others <= 0
            ? 'تعليق جديد من $first على منشورك'
            : '$first و${arDigits(others)} آخرون تركوا تعليقات على منشورك';
        break;
      case NotificationType.follows:
        title = group.count <= 1
            ? '$first الآن من متابعيك'
            : '${arDigits(group.count)} مبدعين جدد بدأوا بمتابعتك';
        break;
    }
    String? body;
    if (group.type == NotificationType.likes && group.targetLabel != null) {
      body = 'على «${group.targetLabel}»';
    } else if (group.type == NotificationType.comments &&
        group.preview.isNotEmpty) {
      body = '«${group.preview}»';
    } else if (group.type == NotificationType.follows) {
      body = 'اكتشف أعمالهم وتعرّف عليهم';
    }
    return NotificationEntry(
      id: group.id,
      groupId: group.id,
      type: group.type,
      title: title,
      body: body,
      timeLabel: group.timeLabel,
      actors: _avatars(group),
      count: group.count,
      targetPostId: group.targetPostId,
      targetLabel: group.targetLabel,
      targetEmoji: group.targetEmoji,
      targetPaletteIndex: group.targetPaletteIndex,
      targetIsReel: group.targetIsReel,
      isRead: group.isRead,
    );
  }

  NotificationEntry _entryForActor(
    NotificationGroup group,
    NotificationActor actor,
    int index,
  ) {
    late String title;
    String? body;
    switch (group.type) {
      case NotificationType.likes:
        title = 'إعجاب من ${actor.name} بمنشورك';
        if (group.targetLabel != null) body = 'على «${group.targetLabel}»';
        break;
      case NotificationType.comments:
        title = 'تعليق من ${actor.name} على منشورك';
        body = actor.detail == null ? null : '«${actor.detail}»';
        break;
      case NotificationType.follows:
        title = '${actor.name} الآن من متابعيك';
        break;
    }
    return NotificationEntry(
      id: '${group.id}_$index',
      groupId: group.id,
      type: group.type,
      title: title,
      body: body,
      timeLabel: group.timeLabel,
      actors: [actor],
      count: 1,
      targetPostId: group.targetPostId,
      targetLabel: group.targetLabel,
      targetEmoji: group.targetEmoji,
      targetPaletteIndex: group.targetPaletteIndex,
      targetIsReel: group.targetIsReel,
      isRead: group.isRead,
    );
  }

  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _seed() {
    creators.addAll([
      Creator(
        id: 'me',
        name: 'ليان الحربي',
        handle: '@layan.lens',
        bio: 'أصوّر الضوء العابر. مبدعة من الرياض، أحب الشارع والغروب.',
        emoji: '📷',
        paletteIndex: 4,
        followers: 12400,
      ),
      Creator(
        id: 'reem',
        name: 'ريم العتيبي',
        handle: '@reem.frames',
        bio: 'مطاردة الغروب في كل مدينة. ضوء دافئ وحكايات قصيرة.',
        emoji: '🌇',
        paletteIndex: 0,
        followers: 48200,
        isFollowing: true,
      ),
      Creator(
        id: 'faisal',
        name: 'فيصل ناصر',
        handle: '@faisal.shoots',
        bio: 'شارع، مطر، وأصفر. أصوّر ما يمر بسرعة.',
        emoji: '🎞️',
        paletteIndex: 1,
        followers: 21800,
        isFollowing: true,
      ),
      Creator(
        id: 'dana',
        name: 'دانة سالم',
        handle: '@dana.colors',
        bio: 'أخلط الألوان وأتركها تحكي. تجارب بصرية كل أسبوع.',
        emoji: '🎨',
        paletteIndex: 2,
        followers: 37400,
        isFollowing: true,
      ),
      Creator(
        id: 'omar',
        name: 'عمر خالد',
        handle: '@omar.streets',
        bio: 'لوح، رصيف، وكاميرا قديمة. الحركة أجمل من الكمال.',
        emoji: '🛹',
        paletteIndex: 3,
        followers: 14600,
      ),
      Creator(
        id: 'sara',
        name: 'سارة القحطاني',
        handle: '@sara.quiet',
        bio: 'تفاصيل صغيرة: بخار القهوة، موج خفيف، وضوء الصباح.',
        emoji: '☕',
        paletteIndex: 5,
        followers: 9800,
        isFollowing: true,
      ),
    ]);

    posts.addAll([
      FeedPost(
        id: 'p1',
        creatorId: 'reem',
        caption:
            'آخر ضوء قبل أن ينام المدينة. انتظرت عشر دقائق فقط… وكانت تستحق.',
        emoji: '🌇',
        paletteIndex: 0,
        kind: PostKind.photo,
        likes: 1284,
        commentsCount: 46,
        saves: 92,
        tags: const ['تصوير', 'غروب'],
        location: 'الرياض',
        timeLabel: 'قبل ١٢ د',
      ),
      FeedPost(
        id: 'p2',
        creatorId: 'faisal',
        caption:
            'شارع هادئ بعد المطر. اللون الأصفر يبدو أجمل عندما يكون وحيداً.',
        emoji: '🚕',
        paletteIndex: 1,
        kind: PostKind.photo,
        likes: 842,
        commentsCount: 28,
        saves: 61,
        tags: const ['تصوير', 'شارع'],
        location: 'جدة',
        timeLabel: 'قبل ٣ س',
      ),
      FeedPost(
        id: 'p3',
        creatorId: 'dana',
        caption:
            'جرّبت أخلط الأزرق بالبرتقالي في نفس الإطار. النتيجة؟ مزاج كامل.',
        emoji: '🎨',
        paletteIndex: 2,
        kind: PostKind.photo,
        likes: 2301,
        commentsCount: 87,
        saves: 154,
        tags: const ['ألوان', 'إبداع'],
        location: 'الرياض',
        timeLabel: 'قبل ٥ س',
      ),
      FeedPost(
        id: 'p4',
        creatorId: 'omar',
        caption: 'لقطة سريعة أثناء العودة. أحياناً أفضل الصور تكون بلا تخطيط.',
        emoji: '🛹',
        paletteIndex: 3,
        kind: PostKind.photo,
        likes: 567,
        commentsCount: 19,
        saves: 33,
        tags: const ['شارع', 'حركة'],
        location: 'الدمام',
        timeLabel: 'قبل ٧ س',
      ),
      FeedPost(
        id: 'r1',
        creatorId: 'reem',
        caption: 'سبع ثوانٍ من الغروب… وأمنية واحدة.',
        emoji: '🌅',
        paletteIndex: 0,
        kind: PostKind.reel,
        likes: 3204,
        commentsCount: 142,
        saves: 288,
        tags: const ['تصوير', 'غروب'],
        location: 'الرياض',
        timeLabel: 'قبل ساعة',
        music: 'همس المدينة',
      ),
      FeedPost(
        id: 'r2',
        creatorId: 'omar',
        caption: 'خطوة جديدة على الرصيف. كرّرها حتى تصير سهلة.',
        emoji: '🛹',
        paletteIndex: 3,
        kind: PostKind.reel,
        likes: 1780,
        commentsCount: 64,
        saves: 121,
        tags: const ['حركة', 'شارع'],
        location: 'الدمام',
        timeLabel: 'قبل ٣ س',
        music: 'نبض الشارع',
      ),
      FeedPost(
        id: 'r3',
        creatorId: 'dana',
        caption: 'موج هادئ يعيد ترتيب اليوم.',
        emoji: '🌊',
        paletteIndex: 4,
        kind: PostKind.reel,
        likes: 986,
        commentsCount: 31,
        saves: 77,
        tags: const ['بحر', 'هدوء'],
        location: 'جدة',
        timeLabel: 'قبل ٦ س',
        music: 'موج خفيف',
      ),
    ]);

    _comments.addAll({
      'p1': const [
        CommentItem(
          id: 'p1c1',
          authorName: 'دانة سالم',
          emoji: '🎨',
          paletteIndex: 2,
          text: 'الدرجة اللونية هنا مثالية! أي وقت صوّرتها؟',
          timeLabel: 'قبل ٨ د',
        ),
        CommentItem(
          id: 'p1c2',
          authorName: 'فيصل ناصر',
          emoji: '🎞️',
          paletteIndex: 1,
          text: 'الانعكاس على المبنى يكسر القاعدة بشكل جميل.',
          timeLabel: 'قبل ٥ د',
        ),
      ],
      'p2': const [
        CommentItem(
          id: 'p2c1',
          authorName: 'ريم العتيبي',
          emoji: '🌇',
          paletteIndex: 0,
          text: 'الأصفر مع المطر مزيج لا يُقاوم.',
          timeLabel: 'قبل ساعتين',
        ),
        CommentItem(
          id: 'p2c2',
          authorName: 'عمر خالد',
          emoji: '🛹',
          paletteIndex: 3,
          text: 'كأنها لوحة من فيلم قديم.',
          timeLabel: 'قبل ساعة',
        ),
      ],
      'p3': const [
        CommentItem(
          id: 'p3c1',
          authorName: 'فيصل ناصر',
          emoji: '🎞️',
          paletteIndex: 1,
          text: 'التباين هنا جريء جداً.',
          timeLabel: 'قبل ٣ س',
        ),
        CommentItem(
          id: 'p3c2',
          authorName: 'ريم العتيبي',
          emoji: '🌇',
          paletteIndex: 0,
          text: 'أحببت كيف تركت الأزرق يتنفس.',
          timeLabel: 'قبل ساعتين',
        ),
      ],
      'p4': const [
        CommentItem(
          id: 'p4c1',
          authorName: 'دانة سالم',
          emoji: '🎨',
          paletteIndex: 2,
          text: 'الحركة واضحة حتى وهي ثابتة.',
          timeLabel: 'قبل ٤ س',
        ),
      ],
      'r1': const [
        CommentItem(
          id: 'r1c1',
          authorName: 'سارة القحطاني',
          emoji: '☕',
          paletteIndex: 5,
          text: 'سبع ثوانٍ وما تكفي!',
          timeLabel: 'قبل ٣٠ د',
        ),
        CommentItem(
          id: 'r1c2',
          authorName: 'عمر خالد',
          emoji: '🛹',
          paletteIndex: 3,
          text: 'الموسيقى مع اللون… تجربة كاملة.',
          timeLabel: 'قبل ٢٠ د',
        ),
      ],
      'r2': const [
        CommentItem(
          id: 'r2c1',
          authorName: 'ريم العتيبي',
          emoji: '🌇',
          paletteIndex: 0,
          text: 'أعدتها ثلاث مرات.',
          timeLabel: 'قبل ساعة',
        ),
      ],
      'r3': const [
        CommentItem(
          id: 'r3c1',
          authorName: 'فيصل ناصر',
          emoji: '🎞️',
          paletteIndex: 1,
          text: 'أشعر بالهدوء من أول ثانية.',
          timeLabel: 'قبل ساعتين',
        ),
      ],
    });

    notifications.addAll([
      NotificationGroup(
        id: 'g1',
        type: NotificationType.likes,
        count: 14,
        actors: const [
          NotificationActor(name: 'ريم العتيبي', emoji: '🌇', paletteIndex: 0),
          NotificationActor(name: 'فيصل ناصر', emoji: '🎞️', paletteIndex: 1),
          NotificationActor(name: 'دانة سالم', emoji: '🎨', paletteIndex: 2),
        ],
        targetPostId: 'p1',
        targetLabel: 'آخر ضوء قبل أن ينام المدينة',
        targetEmoji: '🌇',
        targetPaletteIndex: 0,
        timeLabel: 'قبل ٨ د',
      ),
      NotificationGroup(
        id: 'g2',
        type: NotificationType.comments,
        count: 3,
        actors: const [
          NotificationActor(
            name: 'دانة سالم',
            emoji: '🎨',
            paletteIndex: 2,
            detail: 'الدرجة اللونية هنا مثالية!',
          ),
          NotificationActor(
            name: 'فيصل ناصر',
            emoji: '🎞️',
            paletteIndex: 1,
            detail: 'التباين هنا جريء جداً.',
          ),
          NotificationActor(
            name: 'عمر خالد',
            emoji: '🛹',
            paletteIndex: 3,
            detail: 'كيف حافظت على الزرقة؟',
          ),
        ],
        targetPostId: 'p3',
        targetLabel: 'جرّبت أخلط الأزرق بالبرتقالي',
        targetEmoji: '🎨',
        targetPaletteIndex: 2,
        preview: 'الدرجة اللونية هنا مثالية!',
        timeLabel: 'قبل ٢٥ د',
      ),
      NotificationGroup(
        id: 'g3',
        type: NotificationType.follows,
        count: 4,
        actors: const [
          NotificationActor(name: 'عمر خالد', emoji: '🛹', paletteIndex: 3),
          NotificationActor(name: 'نورة العلي', emoji: '🌙', paletteIndex: 4),
          NotificationActor(name: 'ماجد حسن', emoji: '🎧', paletteIndex: 1),
          NotificationActor(name: 'سارة القحطاني', emoji: '☕', paletteIndex: 5),
        ],
        targetEmoji: '📷',
        targetPaletteIndex: 4,
        timeLabel: 'قبل ساعة',
      ),
      NotificationGroup(
        id: 'g4',
        type: NotificationType.likes,
        count: 6,
        actors: const [
          NotificationActor(name: 'سارة القحطاني', emoji: '☕', paletteIndex: 5),
          NotificationActor(name: 'ماجد حسن', emoji: '🎧', paletteIndex: 1),
          NotificationActor(name: 'نورة العلي', emoji: '🌙', paletteIndex: 4),
        ],
        targetPostId: 'p2',
        targetLabel: 'شارع هادئ بعد المطر',
        targetEmoji: '🚕',
        targetPaletteIndex: 1,
        timeLabel: 'قبل ٣ س',
        isRead: true,
      ),
      NotificationGroup(
        id: 'g5',
        type: NotificationType.comments,
        count: 2,
        actors: const [
          NotificationActor(
            name: 'ريم العتيبي',
            emoji: '🌇',
            paletteIndex: 0,
            detail: 'سبع ثوانٍ وما تكفي!',
          ),
          NotificationActor(
            name: 'فيصل ناصر',
            emoji: '🎞️',
            paletteIndex: 1,
            detail: 'الموسيقى مع اللون رائعة.',
          ),
        ],
        targetPostId: 'r1',
        targetLabel: 'سبع ثوانٍ من الغروب',
        targetEmoji: '🌅',
        targetPaletteIndex: 0,
        preview: 'سبع ثوانٍ وما تكفي!',
        targetIsReel: true,
        timeLabel: 'أمس',
        isRead: true,
      ),
      NotificationGroup(
        id: 'g6',
        type: NotificationType.follows,
        count: 1,
        actors: const [
          NotificationActor(name: 'نورة العلي', emoji: '🌙', paletteIndex: 4),
        ],
        targetEmoji: '📷',
        targetPaletteIndex: 4,
        timeLabel: 'أمس',
        isRead: true,
      ),
    ]);
  }
}

extension on Creator {
  bool get isMine => id == 'me';
}
