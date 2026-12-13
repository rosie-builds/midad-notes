import 'package:flutter/widgets.dart';

/// Arabic-first copy with an English switch. Arabic is the default locale.
class L {
  const L(this.ar);
  final bool ar;

  static L of(BuildContext context) => L.ofLocale(Localizations.localeOf(context));

  static L ofLocale(Locale locale) => L(locale.languageCode == 'ar');

  String get localeCode => ar ? 'ar' : 'en';
  Locale get locale => Locale(localeCode);

  // Shell
  String get appName => ar ? 'مداد' : 'Midad';
  String get tagline => ar ? 'دفتر وقلم' : 'Paper & ink';
  String get library => ar ? 'المكتبة' : 'Library';
  String get search => ar ? 'بحث' : 'Search';
  String get settings => ar ? 'الإعدادات' : 'Settings';
  String get cancel => ar ? 'إلغاء' : 'Cancel';
  String get save => ar ? 'حفظ' : 'Save';
  String get done => ar ? 'تم' : 'Done';
  String get delete => ar ? 'حذف' : 'Delete';
  String get rename => ar ? 'إعادة تسمية' : 'Rename';
  String get close => ar ? 'إغلاق' : 'Close';
  String get move => ar ? 'نقل' : 'Move';
  String get add => ar ? 'إضافة' : 'Add';
  String get retry => ar ? 'حاول مرة أخرى' : 'Try again';
  String get untitled => ar ? 'بلا عنوان' : 'Untitled';

  // Library
  String get continueLabel => ar ? 'أكمل من حيث توقفت' : 'Pick up where you left';
  String get resume => ar ? 'متابعة' : 'Resume';
  String get all => ar ? 'الكل' : 'All';
  String get notebooks => ar ? 'دفاتر' : 'Notebooks';
  String get pdfs => ar ? 'ملفات PDF' : 'PDFs';
  String get tags => ar ? 'وسوم' : 'Tags';
  String get folders => ar ? 'مجلدات' : 'Folders';
  String get newFolder => ar ? 'مجلد جديد' : 'New folder';
  String get pinnedSection => ar ? 'مثبّتة' : 'Pinned';
  String get recentSection => ar ? 'الأحدث' : 'Recent';
  String get emptyLibrary => ar ? 'لا دفاتر بعد' : 'No notebooks yet';
  String get emptyLibraryHint => ar
      ? 'ابدأ دفترًا جديدًا، أو استورد ملف PDF واكتب فوقه.'
      : 'Start a notebook, or import a PDF and write on it.';
  String get emptySearch => ar ? 'لا نتائج' : 'Nothing found';
  String get emptySearchHint => ar
      ? 'جرّب كلمة من عنوان الدفتر أو من وسم.'
      : 'Try a word from a notebook title or a tag.';
  String get create => ar ? 'إنشاء' : 'Create';
  String get newNotebook => ar ? 'دفتر جديد' : 'New notebook';
  String get newNotebookHint => ar ? 'صفحة بيضاء جاهزة للقلم' : 'A blank page, ready for ink';
  String get importPdf => ar ? 'استيراد PDF' : 'Import PDF';
  String get importPdfHint => ar
      ? 'اكتب واظلّل فوق الصفحات مباشرة'
      : 'Annotate the pages directly';
  String get quickNote => ar ? 'ملاحظة سريعة' : 'Quick note';
  String get quickNoteHint => ar ? 'دفتر بصفحة واحدة' : 'A one-page notebook';
  String get chooseTemplate => ar ? 'اختر الورق' : 'Choose paper';
  String get allNotebooks => ar ? 'كل الدفاتر' : 'All notebooks';
  String get unfiled => ar ? 'بدون مجلد' : 'Unfiled';

  String notebooksCount(int n) =>
      ar ? '$n دفتر' : (n == 1 ? '1 notebook' : '$n notebooks');
  String pagesCount(int n) => ar ? '$n صفحة' : (n == 1 ? '1 page' : '$n pages');
  String pageOf(int a, int b) => ar ? 'صفحة $a من $b' : 'Page $a of $b';
  String resultsCount(int n) => ar ? '$n نتيجة' : (n == 1 ? '1 result' : '$n results');

  // Templates
  String get templateBlank => ar ? 'فارغ' : 'Blank';
  String get templateLined => ar ? 'مسطّر' : 'Lined';
  String get templateGrid => ar ? 'مربعات' : 'Grid';
  String get templateDotted => ar ? 'منقّط' : 'Dotted';

  String template(String key) {
    switch (key) {
      case 'lined':
        return templateLined;
      case 'grid':
        return templateGrid;
      case 'dotted':
        return templateDotted;
      default:
        return templateBlank;
    }
  }

