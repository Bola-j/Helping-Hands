// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get switchLanguage => 'العربية';

  @override
  String get phaseBadge => 'Phase 1 & 2 · Beneficiary';

  @override
  String get welcomeTitle => 'Welcome to Helping Hands';

  @override
  String get welcomeSubtitle =>
      'A calm, private place to submit and follow your assistance requests,\nso approved charities can coordinate support for you.';

  @override
  String get chooseLanguage => 'Choose app language';

  @override
  String get english => 'English';

  @override
  String get arabic => 'العربية';

  @override
  String get scopeNotice =>
      'The app records your request and its updates only. It does not collect money or\nguarantee approval. Support is coordinated outside the app by approved charities.';

  @override
  String get createBeneficiaryAccount => 'Create beneficiary account';

  @override
  String get signInExistingAccount => 'Sign in to an existing account';

  @override
  String get createAccount => 'Create account';

  @override
  String get signIn => 'Sign in';

  @override
  String get back => 'Back';

  @override
  String get registrationIntro =>
      'Create your beneficiary profile. You will sign in separately after registration.';

  @override
  String get fullName => 'Full name';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get contactDetailsOptional => 'Contact details (optional)';

  @override
  String get contactDetailsHint =>
      'Optional contact information for your profile';

  @override
  String get profileFor => 'Who will this beneficiary profile represent?';

  @override
  String get forMe => 'Me';

  @override
  String get forFamily => 'My family';

  @override
  String get profileForRequired => 'Choose who the profile represents.';

  @override
  String get nameRequired => 'Enter your name.';

  @override
  String get nameTooLong => 'Name must be 200 characters or fewer.';

  @override
  String get emailRequired => 'Enter your email address.';

  @override
  String get emailInvalid => 'Enter a valid email address.';

  @override
  String get passwordRequirements =>
      'Use at least 12 characters with uppercase, lowercase, a number, and a symbol.';

  @override
  String get contactDetailsTooLong =>
      'Contact details must be 500 characters or fewer.';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get alreadyHaveAccount => 'Already have an account? Sign in';

  @override
  String get continueToSignIn => 'Continue to sign in';

  @override
  String get registrationSuccess => 'Your account has been created';

  @override
  String get registrationNextStep =>
      'Your account is ready. Continue to sign in with your email and password.';

  @override
  String beneficiaryReference(Object reference) {
    return 'Beneficiary reference: $reference';
  }

  @override
  String get registrationDuplicateEmail =>
      'This email is already registered. Try signing in instead.';

  @override
  String get registrationInvalidRequest =>
      'We could not accept these details. Check the form and try again.';

  @override
  String get registrationApiUnavailable =>
      'Registration is temporarily unavailable. Check your connection and try again.';

  @override
  String get registrationUnexpected =>
      'We could not complete registration. Please try again.';

  @override
  String get comingSoon => 'This screen will be implemented in a later issue.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get signInInvalidCredentials =>
      'Email or password is incorrect. Check your details and try again.';

  @override
  String get signInExpired =>
      'Your session has expired. Sign in again to continue.';

  @override
  String get signInDenied => 'This account cannot access the beneficiary app.';

  @override
  String get signInUnavailable =>
      'We could not reach Helping Hands. Check your connection and try again.';

  @override
  String get signInInvalidRequest =>
      'We could not process this sign-in. Please try again.';

  @override
  String get signInUnexpected => 'We could not sign you in. Please try again.';

  @override
  String get signOut => 'Sign out';

  @override
  String get signOutFailed =>
      'We could not confirm sign out with the service. Please try again.';

  @override
  String get signedOut => 'You are signed out.';

  @override
  String get backToSignIn => 'Go to sign in';

  @override
  String get passwordRequired => 'Enter your password.';

  @override
  String get signInTitle => 'Sign in';

  @override
  String get signInSubtitle =>
      'Enter the email and password you used to create your account.';

  @override
  String get phaseSignIn => 'Phase 1 · Sign in';

  @override
  String get phaseSessionExpired => 'Session expired · Phases 1 & 2';

  @override
  String get noBeneficiaryAccount => 'Don\'t have a beneficiary account?';

  @override
  String get sessionExpiredTitle =>
      'You’ve been signed out to protect your account';

  @override
  String get sessionExpiredBody =>
      'Your session ended due to inactivity or you signed out. Your submitted requests remain saved. Sign in again to continue.';

  @override
  String get sessionExpiredPrivacy =>
      'Your personal information and request details stay hidden until you sign in again.';

  @override
  String get signInAgain => 'Sign in again';

  @override
  String get returnWelcome => 'Return to welcome and language';

  @override
  String get profileTitle => 'Account & settings';

  @override
  String get profileSubtitle => 'Phase 1 & 2 · Language and sign out';

  @override
  String get englishLtr => 'English (LTR)';

  @override
  String get arabicRtl => 'العربية (RTL)';

  @override
  String get homeNavigation => 'Home';

  @override
  String get requestsNavigation => 'My requests';

  @override
  String get accountNavigation => 'Account';

  @override
  String get beneficiaryGreeting => 'Hello';

  @override
  String get homeNewRequestLabel => 'New request';

  @override
  String get homeQuestion => 'Do you need to submit a request today?';

  @override
  String get homeQuestionBody =>
      'Choose the type of support that best matches your current need. You can review the details before submitting.';

  @override
  String get singleNeedRequest => 'Request one need (Phase 1)';

  @override
  String get multipleNeedsRequest => 'Request multiple needs (Phase 2)';

  @override
  String get requestsTitle => 'My requests';

  @override
  String get requestsSubtitle => 'Your submitted requests only';

  @override
  String get viewAllRequests => 'View all';

  @override
  String requestMetadata(Object count, Object date, Object phase) {
    return 'Phase $phase · $count need(s) · $date';
  }

  @override
  String get requestStatusSubmitted => 'Submitted';

  @override
  String get requestStatusOpen => 'Open';

  @override
  String get requestStatusInReview => 'Under review';

  @override
  String get requestStatusClarification => 'Clarification requested';

  @override
  String get requestStatusAccepted => 'Accepted';

  @override
  String get requestStatusRejected => 'Rejected';

  @override
  String get requestStatusFullyAccepted => 'All needs accepted';

  @override
  String get requestStatusPartiallyAccepted => 'Partially accepted';

  @override
  String get requestStatusFullyRejected => 'All needs rejected';

  @override
  String get requestStatusCompleted => 'Closed';

  @override
  String requestStatusUnknown(Object status) {
    return 'Status: $status';
  }

  @override
  String get requestEmptyTitle => 'No requests yet';

  @override
  String get requestEmptyBody => 'Requests you submit will appear here.';

  @override
  String get requestEmptyAction => 'Go to Home to start a request';

  @override
  String get requestLoading => 'Loading your requests…';

  @override
  String get requestUnavailableTitle => 'Requests are temporarily unavailable';

  @override
  String get requestUnavailableBody =>
      'We couldn\'t reach Helping Hands. Your requests have not been removed. Try again.';

  @override
  String get requestDeniedTitle => 'Requests are unavailable for this account';

  @override
  String get requestDeniedBody =>
      'This account is not authorized to view beneficiary requests.';

  @override
  String get requestExpiredTitle => 'Your session has expired';

  @override
  String get requestExpiredBody => 'Sign in again to view your requests.';

  @override
  String get requestUnexpectedTitle => 'We couldn\'t load your requests';

  @override
  String get requestUnexpectedBody => 'Please try again.';

  @override
  String get tryAgain => 'Try again';

  @override
  String get loadMore => 'Load more';

  @override
  String get requestPrivacyNote =>
      'Your requests are private and visible only to you and authorized project participants. Support is coordinated outside the app.';

  @override
  String get supportSingleNeedUnavailable =>
      'Request submission is not available in this build yet.';

  @override
  String get phaseSingleNeed => 'Phase 1 · One need';

  @override
  String get phaseConfirmRequest => 'Phase 1 · Confirmations';

  @override
  String get phaseSubmittingRequest => 'Phase 1 · Submission';

  @override
  String get phaseReceipt => 'Phase 1 · Received';

  @override
  String get singleNeedTitle => 'Describe the support you need';

  @override
  String get singleNeedSubtitle =>
      'Share only the information needed to understand your request. The service does not guarantee approval or delivery.';

  @override
  String get singleNeedDescriptionLabel => 'Request description';

  @override
  String get singleNeedDescriptionHint => 'Describe the assistance you need';

  @override
  String get singleNeedDescriptionRequired =>
      'Describe the assistance you need before continuing.';

  @override
  String get singleNeedDescriptionTooLong =>
      'Keep the description within 4,000 characters.';

  @override
  String get singleNeedPrivacyNote =>
      'Avoid including unnecessary sensitive information.';

  @override
  String get continueToConfirm => 'Continue to review';

  @override
  String get cancelRequest => 'Cancel';

  @override
  String get confirmRequestTitle => 'Confirm authority and information sharing';

  @override
  String get confirmRequestSubtitle =>
      'Review these confirmations before submitting your request.';

  @override
  String get authorityConfirmationTitle =>
      'I confirm I am authorized to submit this request';

  @override
  String get authorityConfirmationBody =>
      'I am providing this request for myself or a person I am authorized to represent.';

  @override
  String get sharingConfirmationTitle =>
      'I agree to necessary sharing with participating charities';

  @override
  String get sharingConfirmationBody =>
      'Only the information needed to coordinate a response may be shared with authorized participants.';

  @override
  String get confirmationRequired => 'Confirm both statements to submit.';

  @override
  String get submitRequestNow => 'Submit request';

  @override
  String get submissionInProgress => 'Submitting your request…';

  @override
  String get submissionWaitNote =>
      'Please wait while the service records your request.';

  @override
  String get submissionCheckSuccess => 'Check connection';

  @override
  String get submissionUnknownTitle => 'We couldn\'t confirm the submission';

  @override
  String get submissionUnknownBody =>
      'The service may have received your request. Check My requests before trying again to avoid creating a duplicate.';

  @override
  String get submissionFailedTitle => 'Your request wasn\'t confirmed';

  @override
  String get submissionInvalidBody =>
      'The service could not accept the request details. Review them and try again.';

  @override
  String get submissionDeniedBody =>
      'This account is not allowed to submit this request.';

  @override
  String get submissionProfileBody =>
      'We couldn\'t identify one beneficiary profile for this account. No request was confirmed.';

  @override
  String get submissionConflictBody =>
      'The service reported a conflict. Check My requests before submitting again.';

  @override
  String get submissionUnavailableBody =>
      'The service is unavailable. We cannot confirm whether the request was recorded.';

  @override
  String get submissionUnexpectedBody =>
      'We could not confirm the request. Check My requests before trying again.';

  @override
  String get submissionSuccessTitle => 'Your request was submitted';

  @override
  String get submissionSuccessSubtitle =>
      'Keep this reference to follow the request status.';

  @override
  String get requestReferenceLabel => 'Reference number';

  @override
  String get requestCurrentStatusLabel => 'Current status';

  @override
  String get submissionReviewNote =>
      'Participating charities review requests according to their priorities and capacity. A review is not proof of aid delivery.';

  @override
  String get viewMyRequests => 'Go to My requests';

  @override
  String get backToHome => 'Return to Home';

  @override
  String get submissionTryAgain => 'Review and submit again';

  @override
  String get statusSubmitted => 'Submitted';

  @override
  String get statusOpen => 'Open';

  @override
  String get statusInReview => 'Under review';

  @override
  String statusUnknown(Object status) {
    return 'Status: $status';
  }

  @override
  String get noProfileForAccount =>
      'No single matching beneficiary profile was found.';

  @override
  String get multiNeedPhase => 'Phase 2 · Multiple needs';

  @override
  String get multiNeedTitle => 'Choose needs from the current catalog';

  @override
  String get multiNeedSubtitle =>
      'Choose distinct standards. The catalog may change before you submit.';

  @override
  String get multiNeedCatalog => 'Catalog';

  @override
  String get multiNeedQuantities => 'Quantities';

  @override
  String get multiNeedReview => 'Review';

  @override
  String get multiNeedSelected => 'Selected needs';

  @override
  String get multiNeedQuantity => 'Quantity';

  @override
  String get multiNeedDescription => 'Request description';

  @override
  String get multiNeedDescriptionHint =>
      'Share only what is needed to understand your request';

  @override
  String get multiNeedDescriptionRequired =>
      'Add a short description before continuing.';

  @override
  String get multiNeedAdd => 'Add';

  @override
  String get multiNeedRemove => 'Remove';

  @override
  String get multiNeedContinue => 'Continue';

  @override
  String get multiNeedNoSelection => 'Select at least one catalog standard.';

  @override
  String get multiNeedInvalidLine =>
      'Enter a positive quantity with up to three decimal places for each need.';

  @override
  String get multiNeedLimit => 'You can select up to 50 distinct needs.';

  @override
  String get multiNeedCatalogEmpty =>
      'There are no current catalog choices available.';

  @override
  String get multiNeedCatalogUnavailable =>
      'The current catalog is unavailable.';

  @override
  String get multiNeedCatalogStale =>
      'A selected standard is no longer current. Refresh and choose its current version; your quantities are retained.';

  @override
  String get multiNeedRefreshCatalog => 'Refresh catalog';

  @override
  String get multiNeedConfirmAuthority =>
      'I confirm I am authorized to submit this request for myself or my family.';

  @override
  String get multiNeedConfirmSharing =>
      'I agree to share necessary request details with participating charities.';

  @override
  String get multiNeedSubmit => 'Submit request now';

  @override
  String get multiNeedConfirmationsRequired =>
      'Confirm both statements before submitting.';

  @override
  String get multiNeedProgress => 'Submitting your request…';

  @override
  String get multiNeedWait =>
      'Please wait while the service records your request.';

  @override
  String get multiNeedSuccess => 'Your request was submitted';

  @override
  String get multiNeedReference => 'Reference number';

  @override
  String get multiNeedStatus => 'Current status';

  @override
  String get multiNeedOutcomeUnknown =>
      'We couldn\'t confirm the result. The request may have been recorded. Check My requests before trying again; this app will not resubmit automatically.';

  @override
  String get multiNeedFailure =>
      'The request was not confirmed. Your selections remain available for review.';

  @override
  String get multiNeedDenied =>
      'This account is not allowed to submit this request.';

  @override
  String get multiNeedProfileMissing =>
      'We could not identify your beneficiary profile.';

  @override
  String get multiNeedUnavailable =>
      'The service is unavailable. Check My requests before resubmitting.';

  @override
  String get multiNeedGoRequests => 'Check My requests';

  @override
  String get multiNeedTryAgain => 'Try again';

  @override
  String get requestDetailsTitle => 'Request details';

  @override
  String get requestDetailsSubtitle => 'Progress and updates for your request';

  @override
  String get requestProgressOverview => 'Request status';

  @override
  String get requestProgressNeedsTitle => 'Progress by need';

  @override
  String get requestProgressRequired => 'Requested';

  @override
  String get requestProgressAssigned => 'Assigned';

  @override
  String get requestProgressAccepted => 'Accepted quantity';

  @override
  String get requestProgressReported => 'Participant-reported quantity';

  @override
  String get requestProgressRemaining => 'Remaining';

  @override
  String get requestProgressNoAssignments =>
      'No portions have been assigned yet.';

  @override
  String get requestProgressHistoryButton => 'View request history';

  @override
  String get requestProgressRefresh => 'Refresh status';

  @override
  String get requestProgressStale => 'Showing the last loaded status';

  @override
  String get requestProgressStaleBody =>
      'The latest update could not be loaded. Refresh before acting on this information.';

  @override
  String get requestProgressUnavailable =>
      'Request details are temporarily unavailable.';

  @override
  String get requestProgressNotAvailable =>
      'This request is not available to this account or no longer exists.';

  @override
  String get requestProgressDenied =>
      'This account is not allowed to view this request.';

  @override
  String get requestProgressExpired =>
      'Your session has expired. Sign in to view this request again.';

  @override
  String get requestProgressUnexpected =>
      'We could not load this request. Try again.';

  @override
  String get requestProgressParticipantReport => 'Participant report';

  @override
  String get requestProgressReportDisclaimer =>
      'A report or review is a recorded update; it does not independently prove assistance was delivered.';

  @override
  String get requestProgressUnresolved =>
      'Some of this need remains unresolved. Assistance is arranged outside the platform; check here for later recorded updates.';

  @override
  String get requestHistoryTitle => 'Request history';

  @override
  String requestHistorySubtitle(Object reference) {
    return 'Recorded updates for $reference';
  }

  @override
  String get requestHistoryEmpty =>
      'No history updates are available for this request yet.';

  @override
  String get requestHistoryDisclaimer =>
      'This timeline shows updates available to your account. A participant report or review is not proof that assistance was delivered.';

  @override
  String get requestHistoryRequest => 'Request';

  @override
  String get requestHistoryNeed => 'Need';

  @override
  String get requestHistoryReferral => 'Assigned portion';

  @override
  String get requestHistoryUpdate => 'Recorded update';

  @override
  String get requestHistorySubmitted => 'Request submitted';

  @override
  String get requestHistoryRequestAccepted => 'Request accepted after review';

  @override
  String get requestHistoryRequestRejected => 'Request rejected after review';

  @override
  String get requestHistoryRequestUpdated => 'Request details updated';

  @override
  String get requestHistoryAssigned => 'A portion was assigned';

  @override
  String get requestHistorySplitAllocated => 'Assigned portions updated';

  @override
  String get requestHistoryClarification => 'Clarification requested';

  @override
  String get requestHistoryClarificationSubmitted =>
      'Clarification response submitted';

  @override
  String get requestHistoryAccepted => 'Need accepted after review';

  @override
  String get requestHistoryRejected => 'Need rejected after review';

  @override
  String get requestHistoryPartiallyAccepted => 'Request partially accepted';

  @override
  String get requestHistoryFullyAccepted => 'All needs accepted';

  @override
  String get requestHistoryFullyRejected => 'All needs rejected';

  @override
  String get requestHistoryClosed => 'Request closed';

  @override
  String get requestClarificationTitle => 'Clarification needed';

  @override
  String get requestClarificationBody =>
      'Review the requested clarification and provide the missing information.';

  @override
  String get requestClarificationReason => 'Requested information';

  @override
  String get requestClarificationRespond => 'Respond to clarification';

  @override
  String get requestClarificationUpdateRequest => 'Update request description';

  @override
  String get requestClarificationExplain => 'Your response';

  @override
  String get requestClarificationDescriptionHint =>
      'Update the request description with the requested information';

  @override
  String get requestClarificationSubmit => 'Send response';

  @override
  String get requestClarificationCancel => 'Cancel';

  @override
  String get requestClarificationSubmitted =>
      'Your clarification response was recorded.';

  @override
  String get requestClarificationFailureTitle =>
      'The clarification response needs attention';

  @override
  String get requestClarificationStale =>
      'This request changed. Refresh its status before responding again.';

  @override
  String get requestClarificationInvalid =>
      'Enter the requested information before sending.';

  @override
  String get requestClarificationOutcomeUnknown =>
      'We couldn\'t confirm whether the response was recorded. Refresh the request status before sending again.';

  @override
  String get requestClarificationUnavailable =>
      'The response could not be confirmed. Refresh the request before trying again.';

  @override
  String get requestClarificationDenied =>
      'This account is not allowed to respond to this request.';

  @override
  String get requestClarificationUnexpected =>
      'The response could not be completed. Refresh the request and try again.';

  @override
  String get requestHistoryTimeUnknown => 'Time unavailable';
}
