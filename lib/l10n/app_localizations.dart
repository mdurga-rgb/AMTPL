import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en')
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'AMTPL'**
  String get appTitle;

  /// No description provided for @selectLanguage.
  ///
  /// In en, this message translates to:
  /// **'Select Language'**
  String get selectLanguage;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @identityNumber.
  ///
  /// In en, this message translates to:
  /// **'Identity Number'**
  String get identityNumber;

  /// No description provided for @identityNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your 10-digit identity number'**
  String get identityNumberHint;

  /// No description provided for @identityNumberError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 10-digit identity number'**
  String get identityNumberError;

  /// No description provided for @identityNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Identity number must start with 1, 2, 3, or 7'**
  String get identityNumberInvalid;

  /// No description provided for @dateOfBirth.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirth;

  /// No description provided for @dateOfBirthHint.
  ///
  /// In en, this message translates to:
  /// **'Select month and year'**
  String get dateOfBirthHint;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get emailHint;

  /// No description provided for @emailError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get emailError;

  /// No description provided for @mobileNumber.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNumber;

  /// No description provided for @mobileNumberHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 9-digit mobile number'**
  String get mobileNumberHint;

  /// No description provided for @mobileNumberError.
  ///
  /// In en, this message translates to:
  /// **'Mobile number must be 9 digits starting with 5'**
  String get mobileNumberError;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @verifyOTP.
  ///
  /// In en, this message translates to:
  /// **'Verify OTP'**
  String get verifyOTP;

  /// No description provided for @otpSent.
  ///
  /// In en, this message translates to:
  /// **'OTP has been sent to your mobile number'**
  String get otpSent;

  /// No description provided for @otpExpiresIn.
  ///
  /// In en, this message translates to:
  /// **'OTP expires in'**
  String get otpExpiresIn;

  /// No description provided for @youCanResendOtp.
  ///
  /// In en, this message translates to:
  /// **'You can resend the OTP now'**
  String get youCanResendOtp;

  /// No description provided for @otpHint.
  ///
  /// In en, this message translates to:
  /// **'Enter 4-digit OTP'**
  String get otpHint;

  /// No description provided for @otpError.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid 4-digit OTP'**
  String get otpError;

  /// No description provided for @resendOTP.
  ///
  /// In en, this message translates to:
  /// **'Resend OTP'**
  String get resendOTP;

  /// No description provided for @userNotFound.
  ///
  /// In en, this message translates to:
  /// **'User ID not found'**
  String get userNotFound;

  /// No description provided for @userNotFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'User ID not found. Please register.'**
  String get userNotFoundMessage;

  /// No description provided for @registerPrompt.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? Register here'**
  String get registerPrompt;

  /// No description provided for @loginPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Login here'**
  String get loginPrompt;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @claim.
  ///
  /// In en, this message translates to:
  /// **'Claim'**
  String get claim;

  /// No description provided for @policies.
  ///
  /// In en, this message translates to:
  /// **'Policies'**
  String get policies;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @motorInsurance.
  ///
  /// In en, this message translates to:
  /// **'Motor Insurance'**
  String get motorInsurance;

  /// No description provided for @welcomeMessage.
  ///
  /// In en, this message translates to:
  /// **'Welcome to your insurance dashboard'**
  String get welcomeMessage;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get success;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @optional.
  ///
  /// In en, this message translates to:
  /// **'Optional'**
  String get optional;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// No description provided for @personalInformation.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInformation;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration Number'**
  String get registrationNumber;

  /// No description provided for @iqamaNumber.
  ///
  /// In en, this message translates to:
  /// **'Iqama Number'**
  String get iqamaNumber;

  /// No description provided for @emailAddress.
  ///
  /// In en, this message translates to:
  /// **'Email Address'**
  String get emailAddress;

  /// No description provided for @lastVisited.
  ///
  /// In en, this message translates to:
  /// **'Last Visited'**
  String get lastVisited;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member Since'**
  String get memberSince;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @logoutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get logoutConfirm;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get profileUpdated;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get editProfile;

  /// No description provided for @saveChanges.
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get saveChanges;

  /// No description provided for @discardChanges.
  ///
  /// In en, this message translates to:
  /// **'Discard Changes'**
  String get discardChanges;

  /// No description provided for @policiesTitle.
  ///
  /// In en, this message translates to:
  /// **'My Policies'**
  String get policiesTitle;

  /// No description provided for @searchPolicies.
  ///
  /// In en, this message translates to:
  /// **'Search policies...'**
  String get searchPolicies;

  /// No description provided for @filterPolicies.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filterPolicies;

  /// No description provided for @allPolicies.
  ///
  /// In en, this message translates to:
  /// **'All Policies'**
  String get allPolicies;

  /// No description provided for @activePolicies.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activePolicies;

  /// No description provided for @expiredPolicies.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expiredPolicies;

  /// No description provided for @cancelledPolicies.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelledPolicies;

  /// No description provided for @motorPolicies.
  ///
  /// In en, this message translates to:
  /// **'Motor'**
  String get motorPolicies;

  /// No description provided for @travelPolicies.
  ///
  /// In en, this message translates to:
  /// **'Travel'**
  String get travelPolicies;

  /// No description provided for @medmalPolicies.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get medmalPolicies;

  /// No description provided for @policyNumber.
  ///
  /// In en, this message translates to:
  /// **'Policy Number'**
  String get policyNumber;

  /// No description provided for @policyType.
  ///
  /// In en, this message translates to:
  /// **'Policy Type'**
  String get policyType;

  /// No description provided for @policyStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get policyStatus;

  /// No description provided for @premiumAmount.
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get premiumAmount;

  /// No description provided for @coveragePeriod.
  ///
  /// In en, this message translates to:
  /// **'Coverage Period'**
  String get coveragePeriod;

  /// No description provided for @vehicleDetails.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Details'**
  String get vehicleDetails;

  /// No description provided for @vehicleMake.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Make'**
  String get vehicleMake;

  /// No description provided for @vehicleModel.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Model'**
  String get vehicleModel;

  /// No description provided for @plateNumber.
  ///
  /// In en, this message translates to:
  /// **'Plate Number'**
  String get plateNumber;

  /// No description provided for @chassisNumber.
  ///
  /// In en, this message translates to:
  /// **'Chassis Number'**
  String get chassisNumber;

  /// No description provided for @modelYear.
  ///
  /// In en, this message translates to:
  /// **'Model Year'**
  String get modelYear;

  /// No description provided for @policyDetails.
  ///
  /// In en, this message translates to:
  /// **'Policy Details'**
  String get policyDetails;

  /// No description provided for @downloadPolicy.
  ///
  /// In en, this message translates to:
  /// **'Download Policy'**
  String get downloadPolicy;

  /// No description provided for @viewEndorsements.
  ///
  /// In en, this message translates to:
  /// **'View Endorsements'**
  String get viewEndorsements;

  /// No description provided for @endorsements.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get endorsements;

  /// No description provided for @endorsementType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get endorsementType;

  /// No description provided for @endorsementNumber.
  ///
  /// In en, this message translates to:
  /// **'Endorsement Number'**
  String get endorsementNumber;

  /// No description provided for @endorsementStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get endorsementStatus;

  /// No description provided for @noPoliciesFound.
  ///
  /// In en, this message translates to:
  /// **'No policies found'**
  String get noPoliciesFound;

  /// No description provided for @noPoliciesMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any policies yet. Contact us to get started with insurance coverage.'**
  String get noPoliciesMessage;

  /// No description provided for @refreshPolicies.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshPolicies;

  /// No description provided for @policyExpired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get policyExpired;

  /// No description provided for @policyActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get policyActive;

  /// No description provided for @policyCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get policyCancelled;

  /// No description provided for @motorComprehensive.
  ///
  /// In en, this message translates to:
  /// **'Motor Comprehensive'**
  String get motorComprehensive;

  /// No description provided for @motorThirdParty.
  ///
  /// In en, this message translates to:
  /// **'Motor Third Party'**
  String get motorThirdParty;

  /// No description provided for @motorLeasing.
  ///
  /// In en, this message translates to:
  /// **'Motor Leasing'**
  String get motorLeasing;

  /// No description provided for @schengenVisa.
  ///
  /// In en, this message translates to:
  /// **'Schengen Visa'**
  String get schengenVisa;

  /// No description provided for @medmalBasic.
  ///
  /// In en, this message translates to:
  /// **'Medical Basic'**
  String get medmalBasic;

  /// No description provided for @fromDate.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get fromDate;

  /// No description provided for @toDate.
  ///
  /// In en, this message translates to:
  /// **'To'**
  String get toDate;

  /// No description provided for @issueDate.
  ///
  /// In en, this message translates to:
  /// **'Issue Date'**
  String get issueDate;

  /// No description provided for @grossAmount.
  ///
  /// In en, this message translates to:
  /// **'Gross Amount'**
  String get grossAmount;

  /// No description provided for @driversCount.
  ///
  /// In en, this message translates to:
  /// **'Drivers'**
  String get driversCount;

  /// No description provided for @vehiclesCount.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get vehiclesCount;

  /// No description provided for @membersCount.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get membersCount;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @vehicleInfo.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Information'**
  String get vehicleInfo;

  /// No description provided for @ownerInfo.
  ///
  /// In en, this message translates to:
  /// **'Owner Information'**
  String get ownerInfo;

  /// No description provided for @coverage.
  ///
  /// In en, this message translates to:
  /// **'Coverage'**
  String get coverage;

  /// No description provided for @summary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get summary;

  /// No description provided for @selectMake.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle make'**
  String get selectMake;

  /// No description provided for @selectModel.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle model'**
  String get selectModel;

  /// No description provided for @manufacturingYear.
  ///
  /// In en, this message translates to:
  /// **'Manufacturing Year'**
  String get manufacturingYear;

  /// No description provided for @selectYear.
  ///
  /// In en, this message translates to:
  /// **'Select Year'**
  String get selectYear;

  /// No description provided for @bodyType.
  ///
  /// In en, this message translates to:
  /// **'Body Type'**
  String get bodyType;

  /// No description provided for @selectBodyType.
  ///
  /// In en, this message translates to:
  /// **'Select Body Type'**
  String get selectBodyType;

  /// No description provided for @usageType.
  ///
  /// In en, this message translates to:
  /// **'Usage Type'**
  String get usageType;

  /// No description provided for @selectUsageType.
  ///
  /// In en, this message translates to:
  /// **'Select Usage Type'**
  String get selectUsageType;

  /// No description provided for @enterPlateNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter plate number'**
  String get enterPlateNumber;

  /// No description provided for @plateNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Plate number is required'**
  String get plateNumberRequired;

  /// No description provided for @enterChassisNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter chassis number'**
  String get enterChassisNumber;

  /// No description provided for @coverageSelection.
  ///
  /// In en, this message translates to:
  /// **'Coverage Selection'**
  String get coverageSelection;

  /// No description provided for @coverageType.
  ///
  /// In en, this message translates to:
  /// **'Coverage Type'**
  String get coverageType;

  /// No description provided for @selectCoverageType.
  ///
  /// In en, this message translates to:
  /// **'Select Coverage Type'**
  String get selectCoverageType;

  /// No description provided for @deductible.
  ///
  /// In en, this message translates to:
  /// **'Deductible'**
  String get deductible;

  /// No description provided for @enterDeductible.
  ///
  /// In en, this message translates to:
  /// **'Enter deductible amount'**
  String get enterDeductible;

  /// No description provided for @additionalCoverage.
  ///
  /// In en, this message translates to:
  /// **'Additional Coverage'**
  String get additionalCoverage;

  /// No description provided for @additionalCoverageDesc.
  ///
  /// In en, this message translates to:
  /// **'Add extra protection for your vehicle'**
  String get additionalCoverageDesc;

  /// No description provided for @additionalCoverageDetails.
  ///
  /// In en, this message translates to:
  /// **'Additional Coverage Details'**
  String get additionalCoverageDetails;

  /// No description provided for @enterAdditionalDetails.
  ///
  /// In en, this message translates to:
  /// **'Enter additional coverage details'**
  String get enterAdditionalDetails;

  /// No description provided for @ownerInfoNote.
  ///
  /// In en, this message translates to:
  /// **'Your information is pre-filled from your profile. Contact support if any details need to be updated.'**
  String get ownerInfoNote;

  /// No description provided for @personalInfo.
  ///
  /// In en, this message translates to:
  /// **'Personal Information'**
  String get personalInfo;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @identityNo.
  ///
  /// In en, this message translates to:
  /// **'Identity Number'**
  String get identityNo;

  /// No description provided for @mobileNo.
  ///
  /// In en, this message translates to:
  /// **'Mobile Number'**
  String get mobileNo;

  /// No description provided for @emailId.
  ///
  /// In en, this message translates to:
  /// **'Email ID'**
  String get emailId;

  /// No description provided for @submitQuote.
  ///
  /// In en, this message translates to:
  /// **'Submit Quote'**
  String get submitQuote;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @newPolicy.
  ///
  /// In en, this message translates to:
  /// **'New Policy'**
  String get newPolicy;

  /// No description provided for @selectPolicyType.
  ///
  /// In en, this message translates to:
  /// **'Select Policy Type'**
  String get selectPolicyType;

  /// No description provided for @selectPolicyTypeDesc.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of policy you want to create'**
  String get selectPolicyTypeDesc;

  /// No description provided for @newInsurance.
  ///
  /// In en, this message translates to:
  /// **'New Insurance'**
  String get newInsurance;

  /// No description provided for @newInsuranceDesc.
  ///
  /// In en, this message translates to:
  /// **'Create a new motor insurance policy'**
  String get newInsuranceDesc;

  /// No description provided for @transferOwnership.
  ///
  /// In en, this message translates to:
  /// **'Transfer of Ownership'**
  String get transferOwnership;

  /// No description provided for @transferOwnershipDesc.
  ///
  /// In en, this message translates to:
  /// **'Transfer existing policy to new owner'**
  String get transferOwnershipDesc;

  /// No description provided for @transferOfOwnership.
  ///
  /// In en, this message translates to:
  /// **'Transfer of Ownership'**
  String get transferOfOwnership;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming Soon'**
  String get comingSoon;

  /// No description provided for @transferOwnershipComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Transfer of Ownership feature will be available soon'**
  String get transferOwnershipComingSoon;

  /// No description provided for @ok.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ok;

  /// No description provided for @basicInformation.
  ///
  /// In en, this message translates to:
  /// **'Basic Information'**
  String get basicInformation;

  /// No description provided for @basicInformationDesc.
  ///
  /// In en, this message translates to:
  /// **'Please provide your basic information to proceed'**
  String get basicInformationDesc;

  /// No description provided for @insuranceId.
  ///
  /// In en, this message translates to:
  /// **'Insurance ID'**
  String get insuranceId;

  /// No description provided for @enterInsuranceId.
  ///
  /// In en, this message translates to:
  /// **'Enter 10-digit insurance ID'**
  String get enterInsuranceId;

  /// No description provided for @insuranceIdRequired.
  ///
  /// In en, this message translates to:
  /// **'Insurance ID is required'**
  String get insuranceIdRequired;

  /// No description provided for @insuranceIdInvalid.
  ///
  /// In en, this message translates to:
  /// **'Insurance ID must be 10 digits'**
  String get insuranceIdInvalid;

  /// No description provided for @dateOfBirthHijri.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth (Hijri)'**
  String get dateOfBirthHijri;

  /// No description provided for @selectDobHijri.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth in Hijri calendar'**
  String get selectDobHijri;

  /// No description provided for @dobHijriRequired.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth is required'**
  String get dobHijriRequired;

  /// No description provided for @serialNumber.
  ///
  /// In en, this message translates to:
  /// **'Serial Number'**
  String get serialNumber;

  /// No description provided for @enterSerialNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter car registration number'**
  String get enterSerialNumber;

  /// No description provided for @serialNumberRequired.
  ///
  /// In en, this message translates to:
  /// **'Serial Number is required'**
  String get serialNumberRequired;

  /// No description provided for @serialNumberMinLength.
  ///
  /// In en, this message translates to:
  /// **'Serial number must be at least 4 characters'**
  String get serialNumberMinLength;

  /// No description provided for @serialNumberMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Serial number must be maximum 9 characters'**
  String get serialNumberMaxLength;

  /// No description provided for @customId.
  ///
  /// In en, this message translates to:
  /// **'Custom ID'**
  String get customId;

  /// No description provided for @enterCustomId.
  ///
  /// In en, this message translates to:
  /// **'Enter custom ID (10 digits)'**
  String get enterCustomId;

  /// No description provided for @ownerId.
  ///
  /// In en, this message translates to:
  /// **'Owner ID'**
  String get ownerId;

  /// No description provided for @enterOwnerId.
  ///
  /// In en, this message translates to:
  /// **'Enter owner ID (10 digits)'**
  String get enterOwnerId;

  /// No description provided for @riskDetails.
  ///
  /// In en, this message translates to:
  /// **'Risk Details'**
  String get riskDetails;

  /// No description provided for @riskDetailsDesc.
  ///
  /// In en, this message translates to:
  /// **'Provide risk assessment details'**
  String get riskDetailsDesc;

  /// No description provided for @autoFilledInfo.
  ///
  /// In en, this message translates to:
  /// **'Auto-filled Information'**
  String get autoFilledInfo;

  /// No description provided for @sumInsuredAmount.
  ///
  /// In en, this message translates to:
  /// **'Sum Insured Amount'**
  String get sumInsuredAmount;

  /// No description provided for @policyEffectiveDate.
  ///
  /// In en, this message translates to:
  /// **'Policy Effective Date'**
  String get policyEffectiveDate;

  /// No description provided for @repairType.
  ///
  /// In en, this message translates to:
  /// **'Repair Type'**
  String get repairType;

  /// No description provided for @selectRepairType.
  ///
  /// In en, this message translates to:
  /// **'Select repair type'**
  String get selectRepairType;

  /// No description provided for @deductibleType.
  ///
  /// In en, this message translates to:
  /// **'Deductible Type'**
  String get deductibleType;

  /// No description provided for @selectDeductibleType.
  ///
  /// In en, this message translates to:
  /// **'Select deductible type'**
  String get selectDeductibleType;

  /// No description provided for @vehicleKeptAtNight.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Kept At Night'**
  String get vehicleKeptAtNight;

  /// No description provided for @selectVehicleKeptAtNight.
  ///
  /// In en, this message translates to:
  /// **'Select where vehicle is kept'**
  String get selectVehicleKeptAtNight;

  /// No description provided for @yearsSaudiLicense.
  ///
  /// In en, this message translates to:
  /// **'Years Saudi License Held'**
  String get yearsSaudiLicense;

  /// No description provided for @selectYearsSaudiLicense.
  ///
  /// In en, this message translates to:
  /// **'Select years of license'**
  String get selectYearsSaudiLicense;

  /// No description provided for @educationLevel.
  ///
  /// In en, this message translates to:
  /// **'Education Level'**
  String get educationLevel;

  /// No description provided for @selectEducationLevel.
  ///
  /// In en, this message translates to:
  /// **'Select education level'**
  String get selectEducationLevel;

  /// No description provided for @profession.
  ///
  /// In en, this message translates to:
  /// **'Profession'**
  String get profession;

  /// No description provided for @selectProfession.
  ///
  /// In en, this message translates to:
  /// **'Select Profession'**
  String get selectProfession;

  /// No description provided for @maritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Marital Status'**
  String get maritalStatus;

  /// No description provided for @selectMaritalStatus.
  ///
  /// In en, this message translates to:
  /// **'Select marital status'**
  String get selectMaritalStatus;

  /// No description provided for @make.
  ///
  /// In en, this message translates to:
  /// **'Make'**
  String get make;

  /// No description provided for @model.
  ///
  /// In en, this message translates to:
  /// **'Model'**
  String get model;

  /// No description provided for @plateNumberArabic.
  ///
  /// In en, this message translates to:
  /// **'Plate Number (Arabic)'**
  String get plateNumberArabic;

  /// No description provided for @enterPlateNumberArabic.
  ///
  /// In en, this message translates to:
  /// **'Enter plate number in Arabic'**
  String get enterPlateNumberArabic;

  /// No description provided for @vehicleType.
  ///
  /// In en, this message translates to:
  /// **'Vehicle Type'**
  String get vehicleType;

  /// No description provided for @selectVehicleType.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle type'**
  String get selectVehicleType;

  /// No description provided for @color.
  ///
  /// In en, this message translates to:
  /// **'Color'**
  String get color;

  /// No description provided for @selectColor.
  ///
  /// In en, this message translates to:
  /// **'Select vehicle color'**
  String get selectColor;

  /// No description provided for @sequenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Sequence Number'**
  String get sequenceNumber;

  /// No description provided for @enterSequenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter sequence number'**
  String get enterSequenceNumber;

  /// No description provided for @selectModelYear.
  ///
  /// In en, this message translates to:
  /// **'Select model year'**
  String get selectModelYear;

  /// No description provided for @driverInformation.
  ///
  /// In en, this message translates to:
  /// **'Driver Information'**
  String get driverInformation;

  /// No description provided for @selectDob.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get selectDob;

  /// No description provided for @driverName.
  ///
  /// In en, this message translates to:
  /// **'Driver Name'**
  String get driverName;

  /// No description provided for @enterDriverName.
  ///
  /// In en, this message translates to:
  /// **'Enter driver name'**
  String get enterDriverName;

  /// No description provided for @licenseExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'License Expiry Date'**
  String get licenseExpiryDate;

  /// No description provided for @selectLicenseExpiry.
  ///
  /// In en, this message translates to:
  /// **'Select license expiry date'**
  String get selectLicenseExpiry;

  /// No description provided for @relation.
  ///
  /// In en, this message translates to:
  /// **'Relation'**
  String get relation;

  /// No description provided for @selectRelation.
  ///
  /// In en, this message translates to:
  /// **'Select relation'**
  String get selectRelation;

  /// No description provided for @additionalDrivers.
  ///
  /// In en, this message translates to:
  /// **'Additional Drivers'**
  String get additionalDrivers;

  /// No description provided for @additionalDriversList.
  ///
  /// In en, this message translates to:
  /// **'Additional Drivers List'**
  String get additionalDriversList;

  /// No description provided for @submitQuotation.
  ///
  /// In en, this message translates to:
  /// **'Submit Quotation'**
  String get submitQuotation;

  /// No description provided for @quoteSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Quote submitted successfully!'**
  String get quoteSubmitted;

  /// No description provided for @quoteFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit quote'**
  String get quoteFailed;

  /// No description provided for @loadingDropdowns.
  ///
  /// In en, this message translates to:
  /// **'Loading vehicle options...'**
  String get loadingDropdowns;

  /// No description provided for @noDataAvailable.
  ///
  /// In en, this message translates to:
  /// **'No data available'**
  String get noDataAvailable;

  /// No description provided for @selectOption.
  ///
  /// In en, this message translates to:
  /// **'Select an option'**
  String get selectOption;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search;

  /// No description provided for @editQuote.
  ///
  /// In en, this message translates to:
  /// **'Edit Quote'**
  String get editQuote;

  /// No description provided for @sumInsured.
  ///
  /// In en, this message translates to:
  /// **'Sum Insured'**
  String get sumInsured;

  /// No description provided for @enterSumInsured.
  ///
  /// In en, this message translates to:
  /// **'Enter sum insured amount'**
  String get enterSumInsured;

  /// No description provided for @selectPolicyEffectiveDate.
  ///
  /// In en, this message translates to:
  /// **'Select policy effective date'**
  String get selectPolicyEffectiveDate;

  /// No description provided for @endorsementsTitle.
  ///
  /// In en, this message translates to:
  /// **'Policy Endorsements'**
  String get endorsementsTitle;

  /// No description provided for @endorsementsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Manage and update your insurance policies'**
  String get endorsementsSubtitle;

  /// No description provided for @managePolicy.
  ///
  /// In en, this message translates to:
  /// **'Manage Policy'**
  String get managePolicy;

  /// No description provided for @changeGeneralInfo.
  ///
  /// In en, this message translates to:
  /// **'Change General Info'**
  String get changeGeneralInfo;

  /// No description provided for @changeGeneralInfoDesc.
  ///
  /// In en, this message translates to:
  /// **'Update your contact and address details'**
  String get changeGeneralInfoDesc;

  /// No description provided for @motorCancellation.
  ///
  /// In en, this message translates to:
  /// **'Motor Cancellation'**
  String get motorCancellation;

  /// No description provided for @motorCancellationDesc.
  ///
  /// In en, this message translates to:
  /// **'Cancel your motor policy and request refund'**
  String get motorCancellationDesc;

  /// No description provided for @medmalCancellation.
  ///
  /// In en, this message translates to:
  /// **'Medmal Cancellation'**
  String get medmalCancellation;

  /// No description provided for @medmalCancellationDesc.
  ///
  /// In en, this message translates to:
  /// **'Cancel your medical malpractice policy'**
  String get medmalCancellationDesc;

  /// No description provided for @updateSequence.
  ///
  /// In en, this message translates to:
  /// **'Update Sequence Number'**
  String get updateSequence;

  /// No description provided for @updateSequenceDesc.
  ///
  /// In en, this message translates to:
  /// **'Change vehicle sequence number'**
  String get updateSequenceDesc;

  /// No description provided for @changeHospitalProfession.
  ///
  /// In en, this message translates to:
  /// **'Change Hospital & Profession'**
  String get changeHospitalProfession;

  /// No description provided for @changeHospitalProfessionDesc.
  ///
  /// In en, this message translates to:
  /// **'Update your hospital or profession details'**
  String get changeHospitalProfessionDesc;

  /// No description provided for @selectPolicy.
  ///
  /// In en, this message translates to:
  /// **'Select Policy'**
  String get selectPolicy;

  /// No description provided for @selectPolicyHint.
  ///
  /// In en, this message translates to:
  /// **'Choose a policy to modify'**
  String get selectPolicyHint;

  /// No description provided for @currentInfo.
  ///
  /// In en, this message translates to:
  /// **'Current Information'**
  String get currentInfo;

  /// No description provided for @newInfo.
  ///
  /// In en, this message translates to:
  /// **'New Information'**
  String get newInfo;

  /// No description provided for @reviewChanges.
  ///
  /// In en, this message translates to:
  /// **'Review Your Changes'**
  String get reviewChanges;

  /// No description provided for @buildingNumber.
  ///
  /// In en, this message translates to:
  /// **'Building Number'**
  String get buildingNumber;

  /// No description provided for @enterBuildingNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter building number'**
  String get enterBuildingNumber;

  /// No description provided for @postalCode.
  ///
  /// In en, this message translates to:
  /// **'Postal Code'**
  String get postalCode;

  /// No description provided for @enterPostalCode.
  ///
  /// In en, this message translates to:
  /// **'Enter postal code'**
  String get enterPostalCode;

  /// No description provided for @additionalCode.
  ///
  /// In en, this message translates to:
  /// **'Additional Code'**
  String get additionalCode;

  /// No description provided for @enterAdditionalCode.
  ///
  /// In en, this message translates to:
  /// **'Enter additional code'**
  String get enterAdditionalCode;

  /// No description provided for @unitNumber.
  ///
  /// In en, this message translates to:
  /// **'Unit Number'**
  String get unitNumber;

  /// No description provided for @enterUnitNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter unit number'**
  String get enterUnitNumber;

  /// No description provided for @districtName.
  ///
  /// In en, this message translates to:
  /// **'District Name'**
  String get districtName;

  /// No description provided for @enterDistrictName.
  ///
  /// In en, this message translates to:
  /// **'Enter district name'**
  String get enterDistrictName;

  /// No description provided for @streetName.
  ///
  /// In en, this message translates to:
  /// **'Street Name'**
  String get streetName;

  /// No description provided for @enterStreetName.
  ///
  /// In en, this message translates to:
  /// **'Enter street name'**
  String get enterStreetName;

  /// No description provided for @generalInfoUpdated.
  ///
  /// In en, this message translates to:
  /// **'General information updated successfully'**
  String get generalInfoUpdated;

  /// No description provided for @generalInfoUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update general information'**
  String get generalInfoUpdateFailed;

  /// No description provided for @cancellationDate.
  ///
  /// In en, this message translates to:
  /// **'Cancellation Date'**
  String get cancellationDate;

  /// No description provided for @selectCancellationDate.
  ///
  /// In en, this message translates to:
  /// **'Select cancellation date'**
  String get selectCancellationDate;

  /// No description provided for @cancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Cancellation Reason'**
  String get cancellationReason;

  /// No description provided for @selectCancellationReason.
  ///
  /// In en, this message translates to:
  /// **'Select a reason'**
  String get selectCancellationReason;

  /// No description provided for @ibanNumber.
  ///
  /// In en, this message translates to:
  /// **'IBAN Number'**
  String get ibanNumber;

  /// No description provided for @enterIbanNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter your IBAN (SA + 22 digits)'**
  String get enterIbanNumber;

  /// No description provided for @ibanInvalid.
  ///
  /// In en, this message translates to:
  /// **'IBAN must be in SA format (SA + 22 digits)'**
  String get ibanInvalid;

  /// No description provided for @refundCalculation.
  ///
  /// In en, this message translates to:
  /// **'Refund Calculation'**
  String get refundCalculation;

  /// No description provided for @usedDays.
  ///
  /// In en, this message translates to:
  /// **'Days Used'**
  String get usedDays;

  /// No description provided for @remainingDays.
  ///
  /// In en, this message translates to:
  /// **'Remaining Days'**
  String get remainingDays;

  /// No description provided for @refundExclVat.
  ///
  /// In en, this message translates to:
  /// **'Refund (Excl. VAT)'**
  String get refundExclVat;

  /// No description provided for @vatOnRefund.
  ///
  /// In en, this message translates to:
  /// **'VAT on Refund'**
  String get vatOnRefund;

  /// No description provided for @totalRefund.
  ///
  /// In en, this message translates to:
  /// **'Total Refund'**
  String get totalRefund;

  /// No description provided for @claimAmount.
  ///
  /// In en, this message translates to:
  /// **'Claims Amount'**
  String get claimAmount;

  /// No description provided for @confirmCancellation.
  ///
  /// In en, this message translates to:
  /// **'Confirm Cancellation'**
  String get confirmCancellation;

  /// No description provided for @cancelPolicyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this policy?'**
  String get cancelPolicyConfirm;

  /// No description provided for @cancellationSubmitting.
  ///
  /// In en, this message translates to:
  /// **'Submitting cancellation request...'**
  String get cancellationSubmitting;

  /// No description provided for @motorCancelled.
  ///
  /// In en, this message translates to:
  /// **'Motor policy cancelled successfully'**
  String get motorCancelled;

  /// No description provided for @medmalCancelled.
  ///
  /// In en, this message translates to:
  /// **'Medmal policy cancelled successfully'**
  String get medmalCancelled;

  /// No description provided for @cancellationFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to submit cancellation request'**
  String get cancellationFailed;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @enterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter cancellation description'**
  String get enterDescription;

  /// No description provided for @uploadDocument.
  ///
  /// In en, this message translates to:
  /// **'Upload Document'**
  String get uploadDocument;

  /// No description provided for @documentUploaded.
  ///
  /// In en, this message translates to:
  /// **'Document uploaded successfully'**
  String get documentUploaded;

  /// No description provided for @documentUploadFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to upload document'**
  String get documentUploadFailed;

  /// No description provided for @chooseFile.
  ///
  /// In en, this message translates to:
  /// **'Choose File'**
  String get chooseFile;

  /// No description provided for @fileTypes.
  ///
  /// In en, this message translates to:
  /// **'PDF, PNG, JPG (Max 5MB)'**
  String get fileTypes;

  /// No description provided for @entereSequenceNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter sequence number (4-9 characters)'**
  String get entereSequenceNumber;

  /// No description provided for @sequenceNumberUpdated.
  ///
  /// In en, this message translates to:
  /// **'Sequence number updated successfully'**
  String get sequenceNumberUpdated;

  /// No description provided for @sequenceNumberFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update sequence number'**
  String get sequenceNumberFailed;

  /// No description provided for @hospitalUpdated.
  ///
  /// In en, this message translates to:
  /// **'Hospital and profession updated successfully'**
  String get hospitalUpdated;

  /// No description provided for @hospitalUpdateFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to update hospital and profession'**
  String get hospitalUpdateFailed;

  /// No description provided for @selectHospital.
  ///
  /// In en, this message translates to:
  /// **'Select Hospital'**
  String get selectHospital;

  /// No description provided for @endorsementSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Endorsement submitted successfully'**
  String get endorsementSubmitted;

  /// No description provided for @endorsementCreated.
  ///
  /// In en, this message translates to:
  /// **'Your endorsement request has been created'**
  String get endorsementCreated;

  /// No description provided for @viewProgress.
  ///
  /// In en, this message translates to:
  /// **'View Progress'**
  String get viewProgress;

  /// No description provided for @noPoliciesForEndorsement.
  ///
  /// In en, this message translates to:
  /// **'No eligible policies found'**
  String get noPoliciesForEndorsement;

  /// No description provided for @noPoliciesMessageEndorsement.
  ///
  /// In en, this message translates to:
  /// **'You need at least one active policy to create an endorsement'**
  String get noPoliciesMessageEndorsement;

  /// No description provided for @contactSupport.
  ///
  /// In en, this message translates to:
  /// **'Contact Support'**
  String get contactSupport;

  /// No description provided for @maximumEndorsementsReached.
  ///
  /// In en, this message translates to:
  /// **'You have reached the maximum number of endorsements for this policy'**
  String get maximumEndorsementsReached;

  /// No description provided for @policyNotFound.
  ///
  /// In en, this message translates to:
  /// **'Policy not found or no longer active'**
  String get policyNotFound;

  /// No description provided for @invalidFileType.
  ///
  /// In en, this message translates to:
  /// **'Invalid file type. Please upload PDF, PNG, or JPG files only'**
  String get invalidFileType;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'File is too large. Maximum size is 5MB'**
  String get fileTooLarge;

  /// No description provided for @dateOverflow.
  ///
  /// In en, this message translates to:
  /// **'Invalid date selected. Please choose a valid date'**
  String get dateOverflow;

  /// No description provided for @ibanRequired.
  ///
  /// In en, this message translates to:
  /// **'IBAN number is required for cancellations'**
  String get ibanRequired;

  /// No description provided for @descriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Description is required'**
  String get descriptionRequired;

  /// No description provided for @addressUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one address field must be updated'**
  String get addressUpdateRequired;

  /// No description provided for @contactUpdateRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one contact field must be updated'**
  String get contactUpdateRequired;

  /// No description provided for @negativeRefundWarning.
  ///
  /// In en, this message translates to:
  /// **'This policy has expired. You may be charged for remaining coverage'**
  String get negativeRefundWarning;

  /// No description provided for @confirmNegativeRefund.
  ///
  /// In en, this message translates to:
  /// **'I understand and agree to pay any outstanding charges'**
  String get confirmNegativeRefund;

  /// No description provided for @policyFromDate.
  ///
  /// In en, this message translates to:
  /// **'Policy From Date'**
  String get policyFromDate;

  /// No description provided for @policyToDate.
  ///
  /// In en, this message translates to:
  /// **'Policy To Date'**
  String get policyToDate;

  /// No description provided for @policyDetailsLabel.
  ///
  /// In en, this message translates to:
  /// **'Policy Details'**
  String get policyDetailsLabel;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @dateOfBirthPolicy.
  ///
  /// In en, this message translates to:
  /// **'Date of Birth'**
  String get dateOfBirthPolicy;

  /// No description provided for @nationality.
  ///
  /// In en, this message translates to:
  /// **'Nationality'**
  String get nationality;

  /// No description provided for @gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get gender;

  /// No description provided for @myQuotes.
  ///
  /// In en, this message translates to:
  /// **'My Quotes'**
  String get myQuotes;

  /// No description provided for @quotationNumber.
  ///
  /// In en, this message translates to:
  /// **'Quotation Number'**
  String get quotationNumber;

  /// No description provided for @noQuotesFound.
  ///
  /// In en, this message translates to:
  /// **'No quotes found'**
  String get noQuotesFound;

  /// No description provided for @noQuotesMessage.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any quotations yet. Create a new insurance quote to get started.'**
  String get noQuotesMessage;

  /// No description provided for @quotationDetails.
  ///
  /// In en, this message translates to:
  /// **'Quotation Details'**
  String get quotationDetails;

  /// No description provided for @quoteNotFound.
  ///
  /// In en, this message translates to:
  /// **'Quotation not found'**
  String get quoteNotFound;

  /// No description provided for @created.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get created;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @cancelQuotation.
  ///
  /// In en, this message translates to:
  /// **'Cancel Quotation'**
  String get cancelQuotation;

  /// No description provided for @cancelQuotationConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to cancel this quotation?'**
  String get cancelQuotationConfirm;

  /// No description provided for @quotationCancelled.
  ///
  /// In en, this message translates to:
  /// **'Quotation cancelled successfully'**
  String get quotationCancelled;

  /// No description provided for @viewQuotes.
  ///
  /// In en, this message translates to:
  /// **'View Quotes'**
  String get viewQuotes;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar': return AppLocalizationsAr();
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
