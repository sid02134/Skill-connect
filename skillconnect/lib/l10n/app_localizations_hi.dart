// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appTitle => 'स्किलकनेक्ट';

  @override
  String get tagline => 'आपके पास कुशल कारीगर खोजें';

  @override
  String get login => 'लॉगिन';

  @override
  String get signup => 'साइन अप';

  @override
  String get logout => 'लॉगआउट';

  @override
  String get email => 'ईमेल';

  @override
  String get password => 'पासवर्ड';

  @override
  String get fullName => 'पूरा नाम';

  @override
  String get phone => 'फोन';

  @override
  String get address => 'पता';

  @override
  String get addressOptional => 'पता (वैकल्पिक)';

  @override
  String get iAmA => 'मैं हूँ...';

  @override
  String get customer => 'ग्राहक';

  @override
  String get worker => 'कारीगर';

  @override
  String get createAccount => 'खाता बनाएं';

  @override
  String get noAccountSignup => 'खाता नहीं है? साइन अप करें';

  @override
  String get accountCreated => 'खाता सफलतापूर्वक बनाया गया! कृपया लॉगिन करें।';

  @override
  String get home => 'होम';

  @override
  String get dashboard => 'डैशबोर्ड';

  @override
  String get searchByArea => 'कारीगर, सेवाएं खोजें…';

  @override
  String get serviceCategories => 'सेवा श्रेणियाँ';

  @override
  String get noServicesAvailable => 'कोई सेवा उपलब्ध नहीं';

  @override
  String get retry => 'पुनः प्रयास';

  @override
  String get workers => 'कारीगर';

  @override
  String get noWorkersFound => 'कोई कारीगर नहीं मिला';

  @override
  String get adjustFilters => 'खोज फ़िल्टर बदलें';

  @override
  String get available => 'उपलब्ध';

  @override
  String get busy => 'व्यस्त';

  @override
  String get currentlyBusy => 'अभी व्यस्त';

  @override
  String yrsExp(int years) {
    return '$years वर्ष का अनुभव';
  }

  @override
  String reviews(int count) {
    return '$count समीक्षाएँ';
  }

  @override
  String get workerProfile => 'कारीगर प्रोफ़ाइल';

  @override
  String get about => 'परिचय';

  @override
  String get servicesOffered => 'प्रदान की जाने वाली सेवाएं';

  @override
  String get bookNow => 'अभी बुक करें';

  @override
  String perHour(String rate) {
    return '₹$rate/घंटा';
  }

  @override
  String get selectDate => 'तारीख चुनें *';

  @override
  String get tapToSelectDate => 'तारीख चुनने के लिए टैप करें';

  @override
  String get preferredTime => 'पसंदीदा समय (वैकल्पिक)';

  @override
  String get tapToSelectTime => 'समय चुनने के लिए टैप करें';

  @override
  String get bookingType => 'बुकिंग प्रकार';

  @override
  String get oneTime => 'एक बार';

  @override
  String get weekly => 'साप्ताहिक';

  @override
  String get monthly => 'मासिक';

  @override
  String get serviceAddress => 'सेवा पता';

  @override
  String get notesOptional => 'नोट्स (वैकल्पिक)';

  @override
  String get confirmBooking => 'बुकिंग की पुष्टि करें';

  @override
  String get creating => 'बना रहे हैं...';

  @override
  String get pleaseSelectDate => 'कृपया तारीख चुनें';

  @override
  String get bookingCreated => 'बुकिंग सफलतापूर्वक बनाई गई!';

  @override
  String get myBookings => 'मेरी बुकिंग';

  @override
  String get profile => 'प्रोफ़ाइल';

  @override
  String get noBookingsYet => 'अभी तक कोई बुकिंग नहीं';

  @override
  String get bookWorkerFromHome => 'होम स्क्रीन से कारीगर बुक करें';

  @override
  String get notLoggedIn => 'लॉगिन नहीं है';

  @override
  String bookingId(int id) {
    return 'बुकिंग #$id';
  }

  @override
  String get statusRequested => 'अनुरोधित';

  @override
  String get statusAccepted => 'स्वीकृत';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get statusRejected => 'अस्वीकृत';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get workerNotFound => 'कारीगर नहीं मिला';

  @override
  String get changeLanguage => 'भाषा बदलें';

  @override
  String get language => 'भाषा';

  @override
  String get selectLanguage => 'भाषा चुनें';

  @override
  String get settings => 'सेटिंग्स';

  @override
  String get jobPosting => 'काम पोस्ट';

  @override
  String get postAJob => 'काम पोस्ट करें';

  @override
  String get postAJobDesc => 'बताएं आपको क्या काम चाहिए';

  @override
  String get jobTitle => 'काम का शीर्षक';

  @override
  String get jobDescription => 'विवरण';

  @override
  String get estimatedBudget => 'अनुमानित बजट (₹)';

  @override
  String get submitJob => 'काम जमा करें';

  @override
  String get jobPostedSuccess => 'काम सफलतापूर्वक पोस्ट किया गया!';

  @override
  String get fieldRequired => 'यह फ़ील्ड आवश्यक है';

  @override
  String get messages => 'संदेश';

  @override
  String get noConversations => 'अभी तक कोई बातचीत नहीं';

  @override
  String get messagePlaceholder => 'संदेश…';

  @override
  String get send => 'भेजें';

  @override
  String get searchTitle => 'खोज';

  @override
  String get searchHint => 'कारीगर, सेवाएं, क्षेत्र खोजें…';

  @override
  String get searchSuggestions => 'सुझाव';

  @override
  String get noResults => 'कोई कारीगर नहीं मिला';

  @override
  String get tryDifferentKeyword => 'अलग कीवर्ड आज़माएं';

  @override
  String get myProfile => 'मेरी प्रोफ़ाइल';

  @override
  String get editProfile => 'प्रोफ़ाइल संपादित करें';

  @override
  String get saveChanges => 'परिवर्तन सहेजें';

  @override
  String get signOut => 'साइन आउट';

  @override
  String get personalInfo => 'व्यक्तिगत जानकारी';

  @override
  String get professionalInfo => 'पेशेवर जानकारी';

  @override
  String get bio => 'परिचय';

  @override
  String get experienceYears => 'अनुभव के वर्ष';

  @override
  String get serviceArea => 'सेवा क्षेत्र';

  @override
  String get toggleAvailability => 'उपलब्धता बदलें';

  @override
  String get youAreAvailable => 'आप उपलब्ध हैं';

  @override
  String get youAreUnavailable => 'आप उपलब्ध नहीं हैं';

  @override
  String get browseJobs => 'काम देखें';

  @override
  String get myJobs => 'मेरे काम';

  @override
  String get applyForJob => 'इस काम के लिए आवेदन करें';

  @override
  String get coverLetter => 'कवर लेटर (वैकल्पिक)';

  @override
  String get proposedRate => 'आपकी प्रस्तावित दर (₹)';

  @override
  String get submitApplication => 'आवेदन जमा करें';

  @override
  String get applicationSubmitted => 'आवेदन जमा हो गया!';

  @override
  String get noOpenJobs => 'अभी कोई खुला काम नहीं';

  @override
  String get checkBackSoon => 'जल्द वापस देखें — हर रोज नए काम आते हैं!';

  @override
  String get pending => 'लंबित';

  @override
  String get active => 'सक्रिय';

  @override
  String get history => 'इतिहास';

  @override
  String get accept => 'स्वीकार करें';

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get markCompleted => 'पूर्ण के रूप में चिह्नित करें';

  @override
  String get confirmComplete => 'काम पूरा?';

  @override
  String get confirmCompleteMsg => 'पुष्टि करें कि यह काम पूरा हो गया है।';

  @override
  String get yesCompleted => 'हाँ, पूर्ण हुआ';

  @override
  String get contactDetails => 'कारीगर संपर्क विवरण';

  @override
  String get ratePending => 'दर लंबित';

  @override
  String get offers => 'ऑफर';

  @override
  String get offer1Title => 'पहली बुकिंग पर 20% छूट';

  @override
  String get offer1Sub => 'चेकआउट पर कोड WELCOME20 उपयोग करें';

  @override
  String get offer2Title => 'हर रेफरल पर ₹200 कैशबैक';

  @override
  String get offer2Sub => 'अपना कोड शेयर करें, जब वे बुक करें तो कमाएं';

  @override
  String get offer3Title => 'सत्यापित पेशेवर — बैकग्राउंड चेक्ड';

  @override
  String get offer3Sub => 'सभी टॉप-रेटेड कारीगर आईडी सत्यापित हैं';
}
