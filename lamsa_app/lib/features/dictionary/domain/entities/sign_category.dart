enum SignCategory { all, letters, emergency, family, dailyLife }

extension SignCategoryX on SignCategory {
  String get label => switch (this) {
        SignCategory.all => 'الكل',
        SignCategory.letters => 'الأحرف',
        SignCategory.emergency => 'الطوارئ',
        SignCategory.family => 'العائلة',
        SignCategory.dailyLife => 'الحياة اليومية',
      };
}