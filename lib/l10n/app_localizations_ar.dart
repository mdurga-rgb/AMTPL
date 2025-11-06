// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'AMTPL';

  @override
  String get selectLanguage => 'اختر اللغة';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get login => 'تسجيل الدخول';

  @override
  String get register => 'تسجيل';

  @override
  String get identityNumber => 'رقم الهوية';

  @override
  String get identityNumberHint => 'أدخل رقم هويتك المكون من 10 أرقام';

  @override
  String get identityNumberError => 'يرجى إدخال رقم هوية صحيح مكون من 10 أرقام';

  @override
  String get identityNumberInvalid => 'رقم الهوية يجب أن يبدأ بـ 1، 2، 3، أو 7';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get dateOfBirthHint => 'اختر الشهر والسنة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get emailHint => 'أدخل عنوان بريدك الإلكتروني';

  @override
  String get emailError => 'يرجى إدخال عنوان بريد إلكتروني صحيح';

  @override
  String get mobileNumber => 'رقم الجوال';

  @override
  String get mobileNumberHint => 'أدخل رقم الجوال المكون من 9 أرقام';

  @override
  String get mobileNumberError => 'رقم الجوال يجب أن يكون 9 أرقام ويبدأ بـ 5';

  @override
  String get submit => 'إرسال';

  @override
  String get verifyOTP => 'تحقق من رمز التحقق';

  @override
  String get otpSent => 'تم إرسال رمز التحقق إلى رقم جوالك';

  @override
  String get otpExpiresIn => 'ستنتهي صلاحية الرمز خلال';

  @override
  String get youCanResendOtp => 'يمكنك إعادة إرسال الرمز الآن';

  @override
  String get otpHint => 'أدخل رمز التحقق المكون من 4 أرقام';

  @override
  String get otpError => 'يرجى إدخال رمز تحقق صحيح مكون من 4 أرقام';

  @override
  String get resendOTP => 'إعادة إرسال رمز التحقق';

  @override
  String get userNotFound => 'رقم الهوية غير موجود';

  @override
  String get userNotFoundMessage => 'رقم الهوية غير موجود. يرجى التسجيل.';

  @override
  String get registerPrompt => 'ليس لديك حساب؟ سجل هنا';

  @override
  String get loginPrompt => 'لديك حساب بالفعل؟ سجل الدخول هنا';

  @override
  String get home => 'الرئيسية';

  @override
  String get claim => 'المطالبة';

  @override
  String get policies => 'الوثائق';

  @override
  String get profile => 'الملف الشخصي';

  @override
  String get motorInsurance => 'تأمين المركبات';

  @override
  String get welcomeMessage => 'مرحباً بك في لوحة تحكم التأمين';

  @override
  String get loading => 'جاري التحميل...';

  @override
  String get error => 'خطأ';

  @override
  String get success => 'نجح';

  @override
  String get tryAgain => 'حاول مرة أخرى';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirm => 'تأكيد';

  @override
  String get back => 'رجوع';

  @override
  String get next => 'التالي';

  @override
  String get done => 'تم';

  @override
  String get required => 'مطلوب';

  @override
  String get optional => 'اختياري';

  @override
  String get profileTitle => 'الملف الشخصي';

  @override
  String get personalInformation => 'المعلومات الشخصية';

  @override
  String get registrationNumber => 'رقم التسجيل';

  @override
  String get iqamaNumber => 'رقم الإقامة';

  @override
  String get emailAddress => 'عنوان البريد الإلكتروني';

  @override
  String get lastVisited => 'آخر زيارة';

  @override
  String get memberSince => 'عضو منذ';

  @override
  String get settings => 'الإعدادات';

  @override
  String get language => 'اللغة';

  @override
  String get theme => 'المظهر';

  @override
  String get logout => 'تسجيل الخروج';

  @override
  String get logoutConfirm => 'هل أنت متأكد من تسجيل الخروج؟';

  @override
  String get profileUpdated => 'تم تحديث الملف الشخصي بنجاح';

  @override
  String get editProfile => 'تعديل الملف الشخصي';

  @override
  String get saveChanges => 'حفظ التغييرات';

  @override
  String get discardChanges => 'تجاهل التغييرات';

  @override
  String get policiesTitle => 'وثائقي';

  @override
  String get searchPolicies => 'البحث في الوثائق...';

  @override
  String get filterPolicies => 'تصفية';

  @override
  String get allPolicies => 'جميع الوثائق';

  @override
  String get activePolicies => 'نشط';

  @override
  String get expiredPolicies => 'منتهي';

  @override
  String get cancelledPolicies => 'ملغي';

  @override
  String get motorPolicies => 'المركبات';

  @override
  String get travelPolicies => 'السفر';

  @override
  String get medmalPolicies => 'الطبي';

  @override
  String get policyNumber => 'رقم الوثيقة';

  @override
  String get policyType => 'نوع الوثيقة';

  @override
  String get policyStatus => 'الحالة';

  @override
  String get premiumAmount => 'القسط';

  @override
  String get coveragePeriod => 'فترة التغطية';

  @override
  String get vehicleDetails => 'تفاصيل المركبة';

  @override
  String get vehicleMake => 'ماركة المركبة';

  @override
  String get vehicleModel => 'موديل المركبة';

  @override
  String get plateNumber => 'رقم اللوحة';

  @override
  String get chassisNumber => 'رقم الهيكل';

  @override
  String get modelYear => 'سنة الموديل';

  @override
  String get policyDetails => 'تفاصيل الوثيقة';

  @override
  String get downloadPolicy => 'تحميل الوثيقة';

  @override
  String get viewEndorsements => 'عرض التعديلات';

  @override
  String get endorsements => 'الطلبات';

  @override
  String get endorsementType => 'النوع';

  @override
  String get endorsementNumber => 'رقم التعديل';

  @override
  String get endorsementStatus => 'الحالة';

  @override
  String get noPoliciesFound => 'لم يتم العثور على وثائق';

  @override
  String get noPoliciesMessage => 'ليس لديك أي وثائق بعد. اتصل بنا للبدء في التغطية التأمينية.';

  @override
  String get refreshPolicies => 'تحديث';

  @override
  String get policyExpired => 'منتهي';

  @override
  String get policyActive => 'نشط';

  @override
  String get policyCancelled => 'ملغي';

  @override
  String get motorComprehensive => 'التأمين الشامل للمركبات';

  @override
  String get motorThirdParty => 'سيارات الطرف الثالث';

  @override
  String get motorLeasing => 'التأجير الشامل للسيارات';

  @override
  String get schengenVisa => 'شنغن فيزا';

  @override
  String get medmalBasic => 'التغطية الأساسية';

  @override
  String get fromDate => 'من';

  @override
  String get toDate => 'إلى';

  @override
  String get issueDate => 'تاريخ الإصدار';

  @override
  String get grossAmount => 'المبلغ الإجمالي';

  @override
  String get driversCount => 'السائقين';

  @override
  String get vehiclesCount => 'المركبات';

  @override
  String get membersCount => 'الأعضاء';

  @override
  String get clear => 'مسح';

  @override
  String get vehicleInfo => 'معلومات المركبة';

  @override
  String get ownerInfo => 'معلومات المالك';

  @override
  String get coverage => 'التغطية';

  @override
  String get summary => 'الملخص';

  @override
  String get selectMake => 'اختر ماركة المركبة';

  @override
  String get selectModel => 'اختر موديل المركبة';

  @override
  String get manufacturingYear => 'سنة الصنع';

  @override
  String get selectYear => 'اختر السنة';

  @override
  String get bodyType => 'نوع الهيكل';

  @override
  String get selectBodyType => 'اختر نوع الهيكل';

  @override
  String get usageType => 'نوع الاستخدام';

  @override
  String get selectUsageType => 'اختر نوع الاستخدام';

  @override
  String get enterPlateNumber => 'أدخل رقم اللوحة';

  @override
  String get plateNumberRequired => 'رقم اللوحة مطلوب';

  @override
  String get enterChassisNumber => 'أدخل رقم الهيكل';

  @override
  String get coverageSelection => 'اختيار التغطية';

  @override
  String get coverageType => 'نوع التغطية';

  @override
  String get selectCoverageType => 'اختر نوع التغطية';

  @override
  String get deductible => 'الخصم';

  @override
  String get enterDeductible => 'أدخل مبلغ الخصم';

  @override
  String get additionalCoverage => 'تغطية إضافية';

  @override
  String get additionalCoverageDesc => 'أضف حماية إضافية لمركبتك';

  @override
  String get additionalCoverageDetails => 'تفاصيل التغطية الإضافية';

  @override
  String get enterAdditionalDetails => 'أدخل تفاصيل التغطية الإضافية';

  @override
  String get ownerInfoNote => 'معلوماتك مملوءة مسبقاً من ملفك الشخصي. اتصل بالدعم إذا احتجت لتحديث أي تفاصيل.';

  @override
  String get personalInfo => 'المعلومات الشخصية';

  @override
  String get name => 'الاسم';

  @override
  String get identityNo => 'رقم الهوية';

  @override
  String get mobileNo => 'رقم الجوال';

  @override
  String get emailId => 'البريد الإلكتروني';

  @override
  String get submitQuote => 'إرسال العرض';

  @override
  String get previous => 'السابق';

  @override
  String get newPolicy => 'بوليصة جديدة';

  @override
  String get selectPolicyType => 'اختر نوع البوليصة';

  @override
  String get selectPolicyTypeDesc => 'اختر نوع البوليصة التي تريد إنشاءها';

  @override
  String get newInsurance => 'تأمين جديد';

  @override
  String get newInsuranceDesc => 'إنشاء بوليصة تأمين مركبات جديدة';

  @override
  String get transferOwnership => 'نقل الملكية';

  @override
  String get transferOwnershipDesc => 'نقل البوليصة الموجودة إلى مالك جديد';

  @override
  String get transferOfOwnership => 'نقل الملكية';

  @override
  String get comingSoon => 'قريباً';

  @override
  String get transferOwnershipComingSoon => 'ميزة نقل الملكية ستكون متاحة قريباً';

  @override
  String get ok => 'موافق';

  @override
  String get basicInformation => 'المعلومات الأساسية';

  @override
  String get basicInformationDesc => 'يرجى تقديم معلوماتك الأساسية للمتابعة';

  @override
  String get insuranceId => 'رقم التأمين';

  @override
  String get enterInsuranceId => 'أدخل رقم التأمين المكون من 10 أرقام';

  @override
  String get insuranceIdRequired => 'رقم التأمين مطلوب';

  @override
  String get insuranceIdInvalid => 'رقم التأمين يجب أن يكون 10 أرقام';

  @override
  String get dateOfBirthHijri => 'تاريخ الميلاد (هجري)';

  @override
  String get selectDobHijri => 'اختر تاريخ الميلاد بالتقويم الهجري';

  @override
  String get dobHijriRequired => 'تاريخ الميلاد مطلوب';

  @override
  String get serialNumber => 'الرقم التسلسلي';

  @override
  String get enterSerialNumber => 'أدخل رقم تسجيل السيارة';

  @override
  String get serialNumberRequired => 'الرقم التسلسلي مطلوب';

  @override
  String get serialNumberMinLength => 'يجب أن يكون الرقم التسلسلي 4 أحرف على الأقل';

  @override
  String get serialNumberMaxLength => 'يجب أن يكون الرقم التسلسلي 9 أحرف كحد أقصى';

  @override
  String get customId => 'الرقم المخصص';

  @override
  String get enterCustomId => 'أدخل الرقم المخصص (10 أرقام)';

  @override
  String get ownerId => 'رقم المالك';

  @override
  String get enterOwnerId => 'أدخل رقم المالك (10 أرقام)';

  @override
  String get riskDetails => 'تفاصيل المخاطر';

  @override
  String get riskDetailsDesc => 'قدم تفاصيل تقييم المخاطر';

  @override
  String get autoFilledInfo => 'المعلومات المعبأة تلقائياً';

  @override
  String get sumInsuredAmount => 'مبلغ التأمين';

  @override
  String get policyEffectiveDate => 'تاريخ سريان الوثيقة';

  @override
  String get repairType => 'نوع الإصلاح';

  @override
  String get selectRepairType => 'اختر نوع الإصلاح';

  @override
  String get deductibleType => 'نوع الخصم';

  @override
  String get selectDeductibleType => 'اختر نوع الخصم';

  @override
  String get vehicleKeptAtNight => 'مكان إيقاف السيارة ليلاً';

  @override
  String get selectVehicleKeptAtNight => 'اختر مكان إيقاف السيارة';

  @override
  String get yearsSaudiLicense => 'سنوات رخصة القيادة السعودية';

  @override
  String get selectYearsSaudiLicense => 'اختر سنوات الرخصة';

  @override
  String get educationLevel => 'المستوى التعليمي';

  @override
  String get selectEducationLevel => 'اختر المستوى التعليمي';

  @override
  String get profession => 'المهنة';

  @override
  String get selectProfession => 'اختر المهنة';

  @override
  String get maritalStatus => 'الحالة الاجتماعية';

  @override
  String get selectMaritalStatus => 'اختر الحالة الاجتماعية';

  @override
  String get make => 'الماركة';

  @override
  String get model => 'الموديل';

  @override
  String get plateNumberArabic => 'رقم اللوحة (عربي)';

  @override
  String get enterPlateNumberArabic => 'أدخل رقم اللوحة بالعربية';

  @override
  String get vehicleType => 'نوع المركبة';

  @override
  String get selectVehicleType => 'اختر نوع المركبة';

  @override
  String get color => 'اللون';

  @override
  String get selectColor => 'اختر لون المركبة';

  @override
  String get sequenceNumber => 'الرقم التسلسلي';

  @override
  String get enterSequenceNumber => 'أدخل الرقم التسلسلي';

  @override
  String get selectModelYear => 'اختر سنة الموديل';

  @override
  String get driverInformation => 'معلومات السائق';

  @override
  String get selectDob => 'اختر تاريخ الميلاد';

  @override
  String get driverName => 'اسم السائق';

  @override
  String get enterDriverName => 'أدخل اسم السائق';

  @override
  String get licenseExpiryDate => 'تاريخ انتهاء الرخصة';

  @override
  String get selectLicenseExpiry => 'اختر تاريخ انتهاء الرخصة';

  @override
  String get relation => 'العلاقة';

  @override
  String get selectRelation => 'اختر العلاقة';

  @override
  String get additionalDrivers => 'سائقون إضافيون';

  @override
  String get additionalDriversList => 'قائمة السائقين الإضافيين';

  @override
  String get submitQuotation => 'إرسال العرض';

  @override
  String get quoteSubmitted => 'تم إرسال العرض بنجاح!';

  @override
  String get quoteFailed => 'فشل في إرسال العرض';

  @override
  String get loadingDropdowns => 'جاري تحميل خيارات المركبات...';

  @override
  String get noDataAvailable => 'لا توجد بيانات متاحة';

  @override
  String get selectOption => 'اختر خياراً';

  @override
  String get search => 'بحث...';

  @override
  String get editQuote => 'تعديل العرض';

  @override
  String get sumInsured => 'مبلغ التأمين';

  @override
  String get enterSumInsured => 'أدخل مبلغ التأمين';

  @override
  String get selectPolicyEffectiveDate => 'حدد تاريخ سريان الوثيقة';

  @override
  String get endorsementsTitle => 'تعديلات الوثائق';

  @override
  String get endorsementsSubtitle => 'إدارة وتحديث وثائق التأمين الخاصة بك';

  @override
  String get managePolicy => 'إدارة الوثيقة';

  @override
  String get changeGeneralInfo => 'تغيير المعلومات العامة';

  @override
  String get changeGeneralInfoDesc => 'تحديث معلومات الاتصال والعنوان';

  @override
  String get motorCancellation => 'إلغاء وثيقة المركبات';

  @override
  String get motorCancellationDesc => 'إلغاء وثيقة المركبات والطلب استرداد المبلغ';

  @override
  String get medmalCancellation => 'إلغاء وثيقة الطبية';

  @override
  String get medmalCancellationDesc => 'إلغاء وثيقة الأخطاء الطبية';

  @override
  String get updateSequence => 'تحديث الرقم التسلسلي';

  @override
  String get updateSequenceDesc => 'تغيير الرقم التسلسلي للمركبة';

  @override
  String get changeHospitalProfession => 'تغيير المستشفى والمهنة';

  @override
  String get changeHospitalProfessionDesc => 'تحديث تفاصيل المستشفى أو المهنة';

  @override
  String get selectPolicy => 'اختر الوثيقة';

  @override
  String get selectPolicyHint => 'اختر وثيقة للتعديل';

  @override
  String get currentInfo => 'المعلومات الحالية';

  @override
  String get newInfo => 'المعلومات الجديدة';

  @override
  String get reviewChanges => 'مراجعة التغييرات';

  @override
  String get buildingNumber => 'رقم المبنى';

  @override
  String get enterBuildingNumber => 'أدخل رقم المبنى';

  @override
  String get postalCode => 'الرمز البريدي';

  @override
  String get enterPostalCode => 'أدخل الرمز البريدي';

  @override
  String get additionalCode => 'رمز إضافي';

  @override
  String get enterAdditionalCode => 'أدخل الرمز الإضافي';

  @override
  String get unitNumber => 'رقم الوحدة';

  @override
  String get enterUnitNumber => 'أدخل رقم الوحدة';

  @override
  String get districtName => 'اسم الحي';

  @override
  String get enterDistrictName => 'أدخل اسم الحي';

  @override
  String get streetName => 'اسم الشارع';

  @override
  String get enterStreetName => 'أدخل اسم الشارع';

  @override
  String get generalInfoUpdated => 'تم تحديث المعلومات العامة بنجاح';

  @override
  String get generalInfoUpdateFailed => 'فشل تحديث المعلومات العامة';

  @override
  String get cancellationDate => 'تاريخ الإلغاء';

  @override
  String get selectCancellationDate => 'اختر تاريخ الإلغاء';

  @override
  String get cancellationReason => 'سبب الإلغاء';

  @override
  String get selectCancellationReason => 'اختر سبباً';

  @override
  String get ibanNumber => 'رقم IBAN';

  @override
  String get enterIbanNumber => 'أدخل رقم IBAN الخاص بك (SA + 22 رقم)';

  @override
  String get ibanInvalid => 'يجب أن يكون IBAN بالتنسيق SA (SA + 22 رقم)';

  @override
  String get refundCalculation => 'حساب الاسترداد';

  @override
  String get usedDays => 'الأيام المستخدمة';

  @override
  String get remainingDays => 'الأيام المتبقية';

  @override
  String get refundExclVat => 'الاسترداد (بدون ضريبة)';

  @override
  String get vatOnRefund => 'ضريبة على الاسترداد';

  @override
  String get totalRefund => 'إجمالي الاسترداد';

  @override
  String get claimAmount => 'مبلغ المطالبة';

  @override
  String get confirmCancellation => 'تأكيد الإلغاء';

  @override
  String get cancelPolicyConfirm => 'هل أنت متأكد من إلغاء هذه الوثيقة؟';

  @override
  String get cancellationSubmitting => 'جاري تقديم طلب الإلغاء...';

  @override
  String get motorCancelled => 'تم إلغاء وثيقة المركبات بنجاح';

  @override
  String get medmalCancelled => 'تم إلغاء وثيقة الطبية بنجاح';

  @override
  String get cancellationFailed => 'فشل تقديم طلب الإلغاء';

  @override
  String get description => 'الوصف';

  @override
  String get enterDescription => 'أدخل وصف الإلغاء';

  @override
  String get uploadDocument => 'رفع المستند';

  @override
  String get documentUploaded => 'تم رفع المستند بنجاح';

  @override
  String get documentUploadFailed => 'فشل رفع المستند';

  @override
  String get chooseFile => 'اختر ملف';

  @override
  String get fileTypes => 'PDF, PNG, JPG (الحد الأقصى 5 ميجا)';

  @override
  String get entereSequenceNumber => 'أدخل الرقم التسلسلي (4-9 أحرف)';

  @override
  String get sequenceNumberUpdated => 'تم تحديث الرقم التسلسلي بنجاح';

  @override
  String get sequenceNumberFailed => 'فشل تحديث الرقم التسلسلي';

  @override
  String get hospitalUpdated => 'تم تحديث المستشفى والمهنة بنجاح';

  @override
  String get hospitalUpdateFailed => 'فشل تحديث المستشفى والمهنة';

  @override
  String get selectHospital => 'اختر المستشفى';

  @override
  String get endorsementSubmitted => 'تم تقديم طلب التعديل بنجاح';

  @override
  String get endorsementCreated => 'تم إنشاء طلب التعديل الخاص بك';

  @override
  String get viewProgress => 'عرض التقدم';

  @override
  String get noPoliciesForEndorsement => 'لم يتم العثور على وثائق مؤهلة';

  @override
  String get noPoliciesMessageEndorsement => 'تحتاج إلى وثيقة نشطة واحدة على الأقل لإنشاء تعديل';

  @override
  String get contactSupport => 'اتصل بالدعم';

  @override
  String get maximumEndorsementsReached => 'لقد وصلت إلى الحد الأقصى لعدد التعديلات لهذه الوثيقة';

  @override
  String get policyNotFound => 'الوثيقة غير موجودة أو لم تعد نشطة';

  @override
  String get invalidFileType => 'نوع الملف غير صالح. يرجى رفع ملفات PDF أو PNG أو JPG فقط';

  @override
  String get fileTooLarge => 'الملف كبير جداً. الحجم الأقصى هو 5 ميجا';

  @override
  String get dateOverflow => 'تاريخ غير صالح. يرجى اختيار تاريخ صالح';

  @override
  String get ibanRequired => 'رقم IBAN مطلوب للإلغاء';

  @override
  String get descriptionRequired => 'الوصف مطلوب';

  @override
  String get addressUpdateRequired => 'يجب تحديث حقل عنوان واحد على الأقل';

  @override
  String get contactUpdateRequired => 'يجب تحديث حقل اتصال واحد على الأقل';

  @override
  String get negativeRefundWarning => 'انتهت هذه الوثيقة. قد يتم تحصيل رسوم للتغطية المتبقية';

  @override
  String get confirmNegativeRefund => 'أفهم وأوافق على دفع أي رسوم مستحقة';

  @override
  String get policyFromDate => 'تاريخ بداية الوثيقة';

  @override
  String get policyToDate => 'تاريخ نهاية الوثيقة';

  @override
  String get policyDetailsLabel => 'تفاصيل الوثيقة';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get dateOfBirthPolicy => 'تاريخ الميلاد';

  @override
  String get nationality => 'الجنسية';

  @override
  String get gender => 'الجنس';

  @override
  String get myQuotes => 'عروضي';

  @override
  String get quotationNumber => 'رقم العرض';

  @override
  String get noQuotesFound => 'لم يتم العثور على عروض';

  @override
  String get noQuotesMessage => 'ليس لديك أي عروض أسعار بعد. أنشئ عرض أسعار تأمين جديد للبدء.';

  @override
  String get quotationDetails => 'تفاصيل العرض';

  @override
  String get quoteNotFound => 'العرض غير موجود';

  @override
  String get created => 'تاريخ الإنشاء';

  @override
  String get cancelled => 'ملغي';

  @override
  String get active => 'نشط';

  @override
  String get cancelQuotation => 'إلغاء العرض';

  @override
  String get cancelQuotationConfirm => 'هل أنت متأكد من إلغاء هذا العرض؟';

  @override
  String get quotationCancelled => 'تم إلغاء العرض بنجاح';

  @override
  String get viewQuotes => 'عرض العروض';
}
