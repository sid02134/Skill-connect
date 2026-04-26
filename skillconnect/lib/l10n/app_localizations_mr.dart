// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appTitle => 'स्किलकनेक्ट';

  @override
  String get tagline => 'तुमच्या जवळचे कुशल कामगार शोधा';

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
  String get fullName => 'पूर्ण नाव';

  @override
  String get phone => 'फोन';

  @override
  String get address => 'पत्ता';

  @override
  String get addressOptional => 'पत्ता (ऐच्छिक)';

  @override
  String get iAmA => 'मी आहे...';

  @override
  String get customer => 'ग्राहक';

  @override
  String get worker => 'कामगार';

  @override
  String get createAccount => 'खाते तयार करा';

  @override
  String get noAccountSignup => 'खाते नाही? साइन अप करा';

  @override
  String get accountCreated => 'खाते यशस्वीरित्या तयार झाले! कृपया लॉगिन करा.';

  @override
  String get home => 'होम';

  @override
  String get dashboard => 'डॅशबोर्ड';

  @override
  String get searchByArea => 'क्षेत्रानुसार शोधा (उदा., पुणे)';

  @override
  String get serviceCategories => 'सेवा श्रेण्या';

  @override
  String get noServicesAvailable => 'कोणतीही सेवा उपलब्ध नाही';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get workers => 'कामगार';

  @override
  String get noWorkersFound => 'कोणताही कामगार सापडला नाही';

  @override
  String get adjustFilters => 'तुमचे फिल्टर बदलून पहा';

  @override
  String get available => 'उपलब्ध';

  @override
  String get busy => 'व्यस्त';

  @override
  String get currentlyBusy => 'सध्या व्यस्त';

  @override
  String yrsExp(int years) {
    return '$years वर्षे अनुभव';
  }

  @override
  String reviews(int count) {
    return '$count पुनरावलोकने';
  }

  @override
  String get workerProfile => 'कामगार प्रोफाइल';

  @override
  String get about => 'माहिती';

  @override
  String get servicesOffered => 'दिल्या जाणाऱ्या सेवा';

  @override
  String get bookNow => 'आता बुक करा';

  @override
  String perHour(String rate) {
    return '₹$rate/तास';
  }

  @override
  String get selectDate => 'तारीख निवडा *';

  @override
  String get tapToSelectDate => 'तारीख निवडण्यासाठी टॅप करा';

  @override
  String get preferredTime => 'पसंतीचा वेळ (ऐच्छिक)';

  @override
  String get tapToSelectTime => 'वेळ निवडण्यासाठी टॅप करा';

  @override
  String get bookingType => 'बुकिंग प्रकार';

  @override
  String get oneTime => 'एकदा';

  @override
  String get weekly => 'साप्ताहिक';

  @override
  String get monthly => 'मासिक';

  @override
  String get serviceAddress => 'सेवा पत्ता';

  @override
  String get notesOptional => 'नोट्स (ऐच्छिक)';

  @override
  String get confirmBooking => 'बुकिंगची पुष्टी करा';

  @override
  String get creating => 'तयार करत आहे...';

  @override
  String get pleaseSelectDate => 'कृपया तारीख निवडा';

  @override
  String get bookingCreated => 'बुकिंग यशस्वीरित्या तयार झाली!';

  @override
  String get myBookings => 'माझ्या बुकिंग';

  @override
  String get profile => 'प्रोफाइल';

  @override
  String get noBookingsYet => 'अजून कोणतीही बुकिंग नाही';

  @override
  String get bookWorkerFromHome => 'होम स्क्रीनवरून कामगार बुक करा';

  @override
  String get notLoggedIn => 'लॉगिन नाही';

  @override
  String bookingId(int id) {
    return 'बुकिंग #$id';
  }

  @override
  String get statusRequested => 'विनंती केली';

  @override
  String get statusAccepted => 'स्वीकृत';

  @override
  String get statusCompleted => 'पूर्ण';

  @override
  String get statusRejected => 'नाकारले';

  @override
  String get statusCancelled => 'रद्द';

  @override
  String get workerNotFound => 'कामगार सापडला नाही';

  @override
  String get changeLanguage => 'भाषा बदला';

  @override
  String get language => 'भाषा';

  @override
  String get selectLanguage => 'भाषा निवडा';

  @override
  String get settings => 'सेटिंग्ज';

  @override
  String get jobPosting => 'जॉब पोस्टिंग';

  @override
  String get postAJob => 'जॉब पोस्ट करा';

  @override
  String get postAJobDesc => 'तुम्हाला हवे असलेले काम सांगा';

  @override
  String get jobTitle => 'जॉब शीर्षक';

  @override
  String get jobDescription => 'वर्णन';

  @override
  String get estimatedBudget => 'अंदाजित बजेट (₹)';

  @override
  String get submitJob => 'जॉब सबमिट करा';

  @override
  String get jobPostedSuccess => 'जॉब यशस्वीरित्या पोस्ट झाली!';

  @override
  String get fieldRequired => 'हे फील्ड आवश्यक आहे';

  @override
  String get messages => 'Messages';

  @override
  String get noConversations => 'No conversations yet';

  @override
  String get messagePlaceholder => 'Message…';

  @override
  String get send => 'Send';

  @override
  String get searchTitle => 'Search';

  @override
  String get searchHint => 'Search workers, services, areas…';

  @override
  String get searchSuggestions => 'Suggestions';

  @override
  String get noResults => 'No workers found';

  @override
  String get tryDifferentKeyword => 'Try a different keyword';

  @override
  String get myProfile => 'My Profile';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get signOut => 'Sign Out';

  @override
  String get personalInfo => 'Personal Info';

  @override
  String get professionalInfo => 'Professional Info';

  @override
  String get bio => 'Bio';

  @override
  String get experienceYears => 'Years of Experience';

  @override
  String get serviceArea => 'Service Area';

  @override
  String get toggleAvailability => 'Toggle Availability';

  @override
  String get youAreAvailable => 'You are available';

  @override
  String get youAreUnavailable => 'You are unavailable';

  @override
  String get browseJobs => 'Browse Jobs';

  @override
  String get myJobs => 'My Jobs';

  @override
  String get applyForJob => 'Apply for this Job';

  @override
  String get coverLetter => 'Cover Letter (optional)';

  @override
  String get proposedRate => 'Your Proposed Rate (₹)';

  @override
  String get submitApplication => 'Submit Application';

  @override
  String get applicationSubmitted => 'Application submitted!';

  @override
  String get noOpenJobs => 'No open jobs right now';

  @override
  String get checkBackSoon => 'Check back soon — new jobs are posted daily!';

  @override
  String get pending => 'Pending';

  @override
  String get active => 'Active';

  @override
  String get history => 'History';

  @override
  String get accept => 'Accept';

  @override
  String get decline => 'Decline';

  @override
  String get markCompleted => 'Mark as Completed';

  @override
  String get confirmComplete => 'Complete Job?';

  @override
  String get confirmCompleteMsg => 'Confirm that this job has been completed.';

  @override
  String get yesCompleted => 'Yes, Completed';

  @override
  String get contactDetails => 'Worker Contact Details';

  @override
  String get ratePending => 'Rate pending';

  @override
  String get offers => 'Offers';

  @override
  String get offer1Title => '20% OFF Your First Booking';

  @override
  String get offer1Sub => 'Use code WELCOME20 at checkout';

  @override
  String get offer2Title => '₹200 Cashback For Every Referral';

  @override
  String get offer2Sub => 'Share your code, earn when they book';

  @override
  String get offer3Title => 'Verified Pros Background Checked';

  @override
  String get offer3Sub => 'All top-rated workers are ID verified';
}
