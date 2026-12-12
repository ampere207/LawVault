// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTagline => 'साक्ष्य, स्रोत पर ही मुहरबंद।';

  @override
  String get navTasks => 'कार्य';

  @override
  String get navMap => 'नक्शा';

  @override
  String get navQueue => 'कतार';

  @override
  String get navMe => 'प्रोफ़ाइल';

  @override
  String get navCapture => 'साक्ष्य दर्ज करें';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get refresh => 'रीफ़्रेश करें';

  @override
  String get signInTitle => 'साइन इन करें';

  @override
  String get signInEnrollTitle => 'दो-चरणीय सत्यापन सेट करें';

  @override
  String get signInCredentialsHint =>
      'अपने विभागीय खाते और ऑथेंटिकेटर ऐप का उपयोग करें।';

  @override
  String get signInVerifyHint =>
      'अपने ऑथेंटिकेटर ऐप से 6 अंकों का कोड दर्ज करें।';

  @override
  String get signInEnrollHint =>
      'यह कुंजी अपने ऑथेंटिकेटर ऐप में जोड़ें, फिर वह जो 6 अंकों का कोड दिखाए उसे दर्ज करें।';

  @override
  String get signInUsername => 'उपयोगकर्ता नाम';

  @override
  String get signInUsernameMissing => 'अपना उपयोगकर्ता नाम दर्ज करें';

  @override
  String get signInPassword => 'पासवर्ड';

  @override
  String get signInPasswordMissing => 'अपना पासवर्ड दर्ज करें';

  @override
  String get signInChecking => 'जाँच हो रही है…';

  @override
  String get signInContinue => 'आगे बढ़ें';

  @override
  String get signInCode => 'ऑथेंटिकेटर कोड';

  @override
  String get signInCodeMissing => '6 अंकों का कोड दर्ज करें';

  @override
  String get signInVerifying => 'सत्यापन हो रहा है…';

  @override
  String get signInFinishSetup => 'सेटअप पूरा करें';

  @override
  String get signInOtherAccount => 'किसी दूसरे खाते का उपयोग करें';

  @override
  String get signInKeyCopied => 'कुंजी कॉपी हो गई';

  @override
  String get signInCopyKey => 'कुंजी कॉपी करें';

  @override
  String get captureEyebrow => 'सुरक्षित कैप्चर';

  @override
  String get captureTitle => 'कैप्चर';

  @override
  String get captureSealed =>
      'इस फ़ोन की एन्क्रिप्टेड कतार में मुहरबंद किया गया। नेटवर्क उपलब्ध होने पर यह अपलोड होगा।';

  @override
  String get captureCameraDenied =>
      'LawVault के लिए कैमरा अनुमति बंद है। अपने फ़ोन की सेटिंग में अनुमति दें, फिर दोबारा कोशिश करें।';

  @override
  String captureCameraError(String code) {
    return 'कैमरा नहीं खुल सका ($code)।';
  }

  @override
  String get captureNoPermissionTitle => 'कैप्चर करने की अनुमति नहीं है';

  @override
  String get captureLoadFailedTitle => 'केस लोड नहीं हो सके';

  @override
  String get captureLoadingCases => 'केस लोड हो रहे हैं';

  @override
  String get captureNoCasesTitle => 'कोई खुला केस नहीं';

  @override
  String get captureNoCasesOffline =>
      'आप ऑफ़लाइन हैं और इस फ़ोन पर अभी कोई केस सहेजा नहीं गया है। अपने खुले केस लोड करने के लिए एक बार कनेक्ट करें; उसके बाद आप ऑफ़लाइन भी कैप्चर कर सकते हैं।';

  @override
  String get captureNoCasesOnline =>
      'किसी खुले केस का सदस्य बनने के बाद आप साक्ष्य कैप्चर कर सकते हैं। अपने जाँच अधिकारी से आपको जोड़ने के लिए कहें।';

  @override
  String get captureOfflineBanner =>
      'ऑफ़लाइन: केस इस फ़ोन पर सहेजे गए हैं। कैप्चर कतार में प्रतीक्षा करेंगे।';

  @override
  String get captureCaseLabel => 'केस';

  @override
  String get captureTitleLabel => 'शीर्षक (वैकल्पिक)';

  @override
  String get capturePhoto => 'फ़ोटो';

  @override
  String get captureVideo => 'वीडियो';

  @override
  String get captureSealing => 'इस फ़ोन पर मुहरबंद किया जा रहा है';

  @override
  String get captureExplainer =>
      'कैप्चर के समय ही इस फ़ोन पर SHA-256 फ़िंगरप्रिंट लिया जाता है और फ़ाइल एन्क्रिप्ट की जाती है। फ़ोन पंजीकृत होने पर रिकॉर्ड पर उसकी हार्डवेयर कुंजी से हस्ताक्षर होते हैं। सिंक होने पर सर्वर दोनों की जाँच करता है और आइटम को लेजर पर दर्ज करता है।';

  @override
  String get queueEyebrow => 'सिंक';

  @override
  String get queueTitle => 'कतार';

  @override
  String get queueStateQueued => 'इस फ़ोन पर मुहरबंद · नेटवर्क की प्रतीक्षा';

  @override
  String get queueStateUploading => 'अपलोड हो रहा है';

  @override
  String get queueStateSealing => 'सर्वर जाँच, एन्क्रिप्शन और भंडारण कर रहा है';

  @override
  String get queueStateRegistering => 'लेजर पर दर्ज किया जा रहा है';

  @override
  String get queueStateRegistered => 'लेजर पर दर्ज';

  @override
  String get queueStateRetrying => 'अपने आप फिर से कोशिश होगी';

  @override
  String get queueStateFailed => 'दर्ज नहीं हुआ · आपका ध्यान चाहिए';

  @override
  String get queueOffline => 'ऑफ़लाइन';

  @override
  String get queueSyncing => 'सिंक हो रहा है…';

  @override
  String queueWaiting(int count) {
    return '$count प्रतीक्षा में';
  }

  @override
  String queueLastSync(String time) {
    return 'पिछला सिंक $time';
  }

  @override
  String get queueSyncNow => 'अभी सिंक करें';

  @override
  String get queueOpening => 'कतार खोली जा रही है';

  @override
  String get queueLockedTitle => 'कतार नहीं खुल सकी';

  @override
  String get queueLockedBody =>
      'इस फ़ोन की एन्क्रिप्टेड कतार अनलॉक नहीं हो सकी। ऐप दोबारा शुरू करें; अगर समस्या बनी रहे, तो दोबारा इंस्टॉल करने से पहले अपने व्यवस्थापक को बताएँ (जो कैप्चर अभी दर्ज नहीं हुए हैं, वे इसी में रखे हैं)।';

  @override
  String get queueEmptyTitle => 'कुछ भी प्रतीक्षा में नहीं';

  @override
  String get queueEmptyBody =>
      'सर्वर के दर्ज होने की पुष्टि करने तक कैप्चर यहाँ इस फ़ोन पर एन्क्रिप्टेड रूप में दिखते हैं। ऐप बंद होने या फ़ोन रीस्टार्ट होने पर भी वे बने रहते हैं।';

  @override
  String get queueSigned => 'इस फ़ोन पर हस्ताक्षरित';

  @override
  String get queueUnsigned => 'बिना हस्ताक्षर';

  @override
  String get queueUploadProgress => 'अपलोड प्रगति';

  @override
  String get queueRetryNow => 'अभी फिर से कोशिश करें';

  @override
  String get meEyebrow => 'खाता';

  @override
  String get meTitle => 'प्रोफ़ाइल';

  @override
  String get meProfile => 'प्रोफ़ाइल';

  @override
  String get meSignedOut => 'साइन आउट है';

  @override
  String get meSignOut => 'साइन आउट करें';

  @override
  String get meSignOutHint =>
      'यह सत्र समाप्त करता है। अपलोड की प्रतीक्षा कर रहे कैप्चर इस फ़ोन पर बने रहते हैं।';

  @override
  String get meSignedOutOffline =>
      'इस फ़ोन पर साइन आउट हो गया। सर्वर से संपर्क नहीं हो सका, इसलिए सत्र अपनी अवधि पूरी होने पर समाप्त होगा।';

  @override
  String get meThisPhone => 'यह फ़ोन';

  @override
  String get meAppearance => 'रूप-रंग';

  @override
  String get meDarkTheme => 'डार्क थीम';

  @override
  String get meThemeDark => 'Midnight Ledger';

  @override
  String get meThemeLight => 'Paper Record (लाइट)';

  @override
  String get meLanguage => 'भाषा';

  @override
  String get meLanguageDraft => 'मसौदा · मूल भाषी समीक्षा बाकी';

  @override
  String get meLanguageDraftNote =>
      'हिन्दी और कन्नड़ अनुवाद मसौदा हैं और मूल भाषी समीक्षा की प्रतीक्षा में हैं। अंग्रेज़ी पाठ ही संदर्भ है।';

  @override
  String get meOversight => 'निगरानी';

  @override
  String get meAlerts => 'अलर्ट';

  @override
  String get meAlertsHint => 'अखंडता, भंडारण और पहुँच संबंधी अलर्ट';

  @override
  String get meReference => 'संदर्भ';

  @override
  String get meLegal => 'विधिक त्वरित संदर्भ';

  @override
  String get meLegalHint => 'BNS, BNSS और BSA की धाराएँ खोजें';

  @override
  String get meDeveloper => 'डेवलपर';

  @override
  String get meGallery => 'डिज़ाइन सिस्टम गैलरी';

  @override
  String get meGalleryHint => 'मुख्य घटक, दोनों थीम में';

  @override
  String get meAbout => 'परिचय';

  @override
  String get meScopeNote =>
      'LawVault एक जाँच-सहायता प्रणाली है। यह रिकॉर्ड सुरक्षित रख सकती है और सुराग सामने ला सकती है, लेकिन यह अपने आप यह सिद्ध नहीं कर सकती कि संग्रह के समय साक्ष्य सच्चा था, और न ही विधिक स्वीकार्यता की गारंटी दे सकती है। AI के परिणाम मानवीय समीक्षा के लिए सुराग हैं। विधिक संदर्भ समीक्षा में सहायक हैं, विधिक सलाह नहीं।';

  @override
  String meVersion(String version, String flavor) {
    return 'संस्करण $version · $flavor बिल्ड';
  }

  @override
  String get back => 'वापस';

  @override
  String get cancel => 'रद्द करें';

  @override
  String get close => 'बंद करें';

  @override
  String get saving => 'सहेजा जा रहा है…';

  @override
  String get offlineTitle => 'आप ऑफ़लाइन हैं';

  @override
  String get fieldEyebrow => 'फ़ील्ड';

  @override
  String get orgPolice => 'पुलिस';

  @override
  String get orgFsl => 'एफ़एसएल';

  @override
  String get orgCourt => 'न्यायालय';

  @override
  String get orgOther => 'किसी अन्य संगठन';

  @override
  String get tasksAssigned => 'आपको सौंपे गए';

  @override
  String get tasksTransfers => 'अभिरक्षा हस्तांतरण';

  @override
  String get tasksLoading => 'कार्य लोड हो रहे हैं';

  @override
  String get tasksLoadFailed => 'कार्य लोड नहीं हो सके';

  @override
  String get tasksOfflineNoCopy =>
      'ऑफ़लाइन, और इस फ़ोन पर अभी कोई सहेजी गई प्रति नहीं है।';

  @override
  String tasksOfflineCopy(String time) {
    return 'ऑफ़लाइन: $time को सहेजी गई प्रति दिखाई जा रही है।';
  }

  @override
  String get tasksEmptyTitle => 'कोई कार्य नहीं सौंपा गया';

  @override
  String get tasksEmptyBody =>
      'जांच अधिकारी द्वारा आपको सौंपे गए कार्य यहाँ दिखते हैं और ऑफ़लाइन भी उपलब्ध रहते हैं।';

  @override
  String get tasksDone =>
      'पूरा चिह्नित किया गया। इस कार्य से जुड़े कैप्चर जोड़ दिए गए हैं।';

  @override
  String get taskStatusOverdue => 'समय सीमा पार';

  @override
  String get taskStatusOpen => 'खुला';

  @override
  String get taskStatusDone => 'पूरा';

  @override
  String get taskStatusCancelled => 'रद्द';

  @override
  String taskDue(String time) {
    return 'नियत $time';
  }

  @override
  String taskRadius(String meters) {
    return '$meters मी. के भीतर';
  }

  @override
  String get taskAskCopilot => 'इस केस के बारे में कोपायलट से पूछें';

  @override
  String get taskMarkDone => 'पूरा चिह्नित करें';

  @override
  String get transfersLoading => 'हस्तांतरण लोड हो रहे हैं';

  @override
  String get transfersNoAccess => 'अभिरक्षा हस्तांतरण तक पहुँच नहीं';

  @override
  String get transfersLoadFailed => 'हस्तांतरण लोड नहीं हो सके';

  @override
  String get transfersOfflineBody =>
      'अपने लिए प्रतीक्षारत हस्तांतरण देखने के लिए फिर से कनेक्ट करें।';

  @override
  String get transfersEmptyTitle => 'आपके लिए कुछ भी प्रतीक्षा में नहीं';

  @override
  String get transfersEmptyBody =>
      'आपको भेजे गए अभिरक्षा हस्तांतरण यहाँ दिखते हैं।';

  @override
  String get transferQueued =>
      'भेज दिया गया। लेजर व्यस्त है, इसलिए दर्ज होने पर ही यह लागू होगा।';

  @override
  String get transferAccepted => 'स्वीकार किया गया और लेजर पर दर्ज किया गया।';

  @override
  String get transferRejected => 'अस्वीकार किया गया और लेजर पर दर्ज किया गया।';

  @override
  String transferFrom(String org) {
    return '$org से हस्तांतरण';
  }

  @override
  String get transferCourtAck => 'पावती हेतु न्यायालय प्रस्तुति';

  @override
  String get transferRecording => 'लेजर पर दर्ज हो रहा है…';

  @override
  String get transferAccept => 'स्वीकार करें';

  @override
  String get transferReject => 'अस्वीकार करें';

  @override
  String get transferCourtOnWeb =>
      'न्यायालय प्राप्ति की पावती वेब वर्कस्पेस में दें।';

  @override
  String get transferRejectTitle => 'यह हस्तांतरण अस्वीकार करें';

  @override
  String get transferRejectReason => 'कारण (लेजर पर दर्ज होगा)';

  @override
  String get transferRejectReasonShort => 'कम से कम 3 अक्षरों का कारण दें।';

  @override
  String get transferRejectConfirm => 'हस्तांतरण अस्वीकार करें';

  @override
  String get mapEmptyTitle => 'अभी दिखाने को कुछ नहीं';

  @override
  String get mapEmptyBody =>
      'आपको सौंपे गए खुले कार्य और स्थान वाले आपके अपने कैप्चर यहाँ दिखते हैं। GPS न होने पर उसे अनुपलब्ध दिखाया जाता है, कभी अनुमान नहीं लगाया जाता।';

  @override
  String mapOpenTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count खुले कार्य',
    );
    return '$_temp0';
  }

  @override
  String mapPlaced(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count कैप्चर नक्शे पर',
    );
    return '$_temp0';
  }

  @override
  String mapUnplaced(int count) {
    return '$count बिना स्थान के (नक्शे पर नहीं)';
  }

  @override
  String get copilotTitle => 'कोपायलट';

  @override
  String copilotSubtitle(String caseCode) {
    return '$caseCode · केवल पढ़ता है, इस केस के रिकॉर्ड उद्धृत करता है';
  }

  @override
  String get copilotClose => 'कोपायलट बंद करें';

  @override
  String get copilotAskAbout => 'इस केस के बारे में पूछें';

  @override
  String get copilotEmptyBody =>
      'उत्तर केवल इस केस के रिकॉर्ड से आते हैं और उन्हें उद्धृत करते हैं। सुझाव आपके जाँचने के लिए सुराग हैं, निष्कर्ष नहीं।';

  @override
  String get copilotEnglishOnly =>
      'कोपायलट अंग्रेज़ी में पढ़ता और उत्तर देता है।';

  @override
  String get copilotAsking => 'पूछा जा रहा है…';

  @override
  String get copilotAsk => 'पूछें';

  @override
  String get copilotStageRetrieving => 'इस केस के रिकॉर्ड पढ़े जा रहे हैं…';

  @override
  String get copilotStageGenerating => 'उत्तर का मसौदा बनाया जा रहा है…';

  @override
  String get copilotStageVerifying =>
      'हर वाक्य को उसके उद्धरणों से जाँचा जा रहा है…';

  @override
  String get copilotWorking => 'काम चल रहा है…';

  @override
  String get copilotOffline =>
      'आप ऑफ़लाइन हैं। कोपायलट को कनेक्शन चाहिए; ऑनलाइन होने पर फिर से पूछें।';

  @override
  String get copilotDenied => 'इस केस के लिए आपके पास कोपायलट पहुँच नहीं है।';

  @override
  String copilotEngineLocal(String model) {
    return 'स्थानीय AI · $model';
  }

  @override
  String copilotEngineExternal(String model) {
    return 'बाहरी AI · $model (पहचान छिपाई गई)';
  }

  @override
  String get copilotEngineNone => 'कोई मॉडल नहीं · रिकॉर्ड से निकाला गया';

  @override
  String get copilotLegalBanner =>
      'यह विधिक सलाह नहीं है। धारा का पाठ संग्रहीत कॉर्पस से है; लोक अभियोजक या अधिवक्ता से पुष्टि करें।';

  @override
  String get copilotTruthFact => 'रिकॉर्ड से';

  @override
  String get copilotTruthInference => 'अनुमान';

  @override
  String get copilotTruthSuggestion => 'सुझाव';

  @override
  String copilotDropped(int count) {
    return '$count असमर्थित वाक्य हटाए गए';
  }

  @override
  String get copilotRefMissing =>
      'यह संदर्भ उन रिकॉर्ड में नहीं था जिन्हें कोपायलट ने पढ़ा।';

  @override
  String get copilotRefOpenWeb =>
      'पूरा रिकॉर्ड देखने के लिए इसे वेब वर्कस्पेस में खोलें।';

  @override
  String copilotCitation(String ref) {
    return 'उद्धरण $ref';
  }

  @override
  String get copilotCreateTaskTitle => 'यह कार्य बनाएँ?';

  @override
  String copilotCreateTaskAt(String lat, String lon) {
    return '$lat, $lon पर';
  }

  @override
  String copilotCreateTaskFrom(String ref) {
    return '($ref से)';
  }

  @override
  String get copilotCreateTaskNote =>
      'कोपायलट द्वारा सुझाया गया; इसे आप बना रहे हैं।';

  @override
  String get copilotCreateTask => 'कार्य बनाएँ';

  @override
  String get copilotCreateTaskMore => 'कार्य बनाएँ…';

  @override
  String get copilotCreating => 'बनाया जा रहा है…';

  @override
  String get copilotTaskCreated => 'कार्य बनाया गया';

  @override
  String copilotTaskNeedsPlace(String title) {
    return 'सुझाया गया कार्य: $title। इसके लिए स्थान चाहिए; इसे वेब पर केस के नक्शे से बनाएँ।';
  }

  @override
  String copilotReviewCorrelation(String ref) {
    return 'सहसंबंध $ref की समीक्षा वेब वर्कस्पेस (समीक्षा कतार) में करें।';
  }

  @override
  String get alertsLoading => 'अलर्ट लोड हो रहे हैं';

  @override
  String get alertsOfflineBody =>
      'अलर्ट के लिए कनेक्शन चाहिए। फिर से कोशिश करने के लिए नीचे खींचें।';

  @override
  String get alertsDeniedTitle =>
      'अलर्ट पर्यवेक्षकों और केस प्रमुखों को जाते हैं';

  @override
  String get alertsDeniedBody =>
      'पर्यवेक्षक और सिस्टम प्रशासक ये अलर्ट पाते हैं; केस प्रमुख अपने केस के अलर्ट पाते हैं।';

  @override
  String get alertsLoadFailed => 'अलर्ट लोड नहीं हो सके';

  @override
  String get alertsEmptyTitle => 'कोई खुला अलर्ट नहीं';

  @override
  String get alertsEmptyBody =>
      'अखंडता विफलताएँ, संग्रहण समस्याएँ, रुकी हुई स्वीकृतियाँ और हस्तांतरण, लेजर असंगतियाँ और असामान्य पहुँच पैटर्न यहाँ दिखते हैं।';

  @override
  String get alertAckTitle => 'इस अलर्ट की पावती दें?';

  @override
  String get alertAckBodyFlag =>
      'इससे दर्ज होता है कि आपने इसे देख लिया है। यह पहुँच फ़्लैग की समीक्षा नहीं करता; वह वेब पर होती है।';

  @override
  String get alertAckBody => 'इससे दर्ज होता है कि आपने इसे देख लिया है।';

  @override
  String get alertAck => 'पावती दें';

  @override
  String get alertFlagged => 'समीक्षा हेतु चिह्नित — यह दिन अलग क्यों दिखा';

  @override
  String alertReason(String label, String value, String typical) {
    return '$label: $value (सामान्यतः $typical तक)';
  }

  @override
  String get alertReviewOnWeb => 'वेब पर समीक्षा करें।';

  @override
  String get alertServerEnglish =>
      'अलर्ट का विवरण सर्वर से अंग्रेज़ी में आता है।';

  @override
  String get alertSevCritical => 'गंभीर';

  @override
  String get alertSevHigh => 'उच्च';

  @override
  String get alertSevWarn => 'चेतावनी';

  @override
  String get alertSevInfo => 'सूचना';

  @override
  String get alertKindInsider => 'असामान्य पहुँच पैटर्न';

  @override
  String get alertKindDenyBurst => 'बार-बार अस्वीकृत अनुरोध';

  @override
  String get alertKindMismatch => 'हैश बेमेल';

  @override
  String get alertKindMissing => 'संग्रहीत प्रति गायब';

  @override
  String get alertKindUnavailable => 'संग्रहण उत्तर नहीं दे रहा';

  @override
  String get alertKindApproval => 'स्वीकृति प्रतीक्षा में';

  @override
  String get alertKindTransfer => 'हस्तांतरण स्वीकार नहीं हुआ';

  @override
  String get alertKindAnchor => 'सार्वजनिक एंकर विफल';

  @override
  String get alertKindDivergence => 'लेजर और डेटाबेस में अंतर';

  @override
  String get alertKindMalware => 'मैलवेयर स्कैनर ने एक अपलोड को चिह्नित किया';

  @override
  String get legalSearchLabel => 'शब्द या धारा संदर्भ (उदा. BSA 63)';

  @override
  String get legalQuoteNote =>
      'संग्रहीत आधिकारिक पाठ से उद्धृत। समीक्षा में सहायक, विधिक सलाह नहीं।';

  @override
  String get legalEnglishText =>
      'धारा का पाठ संग्रहीत रूप में अंग्रेज़ी में दिखाया जाता है।';

  @override
  String get legalEmptyTitle => 'कॉर्पस में खोजें';

  @override
  String get legalEmptyBody =>
      'तथ्यों का वर्णन करने वाले शब्द या धारा संख्या लिखें।';

  @override
  String get legalSearching => 'खोजा जा रहा है';

  @override
  String get legalFailed => 'खोज विफल';

  @override
  String get legalOfflineBody => 'विधिक खोज के लिए कनेक्शन चाहिए।';

  @override
  String get legalNoCorpus => 'अभी कोई आधिकारिक पाठ लोड नहीं है';

  @override
  String get legalNoMatch => 'कोई मेल खाती धारा नहीं';

  @override
  String get legalNoCorpusBody => 'पहले प्रशासक अधिनियम लोड करते हैं।';

  @override
  String get legalNoMatchBody => 'अन्य शब्द आज़माएँ।';

  @override
  String legalSource(String source, String version) {
    return 'स्रोत: $source ($version)';
  }

  @override
  String get deviceChecking => 'इस फ़ोन की जाँच हो रही है…';

  @override
  String get deviceUnavailable => 'फ़ोन की स्थिति उपलब्ध नहीं';

  @override
  String get deviceUnavailableHint =>
      'रीफ़्रेश करने के लिए खींचें या बाद में फिर कोशिश करें।';

  @override
  String get deviceEnrol => 'इस फ़ोन को नामांकित करें';

  @override
  String get deviceEnrolHint =>
      'इसके बाद कैप्चर इसी फ़ोन पर हस्ताक्षरित होंगे। इसके लिए आपको अपने पर्यवेक्षक से कोड चाहिए।';

  @override
  String get deviceOfflineState => 'नामांकित (ऑफ़लाइन: स्थिति जाँची नहीं गई)';

  @override
  String get deviceNotFound => 'सर्वर पर नामांकन नहीं मिला';

  @override
  String get deviceRevoked => 'रद्द: इस फ़ोन के कैप्चर अस्वीकार किए जाते हैं';

  @override
  String get deviceActive => 'नामांकित: कैप्चर हस्ताक्षरित होते हैं';

  @override
  String get devicePending => 'नामांकित: लेजर की प्रतीक्षा';

  @override
  String deviceReason(String reason) {
    return 'कारण: $reason';
  }

  @override
  String get deviceTapReenrol => 'फिर से नामांकन के लिए टैप करें।';

  @override
  String get deviceLevelStrongbox => 'StrongBox हार्डवेयर कुंजी';

  @override
  String get deviceLevelTee => 'विश्वसनीय-परिवेश हार्डवेयर कुंजी';

  @override
  String get deviceLevelEnclave => 'Secure Enclave कुंजी';

  @override
  String get deviceLevelSoftware => 'सॉफ़्टवेयर कुंजी (केवल विकास हेतु)';

  @override
  String get deviceEnrolledActive =>
      'फ़ोन नामांकित हुआ। नए कैप्चर इसी फ़ोन पर हस्ताक्षरित होंगे।';

  @override
  String get deviceEnrolledPending =>
      'फ़ोन नामांकित हुआ; लेजर शीघ्र ही पुष्टि करेगा।';

  @override
  String deviceKeyFailed(String code) {
    return 'यह फ़ोन हस्ताक्षर कुंजी नहीं बना सका ($code)।';
  }

  @override
  String get deviceCodeIntro =>
      'अपने पर्यवेक्षक से मिला एक-बार का कोड दर्ज करें। हस्ताक्षर कुंजी इस फ़ोन के सुरक्षित हार्डवेयर के भीतर बनती है; यह कभी फ़ोन से बाहर नहीं जाती।';

  @override
  String get deviceCodeLabel => 'कोड (XXXX-XXXX)';

  @override
  String get deviceEnrolButton => 'नामांकित करें';

  @override
  String get errOffline =>
      'सर्वर तक नहीं पहुँच पा रहे। अपना कनेक्शन जाँचें और फिर कोशिश करें।';

  @override
  String get errUnknown => 'कुछ गलत हो गया। फिर से कोशिश करें।';

  @override
  String get errServer => 'सर्वर में समस्या आई। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errForbidden => 'आपको इसकी अनुमति नहीं है।';

  @override
  String get errFileUnreadable =>
      'कैप्चर की गई फ़ाइल इस फ़ोन पर पढ़ी नहीं जा सकी।';

  @override
  String get errInvalidCredentials =>
      'उपयोगकर्ता नाम और पासवर्ड मेल नहीं खाते। दोनों जाँचें और फिर कोशिश करें।';

  @override
  String get errAccountLocked =>
      'बहुत अधिक असफल प्रयासों के बाद यह खाता लॉक हो गया है। बाद में कोशिश करें या प्रशासक से संपर्क करें।';

  @override
  String get errAccountInactive =>
      'यह खाता निलंबित है। इसे फिर से सक्रिय करने के लिए अपने प्रशासक से कहें।';

  @override
  String get errRateLimited =>
      'बहुत अधिक प्रयास। एक मिनट रुकें, फिर कोशिश करें।';

  @override
  String get errMfaTokenInvalid =>
      'आपका साइन-इन चरण समाप्त हो गया। अपना उपयोगकर्ता नाम और पासवर्ड फिर से दर्ज करें।';

  @override
  String get errMfaInvalid =>
      'कोड मेल नहीं खाया। अपना ऑथेंटिकेटर ऐप जाँचें और वर्तमान 6-अंकीय कोड दर्ज करें।';

  @override
  String get errMfaNotEnrolled =>
      'इस खाते के लिए दो-चरणीय सत्यापन अभी सेट नहीं है। इसे सेट करने के लिए फिर से साइन इन करें।';

  @override
  String get errMfaAlreadyEnrolled =>
      'दो-चरणीय सत्यापन पहले से सेट है। अपने ऑथेंटिकेटर ऐप का कोड दर्ज करें।';

  @override
  String get errNoRefreshToken =>
      'सर्वर ने मोबाइल सत्र नहीं लौटाया। ऐप अपडेट करें और फिर कोशिश करें।';

  @override
  String get errHashMismatch =>
      'फ़ाइल इस फ़ोन पर लिए गए फ़िंगरप्रिंट से भिन्न पहुँची। कुछ भी संग्रहीत नहीं हुआ। फिर कोशिश करें।';

  @override
  String get errSizeMismatch =>
      'फ़ाइल भिन्न आकार के साथ पहुँची। कुछ भी संग्रहीत नहीं हुआ। फिर कोशिश करें।';

  @override
  String get errStorageUnavailable =>
      'सुरक्षित संग्रहण अभी उपलब्ध नहीं है। कुछ भी संग्रहीत नहीं हुआ। थोड़ी देर में फिर कोशिश करें।';

  @override
  String get errKeyUnavailable =>
      'सामग्री कुंजी जारी नहीं हो सकी। संग्रहीत प्रति अप्रभावित है। अपने प्रशासक को बताएँ।';

  @override
  String get errReadbackFailed =>
      'लिखने के बाद संग्रहीत प्रतियों का सत्यापन नहीं हो सका, इसलिए कुछ भी दर्ज नहीं हुआ। अपने प्रशासक को बताएँ।';

  @override
  String get errCaseClosed =>
      'यह केस बंद है, इसलिए साक्ष्य नहीं जोड़े जा सकते।';

  @override
  String get errUploadTooLarge => 'यह फ़ाइल अपलोड सीमा से बड़ी है।';

  @override
  String get errExpired =>
      'अपलोड में बहुत समय लगा और वह समाप्त हो गया। फिर से शुरू करने के लिए फिर कोशिश करें।';

  @override
  String get errDeviceNotTrusted =>
      'यह फ़ोन आपके लिए नामांकित नहीं है या रद्द कर दिया गया है। अपने पर्यवेक्षक से इसे फिर से नामांकित करने को कहें।';

  @override
  String get errSignatureInvalid =>
      'कैप्चर रिकॉर्ड अपने हस्ताक्षर से मेल नहीं खाया, इसलिए सर्वर ने उसे अस्वीकार कर दिया। फिर से कैप्चर करें।';

  @override
  String get errManifestMismatch =>
      'कैप्चर रिकॉर्ड इस केस या उपयोगकर्ता से मेल नहीं खाता। फिर से कैप्चर करें।';

  @override
  String get errCaptureConflict =>
      'यह कैप्चर पहले ही भिन्न विवरणों के साथ भेजा जा चुका है। फिर से कैप्चर करें।';

  @override
  String get errNoKey =>
      'इस फ़ोन की हस्ताक्षर कुंजी नहीं मिली। प्रोफ़ाइल से फ़ोन को फिर से नामांकित करें।';

  @override
  String get errUnauthenticated => 'कैप्चर करने के लिए फिर से साइन इन करें।';

  @override
  String get errStoreFailed => 'सर्वर यह कैप्चर संग्रहीत नहीं कर सका।';

  @override
  String get errEnrollCodeInvalid =>
      'यह कोड मान्य नहीं है। कोड एक बार ही उपयोग होते हैं और समाप्त हो जाते हैं; नया कोड माँगें।';

  @override
  String get errKeyInvalid => 'सर्वर ने इस फ़ोन की कुंजी स्वीकार नहीं की।';

  @override
  String get captureTaskLabel => 'कार्य (वैकल्पिक)';

  @override
  String get captureNoTask => 'कोई कार्य नहीं';

  @override
  String get captureTaskNeedsEnrolment =>
      'कैप्चर को अपने किसी कार्य से जोड़ने के लिए यह फ़ोन (मैं) से नामांकित करें।';

  @override
  String get tasksDoneQueued =>
      'इस फ़ोन पर सहेजा गया। नेटवर्क मिलने पर इसे पूरा चिह्नित किया जाएगा।';

  @override
  String get taskDoneWaiting => 'इस फ़ोन पर पूरा, सिंक की प्रतीक्षा में';

  @override
  String taskDoneRefused(String reason) {
    return 'पूरा चिह्नित नहीं हुआ: $reason';
  }

  @override
  String get dismiss => 'हटाएँ';

  @override
  String get errTaskCancelled => 'यह कार्य रद्द कर दिया गया था।';
}
