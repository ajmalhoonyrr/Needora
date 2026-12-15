/// One route per Figma frame. Customer routes start with /c, professional
/// routes with /p. Tab screens (Home, Browse, Jobs, Alerts, Profile and the
/// Pro tabs) are hosted inside the shells and are not separate routes.
class AppRoutes {
  AppRoutes._();

  static const splash = '/'; // C-01

  // Customer - onboarding and sign in
  static const cOnboarding = '/c/onboarding'; // C-02
  static const cPhone = '/c/phone'; // C-03
  static const cOtp = '/c/otp'; // C-04
  static const cProfileSetup = '/c/profile-setup'; // C-05
  static const cLocation = '/c/location'; // C-06
  static const cConsent = '/c/consent'; // C-07
  static const cShell = '/c/home'; // C-08 Home + tabs

  // Customer - AI request
  static const cComposer = '/c/report'; // C-09
  static const cCamera = '/c/camera'; // C-10
  static const cAiProcessing = '/c/ai-processing'; // C-11
  static const cQuestions = '/c/questions'; // C-12
  static const cAssessment = '/c/assessment'; // C-13
  static const cSafetyAlert = '/c/safety-alert'; // C-14
  static const cBrief = '/c/brief'; // C-15

  // Customer - matching and tracking
  static const cMatches = '/c/matches'; // C-16
  static const cProProfile = '/c/pro-profile'; // C-17
  static const cRequestSent = '/c/request-sent'; // C-18
  static const cTracking = '/c/tracking'; // C-19
  static const chat = '/chat'; // C-20 (also used by the Pro app)
  static const cQuote = '/c/quote'; // C-21
  static const cCompletion = '/c/completion'; // C-22
  static const cPayment = '/c/payment'; // C-23
  static const cRating = '/c/rating'; // C-24
  static const cDispute = '/c/dispute'; // C-25
  static const cJobRecord = '/c/job-record'; // C-27
  static const cSavedPros = '/c/saved-pros'; // C-28
  static const cHelp = '/c/help'; // C-31

  // Customer - browse and booking
  static const cCatalogue = '/c/catalogue'; // C-32 (pushed version with back)
  static const cServiceDetail = '/c/service'; // C-33
  static const cProjectScope = '/c/project-scope'; // C-34
  static const cInspection = '/c/inspection'; // C-35
  static const cAddresses = '/c/addresses'; // C-36
  static const cAddressEdit = '/c/address-edit'; // C-37
  static const cWaitlist = '/c/waitlist'; // C-38
  static const cReschedule = '/c/reschedule'; // C-39
  static const cCancel = '/c/cancel'; // C-40
  static const cQuoteChanges = '/c/quote-changes'; // C-41
  static const cVisitHistory = '/c/visit-history'; // C-42
  static const cPayments = '/c/payments'; // C-43
  static const cReceipt = '/c/receipt'; // C-44
  static const cAttachment = '/c/attachment'; // C-45
  static const cNotificationPrefs = '/c/notification-prefs'; // C-46
  static const cEditProfile = '/c/edit-profile'; // C-47
  static const cPrivacy = '/c/privacy'; // C-48
  static const cHelpCentre = '/c/help-centre'; // C-49
  static const cNewTicket = '/c/new-ticket'; // C-50
  static const cTicket = '/c/ticket'; // C-51
  static const cEmergency = '/c/emergency'; // C-52
  static const cLeave = '/c/leave'; // C-53
  static const cLegal = '/c/legal'; // C-54
  static const cGateway = '/c/gateway'; // C-55

  // Professional - sign in and application
  static const pWelcome = '/p/welcome'; // P-01
  static const pPersonal = '/p/apply/personal'; // P-02
  static const pSkills = '/p/apply/skills'; // P-03
  static const pDocuments = '/p/apply/documents'; // P-04
  static const pArea = '/p/apply/area'; // P-05
  static const pPricing = '/p/apply/pricing'; // P-06
  static const pPayout = '/p/apply/payout'; // P-07
  static const pStatus = '/p/apply/status'; // P-08
  static const pShell = '/p/home'; // P-09 Dashboard + tabs

  // Professional - requests and active job
  static const pRequestDetail = '/p/request'; // P-11
  static const pActiveJob = '/p/active-job'; // P-12
  static const pArrival = '/p/arrival'; // P-13
  static const pQuoteBuilder = '/p/quote-builder'; // P-14
  static const pWorkProgress = '/p/work'; // P-15
  static const pCompletion = '/p/completion'; // P-16
  static const pTrust = '/p/trust'; // P-19
  static const pAvailability = '/p/availability'; // P-20
  static const pReviews = '/p/reviews'; // P-21
  static const pMessages = '/p/messages'; // P-23
  static const pExpired = '/p/expired'; // P-24
  static const pDecline = '/p/decline'; // P-25
  static const pCancelJob = '/p/cancel-job'; // P-26
  static const pVisitDetail = '/p/visit'; // P-27
  static const pQuoteHistory = '/p/quote-history'; // P-28
  static const pChangeOrder = '/p/change-order'; // P-29
  static const pSiteIssue = '/p/site-issue'; // P-30
  static const pSafety = '/p/safety'; // P-31
  static const pDispute = '/p/dispute'; // P-32
  static const pPayoutMethod = '/p/payout-method'; // P-33
  static const pPayoutRequest = '/p/payout-request'; // P-34
  static const pTransaction = '/p/transaction'; // P-35
  static const pInbox = '/p/inbox'; // P-36
  static const pNotificationPrefs = '/p/notification-prefs'; // P-37
  static const pSecurity = '/p/security'; // P-38
  static const pHelp = '/p/help'; // P-39
  static const pReverify = '/p/reverify'; // P-40
  static const pCoverage = '/p/coverage'; // P-41
}
