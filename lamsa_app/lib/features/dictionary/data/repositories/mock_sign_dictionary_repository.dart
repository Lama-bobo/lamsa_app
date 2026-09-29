import 'package:lamsa_app/features/dictionary/domain/entities/sign.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign_category.dart';
import 'package:lamsa_app/features/dictionary/domain/entities/sign_step.dart';
import 'package:lamsa_app/features/dictionary/domain/repositories/sign_dictionary_repository.dart';

class MockSignDictionaryRepository implements SignDictionaryRepository {
  const MockSignDictionaryRepository();

  @override
  Future<List<Sign>> fetchSigns() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return _signs;
  }

  static const List<Sign> _signs = [
    Sign(
      id: 'hello',
      title: 'مرحباً',
      subtitle: 'تحية',
      category: SignCategory.dailyLife,
      typeTag: 'إشارة حركية',
      videoUrl: 'assets/videos/hello.mp4',
      steps: [
        SignStep(order: 1, title: 'الخطوة 1', description: 'ارفع يدك'),
        SignStep(order: 2, title: 'الخطوة 2', description: 'وجّه راحة اليد'),
        SignStep(
          order: 3,
          title: 'الخطوة 3',
          description: 'حرّكها بنصف دائرة للخارج',
        ),
      ],
    ),
    Sign(
      id: 'thanks',
      title: 'شكراً',
      subtitle: 'امتنان',
      category: SignCategory.dailyLife,
      typeTag: 'يد واحدة',
      videoUrl: 'assets/videos/thanks.mp4',
      steps: [
        SignStep(order: 1, title: 'الخطوة 1', description: 'ضع أطراف أصابعك على ذقنك'),
        SignStep(order: 2, title: 'الخطوة 2', description: 'حافظ على راحة اليد للداخل'),
        SignStep(order: 3, title: 'الخطوة 3', description: 'حرّك يدك للأمام والأسفل'),
      ],
    ),
    Sign(
      id: 'help',
      title: 'مساعدة',
      subtitle: 'الطوارئ',
      category: SignCategory.emergency,
      typeTag: 'حركة مركبة',
      videoUrl: 'assets/videos/help.mp4',
      steps: [
        SignStep(order: 1, title: 'الخطوة 1', description: 'ارفع يدك اليمنى بقبضة مغلقة'),
        SignStep(order: 2, title: 'الخطوة 2', description: 'ضع اليد اليسرى مفتوحة تحتها'),
        SignStep(order: 3, title: 'الخطوة 3', description: 'ارفع كلتا اليدين للأعلى معاً'),
      ],
    ),
    Sign(
      id: 'family',
      title: 'عائلة',
      subtitle: 'العائلة',
      category: SignCategory.family,
      typeTag: 'كلتا اليدين',
      videoUrl: 'assets/videos/family.mp4',
      steps: [
        SignStep(order: 1, title: 'الخطوة 1', description: 'شكّل حرف F بكلتا يديك'),
        SignStep(order: 2, title: 'الخطوة 2', description: 'المس إبهاميك ببعضهما'),
        SignStep(order: 3, title: 'الخطوة 3', description: 'ارسم دائرة كاملة للخارج'),
      ],
    ),
  ];
}