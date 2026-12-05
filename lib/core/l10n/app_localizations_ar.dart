import 'app_localizations.dart';

class AppLocalizationsAr extends AppLocalizations {
  @override
  String get languageCode => 'ar';

  @override
  String get appTitle => 'ملاحظات';
  @override
  String get newNote => 'ملاحظة جديدة';
  @override
  String get searchHint => 'ابحث في الملاحظات';
  @override
  String get allNotes => 'الكل';
  @override
  String get categories => 'التصنيفات';
  @override
  String get manageCategories => 'إدارة التصنيفات';
  @override
  String get addCategory => 'إضافة تصنيف';
  @override
  String get categoryName => 'اسم التصنيف';
  @override
  String get categoryNameHint => 'مثال: وصفات';
  @override
  String get deleteCategory => 'حذف التصنيف';
  @override
  String get deleteCategoryBody => 'تبقى ملاحظاته وتصبح بدون تصنيف.';
  @override
  String get noCategory => 'بدون تصنيف';
  @override
  String get uncategorized => 'بدون تصنيف';
  @override
  String get categoryPersonal => 'شخصي';
  @override
  String get categoryWork => 'عمل';
  @override
  String get categoryIdeas => 'أفكار';

  @override
  String get save => 'حفظ';
  @override
  String get cancel => 'إلغاء';
  @override
  String get delete => 'حذف';
  @override
  String get close => 'إغلاق';
  @override
  String get pin => 'تثبيت';
  @override
  String get unpin => 'إلغاء التثبيت';
  @override
  String get lock => 'قفل';
  @override
  String get unlock => 'فتح';
  @override
  String get locked => 'مقفلة';
  @override
  String get removeLock => 'إزالة القفل';
  @override
  String get deleteNoteTitle => 'حذف الملاحظة؟';
  @override
  String get deleteNoteBody => 'ستُحذف على كل جهاز تتم مزامنته معه.';
  @override
  String get noteDeleted => 'تم حذف الملاحظة';
  @override
  String get undo => 'تراجع';

  @override
  String get emptyNotesTitle => 'لا توجد ملاحظات بعد';
  @override
  String get emptyNotesBody => 'اضغط + لكتابة أول ملاحظة.';
  @override
  String get noResultsTitle => 'لا توجد نتائج';
  @override
  String get noResultsBody => 'جرّب كلمة أو تصنيفًا آخر.';
  @override
  String get titleHint => 'العنوان';
  @override
  String get bodyHint => 'ابدأ الكتابة...';
  @override
  String get untitledNote => 'بدون عنوان';
  @override
  String noteCount(int count) => count == 1 ? 'ملاحظة واحدة' : '$count ملاحظات';

  @override
  String get settings => 'الإعدادات';
  @override
  String get appearance => 'المظهر';
  @override
  String get themeSystem => 'حسب النظام';
  @override
  String get themeLight => 'فاتح';
  @override
  String get themeDark => 'داكن';
  @override
  String get language => 'اللغة';
  @override
  String get english => 'الإنجليزية';
  @override
  String get arabic => 'العربية';
  @override
  String get security => 'الأمان';
  @override
  String get setPin => 'تعيين رمز';
  @override
  String get changePin => 'تغيير الرمز';
  @override
  String get removePin => 'إزالة الرمز';
  @override
  String get pinTitle => 'أدخل الرمز';
  @override
  String get pinCreateTitle => 'أنشئ رمزًا';
  @override
  String get pinCreateBody => 'يُستخدم لفتح الملاحظات المقفلة. من ٤ إلى ٦ أرقام.';
  @override
  String get pinConfirmTitle => 'تأكيد الرمز';
  @override
  String get pinMismatch => 'الرمزان غير متطابقين';
  @override
  String get pinWrong => 'الرمز غير صحيح';
  @override
  String get pinInvalid => 'استخدم من ٤ إلى ٦ أرقام';
  @override
  String get pinSaved => 'تم حفظ الرمز';
  @override
  String get pinRemoved => 'تمت إزالة الرمز';
  @override
  String get lockedNoteTitle => 'هذه الملاحظة مقفلة';
  @override
  String get lockedNoteBody => 'أدخل رمزك لقراءتها وتعديلها.';
  @override
  String get unlockNote => 'فتح الملاحظة';

  @override
  String get sync => 'المزامنة';
  @override
  String get syncNow => 'مزامنة الآن';
  @override
  String get syncNotConfigured => 'لا يوجد خادم مزامنة مُهيأ. تبقى الملاحظات على هذا الجهاز.';
  @override
  String get syncOffline => 'لا يوجد اتصال. تُحفظ التغييرات على هذا الجهاز.';
  @override
  String get syncInProgress => 'جارٍ المزامنة...';
  @override
  String get syncSucceeded => 'تمت المزامنة';
  @override
  String get syncFailed => 'فشلت المزامنة';
  @override
  String get syncNever => 'لم تتم المزامنة بعد';
  @override
  String get lastSync => 'آخر مزامنة';
  @override
  String get retry => 'إعادة المحاولة';
  @override
  String get errorGeneric => 'حدث خطأ';
}
