import 'package:flutter/widgets.dart';

class RequesterCopy {
  const RequesterCopy(this.arabic);

  final bool arabic;

  static RequesterCopy of(BuildContext context) =>
      RequesterCopy(Localizations.localeOf(context).languageCode == 'ar');

  String get welcome => arabic ? 'طلب لشخص آخر' : 'Requesting for someone else';
  String get intro => arabic
      ? 'سجّل بصفتك مقدّم طلب لمتابعة الطلبات التي ترسلها نيابةً عن شخص آخر.'
      : 'Create a separate requester account to submit and follow requests for someone else.';
  String get createAccount =>
      arabic ? 'إنشاء حساب مقدّم طلب' : 'Create requester account';
  String get signIn => arabic ? 'تسجيل الدخول' : 'Sign in';
  String get alreadyAccount =>
      arabic ? 'لديك حساب بالفعل؟' : 'Already have an account?';
  String get noAccount => arabic ? 'ليس لديك حساب؟' : 'New to Helping Hands?';
  String get name => arabic ? 'الاسم الكامل' : 'Full name';
  String get email => arabic ? 'البريد الإلكتروني' : 'Email address';
  String get password => arabic ? 'كلمة المرور' : 'Password';
  String get passwordHint => arabic
      ? '١٢ حرفًا على الأقل، مع حرف كبير وصغير ورقم ورمز'
      : '12+ characters with uppercase, lowercase, number and symbol';
  String get nameRequired => arabic ? 'أدخل الاسم' : 'Enter your name';
  String get emailInvalid =>
      arabic ? 'أدخل بريدًا إلكترونيًا صحيحًا' : 'Enter a valid email';
  String get passwordShort => arabic
      ? 'استخدم ١٢ حرفًا مع حرف كبير وصغير ورقم ورمز'
      : 'Use 12+ characters with uppercase, lowercase, number and symbol';
  String get create => arabic ? 'إنشاء الحساب' : 'Create account';
  String get accountCreated => arabic ? 'تم إنشاء الحساب' : 'Account created';
  String get signInNext =>
      arabic ? 'سجّل الدخول للمتابعة' : 'Sign in to continue';
  String get genericError => arabic
      ? 'تعذر إكمال الطلب. حاول مرة أخرى.'
      : 'We could not complete that. Please try again.';
  String get invalidCredentials => arabic
      ? 'البريد الإلكتروني أو كلمة المرور غير صحيحة.'
      : 'Email or password was not accepted.';
  String get forbidden => arabic
      ? 'هذا الحساب ليس حساب مقدّم طلب.'
      : 'This account does not have requester access.';
  String get serviceUnavailable => arabic
      ? 'الخدمة غير متاحة الآن. حاول لاحقًا.'
      : 'The service is unavailable. Try again shortly.';
  String get requests => arabic ? 'طلباتي المقدّمة' : 'Requests I submitted';
  String get requestsIntro => arabic
      ? 'تابع الطلبات التي أرسلتها نيابةً عن الآخرين.'
      : 'Follow requests you submitted for another person.';
  String get newRequest =>
      arabic ? 'طلب جديد لشخص آخر' : 'Start a request for someone';
  String get emptyRequests => arabic ? 'لا توجد طلبات بعد' : 'No requests yet';
  String get emptyRequestsHint => arabic
      ? 'ستظهر هنا الطلبات التي ترسلها.'
      : 'Requests you submit will appear here.';
  String get reload => arabic ? 'إعادة المحاولة' : 'Try again';
  String get signOut => arabic ? 'تسجيل الخروج' : 'Sign out';
  String get person => arabic ? 'عن الشخص المحتاج' : 'About the person';
  String get personName =>
      arabic ? 'اسم الشخص أو الأسرة' : 'Person or family name';
  String get contact =>
      arabic ? 'وسيلة تواصل (اختياري)' : 'Contact details (optional)';
  String get family => arabic ? 'طلب لأسرة' : 'This is for a family';
  String get individual => arabic ? 'طلب لفرد' : 'This is for an individual';
  String get situation => arabic ? 'وصف الاحتياج' : 'Describe the situation';
  String get situationHint => arabic
      ? 'شارك المعلومات الضرورية فقط.'
      : 'Share only the information needed to understand the request.';
  String get needs => arabic ? 'الاحتياجات' : 'Needs';
  String get addNeed => arabic ? 'إضافة احتياج' : 'Add a need';
  String get selectService => arabic ? 'اختر الاحتياج' : 'Choose a need';
  String get quantity => arabic ? 'الكمية' : 'Quantity';
  String get priorHelp =>
      arabic ? 'مساعدة سابقة (اختياري)' : 'Previous assistance (optional)';
  String get priorHelpHint => arabic
      ? 'اذكر ما تم الإبلاغ عنه سابقًا لمساعدة المراجعة.'
      : 'Describe assistance previously reported, if relevant.';
  String get priorHelpQuantity =>
      arabic ? 'الكمية السابقة' : 'Previously reported quantity';
  String get review => arabic ? 'مراجعة الطلب' : 'Review request';
  String get reviewHint => arabic
      ? 'راجع المعلومات قبل الإرسال. لن يظهر رقم مرجعي إلا بعد تأكيد الخادم.'
      : 'Review these details before sending. A reference appears only after the server confirms submission.';
  String get refreshCatalog =>
      arabic ? 'تحديث قائمة الاحتياجات' : 'Refresh needs catalog';
  String get catalogChanged => arabic
      ? 'تحدّثت قائمة الاحتياجات. اختر العناصر الحالية للمتابعة.'
      : 'The needs catalog changed. Choose current items to continue.';
  String get retrySame =>
      arabic ? 'إعادة المحاولة بنفس الطلب' : 'Retry this same submission';
  String get authority => arabic
      ? 'لديّ صلاحية تقديم هذا الطلب نيابةً عن الشخص أو الأسرة المذكورة.'
      : 'I am authorized to submit this request on behalf of the person or family named.';
  String get sharing => arabic
      ? 'أوافق على مشاركة المعلومات الضرورية مع الجهات المخوّلة لمراجعة الطلب.'
      : 'I agree that necessary information may be shared with authorized participants reviewing this request.';
  String get submit => arabic ? 'إرسال الطلب' : 'Submit request';
  String get back => arabic ? 'رجوع' : 'Back';
  String get continueLabel => arabic ? 'متابعة' : 'Continue';
  String get receipt => arabic ? 'تم استلام الطلب' : 'Request received';
  String get receiptHint => arabic
      ? 'تم تأكيد الإرسال من الخادم. احتفظ بالرقم للمتابعة.'
      : 'The server confirmed submission. Keep this reference to follow progress.';
  String get reference => arabic ? 'الرقم المرجعي' : 'Reference';
  String get openRequest => arabic ? 'عرض حالة الطلب' : 'View request progress';
  String get progress => arabic ? 'التقدم والتحديثات' : 'Progress and updates';
  String get history => arabic ? 'سجل التحديثات' : 'Update history';
  String get reportedOutcomes =>
      arabic ? 'تقارير المساعدة' : 'Reported assistance';
  String get needsLabel => arabic ? 'الاحتياجات المقدمة' : 'Submitted needs';
  String get noHistory =>
      arabic ? 'لا توجد تحديثات بعد' : 'No updates have been recorded yet.';
  String get confirmReport =>
      arabic ? 'أؤكد ملاحظتي' : 'I agree with this report';
  String get disputeReport => arabic ? 'إرسال ملاحظة' : 'Raise a concern';
  String get disputeReason =>
      arabic ? 'اشرح سبب الملاحظة' : 'Tell us what needs review';
  String get sendFeedback => arabic ? 'إرسال الملاحظة' : 'Send feedback';
  String get feedbackSent =>
      arabic ? 'تم تسجيل ملاحظتك' : 'Your feedback was recorded';
  String get reportDisclaimer => arabic
      ? 'هذا تقرير مشارك عن المساعدة، وليس إثباتًا مستقلًا على التسليم.'
      : 'This is a participant report, not independent proof that assistance was delivered.';
  String get sessionExpired => arabic
      ? 'انتهت الجلسة. سجّل الدخول مجددًا.'
      : 'Your session expired. Please sign in again.';
  String get denied => arabic
      ? 'لا تملك صلاحية عرض هذا الطلب.'
      : 'You do not have access to this request.';
  String get notFound =>
      arabic ? 'لم يتم العثور على الطلب.' : 'This request could not be found.';
  String get conflict => arabic
      ? 'تغيّر الطلب. حدّث الصفحة ثم حاول مجددًا.'
      : 'This request changed. Refresh before trying again.';
  String get uncertain => arabic
      ? 'لم يصل تأكيد الإرسال. لا ترسل طلبًا جديدًا الآن؛ أعد المحاولة بنفس الطلب.'
      : 'Submission could not be confirmed. Do not create a new request; retry this same submission.';
  String get loading => arabic ? 'جارٍ التحميل…' : 'Loading…';
  String get noNeeds =>
      arabic ? 'أضف احتياجًا واحدًا على الأقل.' : 'Add at least one need.';
  String get consentRequired => arabic
      ? 'يلزم تأكيد الصلاحية ومشاركة المعلومات.'
      : 'Confirm authority and information sharing to continue.';
  String get remove => arabic ? 'إزالة' : 'Remove';
  String get status => arabic ? 'الحالة' : 'Status';
  String get addPriorEvidence => arabic
      ? 'إرفاق مستند مساعدة سابقة (اختياري)'
      : 'Attach a previous-assistance document (optional)';
  String get evidenceAttached =>
      arabic ? 'تم إرفاق المستند' : 'Document attached';
  String get evidenceTooLarge => arabic
      ? 'الحد الأقصى لحجم الملف ١٠ ميغابايت.'
      : 'The file must be 10 MiB or smaller.';
  String get evidenceFailed =>
      arabic ? 'تعذر إرفاق المستند.' : 'The document could not be attached.';
  String get evidenceType =>
      arabic ? 'اختر PDF أو JPEG أو PNG.' : 'Choose a PDF, JPEG, or PNG file.';
}
