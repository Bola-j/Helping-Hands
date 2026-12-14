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
/// import 'generated/app_localizations.dart';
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
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @switchLanguage.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get switchLanguage;

  /// No description provided for @phaseBadge.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 & 2 · Beneficiary'**
  String get phaseBadge;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Helping Hands'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'A calm, private place to submit and follow your assistance requests,\nso approved charities can coordinate support for you.'**
  String get welcomeSubtitle;

  /// No description provided for @chooseLanguage.
  ///
  /// In en, this message translates to:
  /// **'Choose app language'**
  String get chooseLanguage;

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

  /// No description provided for @scopeNotice.
  ///
  /// In en, this message translates to:
  /// **'The app records your request and its updates only. It does not collect money or\nguarantee approval. Support is coordinated outside the app by approved charities.'**
  String get scopeNotice;

  /// No description provided for @createBeneficiaryAccount.
  ///
  /// In en, this message translates to:
  /// **'Create beneficiary account'**
  String get createBeneficiaryAccount;

  /// No description provided for @signInExistingAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in to an existing account'**
  String get signInExistingAccount;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @registrationIntro.
  ///
  /// In en, this message translates to:
  /// **'Create your beneficiary profile. You will sign in separately after registration.'**
  String get registrationIntro;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get fullName;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @contactDetailsOptional.
  ///
  /// In en, this message translates to:
  /// **'Contact details (optional)'**
  String get contactDetailsOptional;

  /// No description provided for @contactDetailsHint.
  ///
  /// In en, this message translates to:
  /// **'Optional contact information for your profile'**
  String get contactDetailsHint;

  /// No description provided for @profileFor.
  ///
  /// In en, this message translates to:
  /// **'Who will this beneficiary profile represent?'**
  String get profileFor;

  /// No description provided for @forMe.
  ///
  /// In en, this message translates to:
  /// **'Me'**
  String get forMe;

  /// No description provided for @forFamily.
  ///
  /// In en, this message translates to:
  /// **'My family'**
  String get forFamily;

  /// No description provided for @profileForRequired.
  ///
  /// In en, this message translates to:
  /// **'Choose who the profile represents.'**
  String get profileForRequired;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name.'**
  String get nameRequired;

  /// No description provided for @nameTooLong.
  ///
  /// In en, this message translates to:
  /// **'Name must be 200 characters or fewer.'**
  String get nameTooLong;

  /// No description provided for @emailRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address.'**
  String get emailRequired;

  /// No description provided for @emailInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get emailInvalid;

  /// No description provided for @passwordRequirements.
  ///
  /// In en, this message translates to:
  /// **'Use at least 12 characters with uppercase, lowercase, a number, and a symbol.'**
  String get passwordRequirements;

  /// No description provided for @contactDetailsTooLong.
  ///
  /// In en, this message translates to:
  /// **'Contact details must be 500 characters or fewer.'**
  String get contactDetailsTooLong;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? Sign in'**
  String get alreadyHaveAccount;

  /// No description provided for @continueToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Continue to sign in'**
  String get continueToSignIn;

  /// No description provided for @registrationSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your account has been created'**
  String get registrationSuccess;

  /// No description provided for @registrationNextStep.
  ///
  /// In en, this message translates to:
  /// **'Your account is ready. Continue to sign in with your email and password.'**
  String get registrationNextStep;

  /// No description provided for @beneficiaryReference.
  ///
  /// In en, this message translates to:
  /// **'Beneficiary reference: {reference}'**
  String beneficiaryReference(Object reference);

  /// No description provided for @registrationDuplicateEmail.
  ///
  /// In en, this message translates to:
  /// **'This email is already registered. Try signing in instead.'**
  String get registrationDuplicateEmail;

  /// No description provided for @registrationInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'We could not accept these details. Check the form and try again.'**
  String get registrationInvalidRequest;

  /// No description provided for @registrationApiUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Registration is temporarily unavailable. Check your connection and try again.'**
  String get registrationApiUnavailable;

  /// No description provided for @registrationUnexpected.
  ///
  /// In en, this message translates to:
  /// **'We could not complete registration. Please try again.'**
  String get registrationUnexpected;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'This screen will be implemented in a later issue.'**
  String get comingSoon;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invalidEmail;

  /// No description provided for @signInInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Email or password is incorrect. Check your details and try again.'**
  String get signInInvalidCredentials;

  /// No description provided for @signInExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in again to continue.'**
  String get signInExpired;

  /// No description provided for @signInDenied.
  ///
  /// In en, this message translates to:
  /// **'This account cannot access the beneficiary app.'**
  String get signInDenied;

  /// No description provided for @signInUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not reach Helping Hands. Check your connection and try again.'**
  String get signInUnavailable;

  /// No description provided for @signInInvalidRequest.
  ///
  /// In en, this message translates to:
  /// **'We could not process this sign-in. Please try again.'**
  String get signInInvalidRequest;

  /// No description provided for @signInUnexpected.
  ///
  /// In en, this message translates to:
  /// **'We could not sign you in. Please try again.'**
  String get signInUnexpected;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @signOutFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm sign out with the service. Please try again.'**
  String get signOutFailed;

  /// No description provided for @signedOut.
  ///
  /// In en, this message translates to:
  /// **'You are signed out.'**
  String get signedOut;

  /// No description provided for @backToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Go to sign in'**
  String get backToSignIn;

  /// No description provided for @passwordRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your password.'**
  String get passwordRequired;

  /// No description provided for @signInTitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInTitle;

  /// No description provided for @signInSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the email and password you used to create your account.'**
  String get signInSubtitle;

  /// No description provided for @phaseSignIn.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 · Sign in'**
  String get phaseSignIn;

  /// No description provided for @phaseSessionExpired.
  ///
  /// In en, this message translates to:
  /// **'Session expired · Phases 1 & 2'**
  String get phaseSessionExpired;

  /// No description provided for @noBeneficiaryAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have a beneficiary account?'**
  String get noBeneficiaryAccount;

  /// No description provided for @sessionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'You’ve been signed out to protect your account'**
  String get sessionExpiredTitle;

  /// No description provided for @sessionExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Your session ended due to inactivity or you signed out. Your submitted requests remain saved. Sign in again to continue.'**
  String get sessionExpiredBody;

  /// No description provided for @sessionExpiredPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Your personal information and request details stay hidden until you sign in again.'**
  String get sessionExpiredPrivacy;

  /// No description provided for @signInAgain.
  ///
  /// In en, this message translates to:
  /// **'Sign in again'**
  String get signInAgain;

  /// No description provided for @returnWelcome.
  ///
  /// In en, this message translates to:
  /// **'Return to welcome and language'**
  String get returnWelcome;

  /// No description provided for @profileTitle.
  ///
  /// In en, this message translates to:
  /// **'Account & settings'**
  String get profileTitle;

  /// No description provided for @profileSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 & 2 · Language and sign out'**
  String get profileSubtitle;

  /// No description provided for @englishLtr.
  ///
  /// In en, this message translates to:
  /// **'English (LTR)'**
  String get englishLtr;

  /// No description provided for @arabicRtl.
  ///
  /// In en, this message translates to:
  /// **'العربية (RTL)'**
  String get arabicRtl;

  /// No description provided for @homeNavigation.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeNavigation;

  /// No description provided for @requestsNavigation.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get requestsNavigation;

  /// No description provided for @accountNavigation.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get accountNavigation;

  /// No description provided for @beneficiaryGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get beneficiaryGreeting;

  /// No description provided for @homeNewRequestLabel.
  ///
  /// In en, this message translates to:
  /// **'New request'**
  String get homeNewRequestLabel;

  /// No description provided for @homeQuestion.
  ///
  /// In en, this message translates to:
  /// **'Do you need to submit a request today?'**
  String get homeQuestion;

  /// No description provided for @homeQuestionBody.
  ///
  /// In en, this message translates to:
  /// **'Choose the type of support that best matches your current need. You can review the details before submitting.'**
  String get homeQuestionBody;

  /// No description provided for @singleNeedRequest.
  ///
  /// In en, this message translates to:
  /// **'Request one need (Phase 1)'**
  String get singleNeedRequest;

  /// No description provided for @multipleNeedsRequest.
  ///
  /// In en, this message translates to:
  /// **'Request multiple needs (Phase 2)'**
  String get multipleNeedsRequest;

  /// No description provided for @requestsTitle.
  ///
  /// In en, this message translates to:
  /// **'My requests'**
  String get requestsTitle;

  /// No description provided for @requestsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your submitted requests only'**
  String get requestsSubtitle;

  /// No description provided for @viewAllRequests.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAllRequests;

  /// No description provided for @requestMetadata.
  ///
  /// In en, this message translates to:
  /// **'Phase {phase} · {count} need(s) · {date}'**
  String requestMetadata(Object count, Object date, Object phase);

  /// No description provided for @requestStatusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get requestStatusSubmitted;

  /// No description provided for @requestStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get requestStatusOpen;

  /// No description provided for @requestStatusInReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get requestStatusInReview;

  /// No description provided for @requestStatusClarification.
  ///
  /// In en, this message translates to:
  /// **'Clarification requested'**
  String get requestStatusClarification;

  /// No description provided for @requestStatusAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get requestStatusAccepted;

  /// No description provided for @requestStatusRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get requestStatusRejected;

  /// No description provided for @requestStatusFullyAccepted.
  ///
  /// In en, this message translates to:
  /// **'All needs accepted'**
  String get requestStatusFullyAccepted;

  /// No description provided for @requestStatusPartiallyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Partially accepted'**
  String get requestStatusPartiallyAccepted;

  /// No description provided for @requestStatusFullyRejected.
  ///
  /// In en, this message translates to:
  /// **'All needs rejected'**
  String get requestStatusFullyRejected;

  /// No description provided for @requestStatusCompleted.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get requestStatusCompleted;

  /// No description provided for @requestStatusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String requestStatusUnknown(Object status);

  /// No description provided for @requestEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No requests yet'**
  String get requestEmptyTitle;

  /// No description provided for @requestEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Requests you submit will appear here.'**
  String get requestEmptyBody;

  /// No description provided for @requestEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Go to Home to start a request'**
  String get requestEmptyAction;

  /// No description provided for @requestLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading your requests…'**
  String get requestLoading;

  /// No description provided for @requestUnavailableTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests are temporarily unavailable'**
  String get requestUnavailableTitle;

  /// No description provided for @requestUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t reach Helping Hands. Your requests have not been removed. Try again.'**
  String get requestUnavailableBody;

  /// No description provided for @requestDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Requests are unavailable for this account'**
  String get requestDeniedTitle;

  /// No description provided for @requestDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'This account is not authorized to view beneficiary requests.'**
  String get requestDeniedBody;

  /// No description provided for @requestExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired'**
  String get requestExpiredTitle;

  /// No description provided for @requestExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to view your requests.'**
  String get requestExpiredBody;

  /// No description provided for @requestUnexpectedTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t load your requests'**
  String get requestUnexpectedTitle;

  /// No description provided for @requestUnexpectedBody.
  ///
  /// In en, this message translates to:
  /// **'Please try again.'**
  String get requestUnexpectedBody;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get tryAgain;

  /// No description provided for @loadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more'**
  String get loadMore;

  /// No description provided for @requestPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Your requests are private and visible only to you and authorized project participants. Support is coordinated outside the app.'**
  String get requestPrivacyNote;

  /// No description provided for @supportSingleNeedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Request submission is not available in this build yet.'**
  String get supportSingleNeedUnavailable;

  /// No description provided for @phaseSingleNeed.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 · One need'**
  String get phaseSingleNeed;

  /// No description provided for @phaseConfirmRequest.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 · Confirmations'**
  String get phaseConfirmRequest;

  /// No description provided for @phaseSubmittingRequest.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 · Submission'**
  String get phaseSubmittingRequest;

  /// No description provided for @phaseReceipt.
  ///
  /// In en, this message translates to:
  /// **'Phase 1 · Received'**
  String get phaseReceipt;

  /// No description provided for @singleNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Describe the support you need'**
  String get singleNeedTitle;

  /// No description provided for @singleNeedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Share only the information needed to understand your request. The service does not guarantee approval or delivery.'**
  String get singleNeedSubtitle;

  /// No description provided for @singleNeedDescriptionLabel.
  ///
  /// In en, this message translates to:
  /// **'Request description'**
  String get singleNeedDescriptionLabel;

  /// No description provided for @singleNeedDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Describe the assistance you need'**
  String get singleNeedDescriptionHint;

  /// No description provided for @singleNeedDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Describe the assistance you need before continuing.'**
  String get singleNeedDescriptionRequired;

  /// No description provided for @singleNeedDescriptionTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the description within 4,000 characters.'**
  String get singleNeedDescriptionTooLong;

  /// No description provided for @singleNeedPrivacyNote.
  ///
  /// In en, this message translates to:
  /// **'Avoid including unnecessary sensitive information.'**
  String get singleNeedPrivacyNote;

  /// No description provided for @continueToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Continue to review'**
  String get continueToConfirm;

  /// No description provided for @cancelRequest.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelRequest;

  /// No description provided for @confirmRequestTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm authority and information sharing'**
  String get confirmRequestTitle;

  /// No description provided for @confirmRequestSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Review these confirmations before submitting your request.'**
  String get confirmRequestSubtitle;

  /// No description provided for @authorityConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'I confirm I am authorized to submit this request'**
  String get authorityConfirmationTitle;

  /// No description provided for @authorityConfirmationBody.
  ///
  /// In en, this message translates to:
  /// **'I am providing this request for myself or a person I am authorized to represent.'**
  String get authorityConfirmationBody;

  /// No description provided for @sharingConfirmationTitle.
  ///
  /// In en, this message translates to:
  /// **'I agree to necessary sharing with participating charities'**
  String get sharingConfirmationTitle;

  /// No description provided for @sharingConfirmationBody.
  ///
  /// In en, this message translates to:
  /// **'Only the information needed to coordinate a response may be shared with authorized participants.'**
  String get sharingConfirmationBody;

  /// No description provided for @confirmationRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm both statements to submit.'**
  String get confirmationRequired;

  /// No description provided for @submitRequestNow.
  ///
  /// In en, this message translates to:
  /// **'Submit request'**
  String get submitRequestNow;

  /// No description provided for @submissionInProgress.
  ///
  /// In en, this message translates to:
  /// **'Submitting your request…'**
  String get submissionInProgress;

  /// No description provided for @submissionWaitNote.
  ///
  /// In en, this message translates to:
  /// **'Please wait while the service records your request.'**
  String get submissionWaitNote;

  /// No description provided for @submissionCheckSuccess.
  ///
  /// In en, this message translates to:
  /// **'Check connection'**
  String get submissionCheckSuccess;

  /// No description provided for @submissionUnknownTitle.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm the submission'**
  String get submissionUnknownTitle;

  /// No description provided for @submissionUnknownBody.
  ///
  /// In en, this message translates to:
  /// **'The service may have received your request. Check My requests before trying again to avoid creating a duplicate.'**
  String get submissionUnknownBody;

  /// No description provided for @submissionFailedTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request wasn\'t confirmed'**
  String get submissionFailedTitle;

  /// No description provided for @submissionInvalidBody.
  ///
  /// In en, this message translates to:
  /// **'The service could not accept the request details. Review them and try again.'**
  String get submissionInvalidBody;

  /// No description provided for @submissionDeniedBody.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to submit this request.'**
  String get submissionDeniedBody;

  /// No description provided for @submissionProfileBody.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t identify one beneficiary profile for this account. No request was confirmed.'**
  String get submissionProfileBody;

  /// No description provided for @submissionConflictBody.
  ///
  /// In en, this message translates to:
  /// **'The service reported a conflict. Check My requests before submitting again.'**
  String get submissionConflictBody;

  /// No description provided for @submissionUnavailableBody.
  ///
  /// In en, this message translates to:
  /// **'The service is unavailable. We cannot confirm whether the request was recorded.'**
  String get submissionUnavailableBody;

  /// No description provided for @submissionUnexpectedBody.
  ///
  /// In en, this message translates to:
  /// **'We could not confirm the request. Check My requests before trying again.'**
  String get submissionUnexpectedBody;

  /// No description provided for @submissionSuccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Your request was submitted'**
  String get submissionSuccessTitle;

  /// No description provided for @submissionSuccessSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Keep this reference to follow the request status.'**
  String get submissionSuccessSubtitle;

  /// No description provided for @requestReferenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get requestReferenceLabel;

  /// No description provided for @requestCurrentStatusLabel.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get requestCurrentStatusLabel;

  /// No description provided for @submissionReviewNote.
  ///
  /// In en, this message translates to:
  /// **'Participating charities review requests according to their priorities and capacity. A review is not proof of aid delivery.'**
  String get submissionReviewNote;

  /// No description provided for @viewMyRequests.
  ///
  /// In en, this message translates to:
  /// **'Go to My requests'**
  String get viewMyRequests;

  /// No description provided for @backToHome.
  ///
  /// In en, this message translates to:
  /// **'Return to Home'**
  String get backToHome;

  /// No description provided for @submissionTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Review and submit again'**
  String get submissionTryAgain;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get statusSubmitted;

  /// No description provided for @statusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get statusOpen;

  /// No description provided for @statusInReview.
  ///
  /// In en, this message translates to:
  /// **'Under review'**
  String get statusInReview;

  /// No description provided for @statusUnknown.
  ///
  /// In en, this message translates to:
  /// **'Status: {status}'**
  String statusUnknown(Object status);

  /// No description provided for @noProfileForAccount.
  ///
  /// In en, this message translates to:
  /// **'No single matching beneficiary profile was found.'**
  String get noProfileForAccount;

  /// No description provided for @multiNeedPhase.
  ///
  /// In en, this message translates to:
  /// **'Phase 2 · Multiple needs'**
  String get multiNeedPhase;

  /// No description provided for @multiNeedTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose needs from the current catalog'**
  String get multiNeedTitle;

  /// No description provided for @multiNeedSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose distinct standards. The catalog may change before you submit.'**
  String get multiNeedSubtitle;

  /// No description provided for @multiNeedCatalog.
  ///
  /// In en, this message translates to:
  /// **'Catalog'**
  String get multiNeedCatalog;

  /// No description provided for @multiNeedQuantities.
  ///
  /// In en, this message translates to:
  /// **'Quantities'**
  String get multiNeedQuantities;

  /// No description provided for @multiNeedReview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get multiNeedReview;

  /// No description provided for @multiNeedSelected.
  ///
  /// In en, this message translates to:
  /// **'Selected needs'**
  String get multiNeedSelected;

  /// No description provided for @multiNeedQuantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get multiNeedQuantity;

  /// No description provided for @multiNeedDescription.
  ///
  /// In en, this message translates to:
  /// **'Request description'**
  String get multiNeedDescription;

  /// No description provided for @multiNeedDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Share only what is needed to understand your request'**
  String get multiNeedDescriptionHint;

  /// No description provided for @multiNeedDescriptionRequired.
  ///
  /// In en, this message translates to:
  /// **'Add a short description before continuing.'**
  String get multiNeedDescriptionRequired;

  /// No description provided for @multiNeedAdd.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get multiNeedAdd;

  /// No description provided for @multiNeedRemove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get multiNeedRemove;

  /// No description provided for @multiNeedContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get multiNeedContinue;

  /// No description provided for @multiNeedNoSelection.
  ///
  /// In en, this message translates to:
  /// **'Select at least one catalog standard.'**
  String get multiNeedNoSelection;

  /// No description provided for @multiNeedInvalidLine.
  ///
  /// In en, this message translates to:
  /// **'Enter a positive quantity with up to three decimal places for each need.'**
  String get multiNeedInvalidLine;

  /// No description provided for @multiNeedLimit.
  ///
  /// In en, this message translates to:
  /// **'You can select up to 50 distinct needs.'**
  String get multiNeedLimit;

  /// No description provided for @multiNeedCatalogEmpty.
  ///
  /// In en, this message translates to:
  /// **'There are no current catalog choices available.'**
  String get multiNeedCatalogEmpty;

  /// No description provided for @multiNeedCatalogUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The current catalog is unavailable.'**
  String get multiNeedCatalogUnavailable;

  /// No description provided for @multiNeedCatalogStale.
  ///
  /// In en, this message translates to:
  /// **'A selected standard is no longer current. Refresh and choose its current version; your quantities are retained.'**
  String get multiNeedCatalogStale;

  /// No description provided for @multiNeedRefreshCatalog.
  ///
  /// In en, this message translates to:
  /// **'Refresh catalog'**
  String get multiNeedRefreshCatalog;

  /// No description provided for @multiNeedConfirmAuthority.
  ///
  /// In en, this message translates to:
  /// **'I confirm I am authorized to submit this request for myself or my family.'**
  String get multiNeedConfirmAuthority;

  /// No description provided for @multiNeedConfirmSharing.
  ///
  /// In en, this message translates to:
  /// **'I agree to share necessary request details with participating charities.'**
  String get multiNeedConfirmSharing;

  /// No description provided for @multiNeedSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit request now'**
  String get multiNeedSubmit;

  /// No description provided for @multiNeedConfirmationsRequired.
  ///
  /// In en, this message translates to:
  /// **'Confirm both statements before submitting.'**
  String get multiNeedConfirmationsRequired;

  /// No description provided for @multiNeedProgress.
  ///
  /// In en, this message translates to:
  /// **'Submitting your request…'**
  String get multiNeedProgress;

  /// No description provided for @multiNeedWait.
  ///
  /// In en, this message translates to:
  /// **'Please wait while the service records your request.'**
  String get multiNeedWait;

  /// No description provided for @multiNeedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Your request was submitted'**
  String get multiNeedSuccess;

  /// No description provided for @multiNeedReference.
  ///
  /// In en, this message translates to:
  /// **'Reference number'**
  String get multiNeedReference;

  /// No description provided for @multiNeedStatus.
  ///
  /// In en, this message translates to:
  /// **'Current status'**
  String get multiNeedStatus;

  /// No description provided for @multiNeedOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm the result. The request may have been recorded. Check My requests before trying again; this app will not resubmit automatically.'**
  String get multiNeedOutcomeUnknown;

  /// No description provided for @multiNeedFailure.
  ///
  /// In en, this message translates to:
  /// **'The request was not confirmed. Your selections remain available for review.'**
  String get multiNeedFailure;

  /// No description provided for @multiNeedDenied.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to submit this request.'**
  String get multiNeedDenied;

  /// No description provided for @multiNeedProfileMissing.
  ///
  /// In en, this message translates to:
  /// **'We could not identify your beneficiary profile.'**
  String get multiNeedProfileMissing;

  /// No description provided for @multiNeedUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The service is unavailable. Check My requests before resubmitting.'**
  String get multiNeedUnavailable;

  /// No description provided for @multiNeedGoRequests.
  ///
  /// In en, this message translates to:
  /// **'Check My requests'**
  String get multiNeedGoRequests;

  /// No description provided for @multiNeedTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get multiNeedTryAgain;

  /// No description provided for @requestDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Request details'**
  String get requestDetailsTitle;

  /// No description provided for @requestDetailsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Progress and updates for your request'**
  String get requestDetailsSubtitle;

  /// No description provided for @requestProgressOverview.
  ///
  /// In en, this message translates to:
  /// **'Request status'**
  String get requestProgressOverview;

  /// No description provided for @requestProgressNeedsTitle.
  ///
  /// In en, this message translates to:
  /// **'Progress by need'**
  String get requestProgressNeedsTitle;

  /// No description provided for @requestProgressRequired.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get requestProgressRequired;

  /// No description provided for @requestProgressAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get requestProgressAssigned;

  /// No description provided for @requestProgressAccepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted quantity'**
  String get requestProgressAccepted;

  /// No description provided for @requestProgressReported.
  ///
  /// In en, this message translates to:
  /// **'Participant-reported quantity'**
  String get requestProgressReported;

  /// No description provided for @requestProgressRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get requestProgressRemaining;

  /// No description provided for @requestProgressNoAssignments.
  ///
  /// In en, this message translates to:
  /// **'No portions have been assigned yet.'**
  String get requestProgressNoAssignments;

  /// No description provided for @requestProgressHistoryButton.
  ///
  /// In en, this message translates to:
  /// **'View request history'**
  String get requestProgressHistoryButton;

  /// No description provided for @requestProgressRefresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh status'**
  String get requestProgressRefresh;

  /// No description provided for @requestProgressStale.
  ///
  /// In en, this message translates to:
  /// **'Showing the last loaded status'**
  String get requestProgressStale;

  /// No description provided for @requestProgressStaleBody.
  ///
  /// In en, this message translates to:
  /// **'The latest update could not be loaded. Refresh before acting on this information.'**
  String get requestProgressStaleBody;

  /// No description provided for @requestProgressUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Request details are temporarily unavailable.'**
  String get requestProgressUnavailable;

  /// No description provided for @requestProgressNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This request is not available to this account or no longer exists.'**
  String get requestProgressNotAvailable;

  /// No description provided for @requestProgressDenied.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to view this request.'**
  String get requestProgressDenied;

  /// No description provided for @requestProgressExpired.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Sign in to view this request again.'**
  String get requestProgressExpired;

  /// No description provided for @requestProgressUnexpected.
  ///
  /// In en, this message translates to:
  /// **'We could not load this request. Try again.'**
  String get requestProgressUnexpected;

  /// No description provided for @requestProgressParticipantReport.
  ///
  /// In en, this message translates to:
  /// **'Participant report'**
  String get requestProgressParticipantReport;

  /// No description provided for @requestProgressReportDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'A report or review is a recorded update; it does not independently prove assistance was delivered.'**
  String get requestProgressReportDisclaimer;

  /// No description provided for @requestProgressUnresolved.
  ///
  /// In en, this message translates to:
  /// **'Some of this need remains unresolved. Assistance is arranged outside the platform; check here for later recorded updates.'**
  String get requestProgressUnresolved;

  /// No description provided for @requestHistoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Request history'**
  String get requestHistoryTitle;

  /// No description provided for @requestHistorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Recorded updates for {reference}'**
  String requestHistorySubtitle(Object reference);

  /// No description provided for @requestHistoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No history updates are available for this request yet.'**
  String get requestHistoryEmpty;

  /// No description provided for @requestHistoryDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'This timeline shows updates available to your account. A participant report or review is not proof that assistance was delivered.'**
  String get requestHistoryDisclaimer;

  /// No description provided for @requestHistoryRequest.
  ///
  /// In en, this message translates to:
  /// **'Request'**
  String get requestHistoryRequest;

  /// No description provided for @requestHistoryNeed.
  ///
  /// In en, this message translates to:
  /// **'Need'**
  String get requestHistoryNeed;

  /// No description provided for @requestHistoryReferral.
  ///
  /// In en, this message translates to:
  /// **'Assigned portion'**
  String get requestHistoryReferral;

  /// No description provided for @requestHistoryUpdate.
  ///
  /// In en, this message translates to:
  /// **'Recorded update'**
  String get requestHistoryUpdate;

  /// No description provided for @requestHistorySubmitted.
  ///
  /// In en, this message translates to:
  /// **'Request submitted'**
  String get requestHistorySubmitted;

  /// No description provided for @requestHistoryRequestAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request accepted after review'**
  String get requestHistoryRequestAccepted;

  /// No description provided for @requestHistoryRequestRejected.
  ///
  /// In en, this message translates to:
  /// **'Request rejected after review'**
  String get requestHistoryRequestRejected;

  /// No description provided for @requestHistoryRequestUpdated.
  ///
  /// In en, this message translates to:
  /// **'Request details updated'**
  String get requestHistoryRequestUpdated;

  /// No description provided for @requestHistoryAssigned.
  ///
  /// In en, this message translates to:
  /// **'A portion was assigned'**
  String get requestHistoryAssigned;

  /// No description provided for @requestHistorySplitAllocated.
  ///
  /// In en, this message translates to:
  /// **'Assigned portions updated'**
  String get requestHistorySplitAllocated;

  /// No description provided for @requestHistoryClarification.
  ///
  /// In en, this message translates to:
  /// **'Clarification requested'**
  String get requestHistoryClarification;

  /// No description provided for @requestHistoryClarificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Clarification response submitted'**
  String get requestHistoryClarificationSubmitted;

  /// No description provided for @requestHistoryAccepted.
  ///
  /// In en, this message translates to:
  /// **'Need accepted after review'**
  String get requestHistoryAccepted;

  /// No description provided for @requestHistoryRejected.
  ///
  /// In en, this message translates to:
  /// **'Need rejected after review'**
  String get requestHistoryRejected;

  /// No description provided for @requestHistoryPartiallyAccepted.
  ///
  /// In en, this message translates to:
  /// **'Request partially accepted'**
  String get requestHistoryPartiallyAccepted;

  /// No description provided for @requestHistoryFullyAccepted.
  ///
  /// In en, this message translates to:
  /// **'All needs accepted'**
  String get requestHistoryFullyAccepted;

  /// No description provided for @requestHistoryFullyRejected.
  ///
  /// In en, this message translates to:
  /// **'All needs rejected'**
  String get requestHistoryFullyRejected;

  /// No description provided for @requestHistoryClosed.
  ///
  /// In en, this message translates to:
  /// **'Request closed'**
  String get requestHistoryClosed;

  /// No description provided for @requestClarificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Clarification needed'**
  String get requestClarificationTitle;

  /// No description provided for @requestClarificationBody.
  ///
  /// In en, this message translates to:
  /// **'Review the requested clarification and provide the missing information.'**
  String get requestClarificationBody;

  /// No description provided for @requestClarificationReason.
  ///
  /// In en, this message translates to:
  /// **'Requested information'**
  String get requestClarificationReason;

  /// No description provided for @requestClarificationRespond.
  ///
  /// In en, this message translates to:
  /// **'Respond to clarification'**
  String get requestClarificationRespond;

  /// No description provided for @requestClarificationUpdateRequest.
  ///
  /// In en, this message translates to:
  /// **'Update request description'**
  String get requestClarificationUpdateRequest;

  /// No description provided for @requestClarificationExplain.
  ///
  /// In en, this message translates to:
  /// **'Your response'**
  String get requestClarificationExplain;

  /// No description provided for @requestClarificationDescriptionHint.
  ///
  /// In en, this message translates to:
  /// **'Update the request description with the requested information'**
  String get requestClarificationDescriptionHint;

  /// No description provided for @requestClarificationSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send response'**
  String get requestClarificationSubmit;

  /// No description provided for @requestClarificationCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get requestClarificationCancel;

  /// No description provided for @requestClarificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your clarification response was recorded.'**
  String get requestClarificationSubmitted;

  /// No description provided for @requestClarificationFailureTitle.
  ///
  /// In en, this message translates to:
  /// **'The clarification response needs attention'**
  String get requestClarificationFailureTitle;

  /// No description provided for @requestClarificationStale.
  ///
  /// In en, this message translates to:
  /// **'This request changed. Refresh its status before responding again.'**
  String get requestClarificationStale;

  /// No description provided for @requestClarificationInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter the requested information before sending.'**
  String get requestClarificationInvalid;

  /// No description provided for @requestClarificationOutcomeUnknown.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t confirm whether the response was recorded. Refresh the request status before sending again.'**
  String get requestClarificationOutcomeUnknown;

  /// No description provided for @requestClarificationUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The response could not be confirmed. Refresh the request before trying again.'**
  String get requestClarificationUnavailable;

  /// No description provided for @requestClarificationDenied.
  ///
  /// In en, this message translates to:
  /// **'This account is not allowed to respond to this request.'**
  String get requestClarificationDenied;

  /// No description provided for @requestClarificationUnexpected.
  ///
  /// In en, this message translates to:
  /// **'The response could not be completed. Refresh the request and try again.'**
  String get requestClarificationUnexpected;

  /// No description provided for @requestHistoryTimeUnknown.
  ///
  /// In en, this message translates to:
  /// **'Time unavailable'**
  String get requestHistoryTimeUnknown;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