  // Editor
  String get pen => ar ? 'قلم' : 'Pen';
  String get highlighter => ar ? 'تظليل' : 'Highlighter';
  String get eraser => ar ? 'ممحاة' : 'Eraser';
  String get lasso => ar ? 'تحديد' : 'Select';
  String get hand => ar ? 'تحريك' : 'Move';
  String get undo => ar ? 'تراجع' : 'Undo';
  String get redo => ar ? 'إعادة' : 'Redo';
  String get size => ar ? 'الحجم' : 'Size';
  String get opacity => ar ? 'الشفافية' : 'Opacity';
  String get colors => ar ? 'الألوان' : 'Colours';
  String get tool => ar ? 'الأداة' : 'Tool';
  String get newPage => ar ? 'صفحة جديدة' : 'New page';
  String get deletePage => ar ? 'حذف الصفحة' : 'Delete page';
  String get deletePageBody => ar
      ? 'هيتشال الرسم اللي على الصفحة دي.'
      : 'The ink on this page will be removed.';
  String get export => ar ? 'تصدير' : 'Export';
  String get exportPdf => ar ? 'تصدير الدفتر PDF' : 'Export notebook as PDF';
  String get exportPng => ar ? 'تصدير الصفحة صورة' : 'Export page as image';
  String get exporting => ar ? 'بيتصدّر…' : 'Exporting…';
  String get exported => ar ? 'تم التصدير' : 'Exported';
  String get exportFailed => ar ? 'التصدير فشل' : 'Export failed';
  String get importingPdf => ar ? 'بيتجهّز الملف…' : 'Preparing PDF…';
  String get importFailed => ar ? 'استيراد الـPDF فشل' : 'PDF import failed';
  String get drawing => ar ? 'رسم' : 'Ink';
  String get noInk => ar ? 'لسه مفيش كتابة' : 'No ink yet';
  String get details => ar ? 'تفاصيل الدفتر' : 'Notebook details';
  String get titleLabel => ar ? 'اسم الدفتر' : 'Notebook title';
  String get folderLabel => ar ? 'المجلد' : 'Folder';
  String get tagsLabel => ar ? 'الوسوم' : 'Tags';
  String get addTag => ar ? 'وسم جديد' : 'New tag';
  String get deleteNotebook => ar ? 'حذف الدفتر' : 'Delete notebook';
  String get deleteNotebookBody => ar
      ? 'كل صفحاته وهتتشال معاه، ومفيش رجوع.'
      : 'Its pages go with it. This cannot be undone.';
  String get pin => ar ? 'تثبيت' : 'Pin';
  String get unpin => ar ? 'إلغاء التثبيت' : 'Unpin';
  String get pageTemplate => ar ? 'ورق الصفحة' : 'Page paper';
  String get pressureWidth => ar ? 'العرض حسب ضغط القلم' : 'Width from pen pressure';
  String get pressureWidthHint => ar
      ? 'يشتغل مع قلم نشط زي S Pen'
      : 'Works with an active stylus such as S Pen';
  String get savedLabel => ar ? 'محفوظ' : 'Saved';
  String get pdfPageNote => ar ? 'صفحة من ملف PDF' : 'Imported PDF page';
  String get undoEmpty => ar ? 'مفيش حاجة تتراجع' : 'Nothing to undo';

  // Search
  String get searchHint => ar ? 'ابحث في العناوين والوسوم' : 'Search titles and tags';
  String get searchAll => ar ? 'كل الدفاتر' : 'All notebooks';

  // Settings
  String get appearance => ar ? 'المظهر' : 'Appearance';
  String get themeLight => ar ? 'فاتح' : 'Light';
  String get themeDark => ar ? 'داكن' : 'Dark';
  String get themeSystem => ar ? 'النظام' : 'System';
  String get language => ar ? 'اللغة' : 'Language';
  String get arabic => ar ? 'العربية' : 'Arabic';
  String get english => ar ? 'الإنجليزية' : 'English';
  String get writing => ar ? 'الكتابة' : 'Writing';
  String get defaultTemplate => ar ? 'الورق الافتراضي' : 'Default paper';
  String get data => ar ? 'البيانات' : 'Data';
  String get storageUsed => ar ? 'المساحة المستخدمة' : 'Storage used';
  String get localOnly => ar
      ? 'كل حاجة محفوظة على الجهاز في SQLite، من غير حساب ولا إنترنت.'
      : 'Everything lives on this device in SQLite. No account, no network.';
  String get about => ar ? 'حول' : 'About';
  String get version => ar ? 'الإصدار' : 'Version';
  String get madeWithInk => ar ? 'مكتوب بالقلم' : 'Written with ink';
  String get countSummary => ar ? 'ملخص' : 'Summary';

  String timeAgo(DateTime? then, {DateTime? now}) {
    if (then == null) return ar ? 'لسه' : 'new';
    final n = now ?? DateTime.now();
    final d = n.difference(then);
    if (d.inMinutes < 1) return ar ? 'الآن' : 'now';
    if (d.inMinutes < 60) return ar ? 'قبل ${d.inMinutes} د' : '${d.inMinutes}m ago';
    if (d.inHours < 24) return ar ? 'قبل ${d.inHours} س' : '${d.inHours}h ago';
    if (d.inDays == 1) return ar ? 'امبارح' : 'yesterday';
    if (d.inDays < 7) return ar ? 'قبل ${d.inDays} ي' : '${d.inDays}d ago';
    final months = ar
        ? ['يناير','فبراير','مارس','أبريل','مايو','يونيو','يوليو','أغسطس','سبتمبر','أكتوبر','نوفمبر','ديسمبر']
        : ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${then.day} ${months[then.month - 1]}';
  }
}

/// Convenience: `context.l.library`
extension LContext on BuildContext {
  L get l => L.of(this);
}
