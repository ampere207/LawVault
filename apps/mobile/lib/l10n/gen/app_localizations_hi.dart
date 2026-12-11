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
}
