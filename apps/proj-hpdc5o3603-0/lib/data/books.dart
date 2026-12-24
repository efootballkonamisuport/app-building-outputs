import '../models.dart';
import 'classics.dart';
import 'ideas.dart';
import 'novels.dart';
import 'podcasts.dart';

export 'podcasts.dart' show catalogPodcasts;

const List<Book> catalogBooks = [
  ...classicBooks,
  ...novelBooks,
  ...ideaBooks,
];

const List<String> kCategoryOrder = [
  'روايات',
  'رواية بوليسية',
  'الشعر',
  'التراث',
  'أدب سوداني',
  'علم النفس',
  'اقتصاد',
];
