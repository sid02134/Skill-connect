// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'സ്‌കിൽ‌കണക്ട്';

  @override
  String get tagline => 'നിങ്ങളുടെ സമീപത്തുള്ള വിദഗ്ദ്ധ തൊഴിലാളികളെ കണ്ടെത്തുക';

  @override
  String get login => 'ലോഗിൻ';

  @override
  String get signup => 'സൈൻ അപ്പ്';

  @override
  String get logout => 'ലോഗ്ഔട്ട്';

  @override
  String get email => 'ഇമെയിൽ';

  @override
  String get password => 'പാസ്‌വേഡ്';

  @override
  String get fullName => 'മുഴുവൻ പേര്';

  @override
  String get phone => 'ഫോൺ';

  @override
  String get address => 'വിലാസം';

  @override
  String get addressOptional => 'വിലാസം (ഓപ്ഷണൽ)';

  @override
  String get iAmA => 'ഞാൻ...';

  @override
  String get customer => 'ഉപഭോക്താവ്';

  @override
  String get worker => 'തൊഴിലാളി';

  @override
  String get createAccount => 'അക്കൗണ്ട് സൃഷ്ടിക്കുക';

  @override
  String get noAccountSignup => 'അക്കൗണ്ട് ഇല്ലേ? സൈൻ അപ്പ് ചെയ്യുക';

  @override
  String get accountCreated =>
      'അക്കൗണ്ട് വിജയകരമായി സൃഷ്ടിച്ചു! ദയവായി ലോഗിൻ ചെയ്യുക.';

  @override
  String get home => 'ഹോം';

  @override
  String get dashboard => 'ഡാഷ്‌ബോർഡ്';

  @override
  String get searchByArea => 'പ്രദേശം അനുസരിച്ച് തിരയുക (ഉദാ., കൊച്ചി)';

  @override
  String get serviceCategories => 'സേവന വിഭാഗങ്ങൾ';

  @override
  String get noServicesAvailable => 'സേവനങ്ങൾ ലഭ്യമല്ല';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get workers => 'തൊഴിലാളികൾ';

  @override
  String get noWorkersFound => 'തൊഴിലാളികളെ കണ്ടെത്തിയില്ല';

  @override
  String get adjustFilters => 'ഫിൽട്ടറുകൾ മാറ്റി ശ്രമിക്കുക';

  @override
  String get available => 'ലഭ്യമാണ്';

  @override
  String get busy => 'തിരക്കിലാണ്';

  @override
  String get currentlyBusy => 'ഇപ്പോൾ തിരക്കിലാണ്';

  @override
  String yrsExp(int years) {
    return '$years വർഷം അനുഭവം';
  }

  @override
  String reviews(int count) {
    return '$count അവലോകനങ്ങൾ';
  }

  @override
  String get workerProfile => 'തൊഴിലാളി പ്രൊഫൈൽ';

  @override
  String get about => 'കുറിച്ച്';

  @override
  String get servicesOffered => 'നൽകുന്ന സേവനങ്ങൾ';

  @override
  String get bookNow => 'ഇപ്പോൾ ബുക്ക് ചെയ്യുക';

  @override
  String perHour(String rate) {
    return '₹$rate/മണിക്കൂർ';
  }

  @override
  String get selectDate => 'തീയതി തിരഞ്ഞെടുക്കുക *';

  @override
  String get tapToSelectDate => 'തീയതി തിരഞ്ഞെടുക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get preferredTime => 'ഇഷ്ടമുള്ള സമയം (ഓപ്ഷണൽ)';

  @override
  String get tapToSelectTime => 'സമയം തിരഞ്ഞെടുക്കാൻ ടാപ്പ് ചെയ്യുക';

  @override
  String get bookingType => 'ബുക്കിംഗ് തരം';

  @override
  String get oneTime => 'ഒരു തവണ';

  @override
  String get weekly => 'ആഴ്ചയിൽ';

  @override
  String get monthly => 'മാസത്തിൽ';

  @override
  String get serviceAddress => 'സേവന വിലാസം';

  @override
  String get notesOptional => 'കുറിപ്പുകൾ (ഓപ്ഷണൽ)';

  @override
  String get confirmBooking => 'ബുക്കിംഗ് സ്ഥിരീകരിക്കുക';

  @override
  String get creating => 'സൃഷ്ടിക്കുന്നു...';

  @override
  String get pleaseSelectDate => 'ദയവായി തീയതി തിരഞ്ഞെടുക്കുക';

  @override
  String get bookingCreated => 'ബുക്കിംഗ് വിജയകരമായി സൃഷ്ടിച്ചു!';

  @override
  String get myBookings => 'എന്റെ ബുക്കിംഗുകൾ';

  @override
  String get profile => 'പ്രൊഫൈൽ';

  @override
  String get noBookingsYet => 'ഇതുവരെ ബുക്കിംഗുകൾ ഇല്ല';

  @override
  String get bookWorkerFromHome => 'ഹോമിൽ നിന്ന് തൊഴിലാളിയെ ബുക്ക് ചെയ്യുക';

  @override
  String get notLoggedIn => 'ലോഗിൻ ചെയ്‌തിട്ടില്ല';

  @override
  String bookingId(int id) {
    return 'ബുക്കിംഗ് #$id';
  }

  @override
  String get statusRequested => 'അഭ്യർത്ഥിച്ചു';

  @override
  String get statusAccepted => 'സ്വീകരിച്ചു';

  @override
  String get statusCompleted => 'പൂർത്തിയായി';

  @override
  String get statusRejected => 'നിരസിച്ചു';

  @override
  String get statusCancelled => 'റദ്ദാക്കി';

  @override
  String get workerNotFound => 'തൊഴിലാളിയെ കണ്ടെത്തിയില്ല';

  @override
  String get changeLanguage => 'ഭാഷ മാറ്റുക';

  @override
  String get language => 'ഭാഷ';

  @override
  String get selectLanguage => 'ഭാഷ തിരഞ്ഞെടുക്കുക';

  @override
  String get settings => 'ക്രമീകരണങ്ങൾ';

  @override
  String get jobPosting => 'ജോലി പോസ്റ്റ്';

  @override
  String get postAJob => 'ഒരു ജോലി പോസ്റ്റ് ചെയ്യുക';

  @override
  String get postAJobDesc => 'നിങ്ങൾക്ക് ആവശ്യമായ ജോലി വിവരിക്കുക';

  @override
  String get jobTitle => 'ജോലി ശീർഷകം';

  @override
  String get jobDescription => 'വിവരണം';

  @override
  String get estimatedBudget => 'അനുമാനിക്കുന്ന ബജറ്റ് (₹)';

  @override
  String get submitJob => 'ജോലി സമർപ്പിക്കുക';

  @override
  String get jobPostedSuccess => 'ജോലി വിജയകരമായി പോസ്റ്റ് ചെയ്‌തു!';

  @override
  String get fieldRequired => 'ഈ ഫീൽഡ് ആവശ്യമാണ്';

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
