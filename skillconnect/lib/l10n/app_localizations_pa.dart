// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Panjabi Punjabi (`pa`).
class AppLocalizationsPa extends AppLocalizations {
  AppLocalizationsPa([String locale = 'pa']) : super(locale);

  @override
  String get appTitle => 'ਸਕਿੱਲਕਨੈਕਟ';

  @override
  String get tagline => 'ਆਪਣੇ ਨੇੜੇ ਹੁਨਰਮੰਦ ਕਾਮੇ ਲੱਭੋ';

  @override
  String get login => 'ਲੌਗਿਨ';

  @override
  String get signup => 'ਸਾਈਨ ਅੱਪ';

  @override
  String get logout => 'ਲੌਗਆਊਟ';

  @override
  String get email => 'ਈਮੇਲ';

  @override
  String get password => 'ਪਾਸਵਰਡ';

  @override
  String get fullName => 'ਪੂਰਾ ਨਾਮ';

  @override
  String get phone => 'ਫ਼ੋਨ';

  @override
  String get address => 'ਪਤਾ';

  @override
  String get addressOptional => 'ਪਤਾ (ਵਿਕਲਪਿਕ)';

  @override
  String get iAmA => 'ਮੈਂ ਹਾਂ...';

  @override
  String get customer => 'ਗ੍ਰਾਹਕ';

  @override
  String get worker => 'ਕਾਮਾ';

  @override
  String get createAccount => 'ਖਾਤਾ ਬਣਾਓ';

  @override
  String get noAccountSignup => 'ਖਾਤਾ ਨਹੀਂ? ਸਾਈਨ ਅੱਪ ਕਰੋ';

  @override
  String get accountCreated =>
      'ਖਾਤਾ ਸਫਲਤਾਪੂਰਵਕ ਬਣਾਇਆ ਗਿਆ! ਕਿਰਪਾ ਕਰਕੇ ਲੌਗਿਨ ਕਰੋ.';

  @override
  String get home => 'ਹੋਮ';

  @override
  String get dashboard => 'ਡੈਸ਼ਬੋਰਡ';

  @override
  String get searchByArea => 'ਖੇਤਰ ਦੁਆਰਾ ਖੋਜੋ (ਉਦਾ., ਅੰਮ੍ਰਿਤਸਰ)';

  @override
  String get serviceCategories => 'ਸੇਵਾ ਸ਼੍ਰੇਣੀਆਂ';

  @override
  String get noServicesAvailable => 'ਕੋਈ ਸੇਵਾ ਉਪਲਬਧ ਨਹੀਂ';

  @override
  String get retry => 'ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ';

  @override
  String get workers => 'ਕਾਮੇ';

  @override
  String get noWorkersFound => 'ਕੋਈ ਕਾਮਾ ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get adjustFilters => 'ਫਿਲਟਰ ਬਦਲ ਕੇ ਦੇਖੋ';

  @override
  String get available => 'ਉਪਲਬਧ';

  @override
  String get busy => 'ਰੁੱਝਿਆ';

  @override
  String get currentlyBusy => 'ਇਸ ਵੇਲੇ ਰੁੱਝਿਆ';

  @override
  String yrsExp(int years) {
    return '$years ਸਾਲ ਤਜ਼ਰਬਾ';
  }

  @override
  String reviews(int count) {
    return '$count ਸਮੀਖਿਆਵਾਂ';
  }

  @override
  String get workerProfile => 'ਕਾਮੇ ਦਾ ਪ੍ਰੋਫਾਈਲ';

  @override
  String get about => 'ਬਾਰੇ';

  @override
  String get servicesOffered => 'ਦਿੱਤੀਆਂ ਜਾਣ ਵਾਲੀਆਂ ਸੇਵਾਵਾਂ';

  @override
  String get bookNow => 'ਹੁਣੇ ਬੁੱਕ ਕਰੋ';

  @override
  String perHour(String rate) {
    return '₹$rate/ਘੰਟਾ';
  }

  @override
  String get selectDate => 'ਤਾਰੀਖ਼ ਚੁਣੋ *';

  @override
  String get tapToSelectDate => 'ਤਾਰੀਖ਼ ਚੁਣਨ ਲਈ ਟੈਪ ਕਰੋ';

  @override
  String get preferredTime => 'ਪਸੰਦੀਦਾ ਸਮਾਂ (ਵਿਕਲਪਿਕ)';

  @override
  String get tapToSelectTime => 'ਸਮਾਂ ਚੁਣਨ ਲਈ ਟੈਪ ਕਰੋ';

  @override
  String get bookingType => 'ਬੁਕਿੰਗ ਕਿਸਮ';

  @override
  String get oneTime => 'ਇੱਕ ਵਾਰ';

  @override
  String get weekly => 'ਹਫ਼ਤਾਵਾਰੀ';

  @override
  String get monthly => 'ਮਹੀਨਾਵਾਰੀ';

  @override
  String get serviceAddress => 'ਸੇਵਾ ਪਤਾ';

  @override
  String get notesOptional => 'ਨੋਟਸ (ਵਿਕਲਪਿਕ)';

  @override
  String get confirmBooking => 'ਬੁਕਿੰਗ ਪੁਸ਼ਟੀ ਕਰੋ';

  @override
  String get creating => 'ਬਣਾ ਰਹੇ ਹਾਂ...';

  @override
  String get pleaseSelectDate => 'ਕਿਰਪਾ ਕਰਕੇ ਤਾਰੀਖ਼ ਚੁਣੋ';

  @override
  String get bookingCreated => 'ਬੁਕਿੰਗ ਸਫਲਤਾਪੂਰਵਕ ਬਣਾਈ ਗਈ!';

  @override
  String get myBookings => 'ਮੇਰੀ ਬੁਕਿੰਗ';

  @override
  String get profile => 'ਪ੍ਰੋਫਾਈਲ';

  @override
  String get noBookingsYet => 'ਅਜੇ ਕੋਈ ਬੁਕਿੰਗ ਨਹੀਂ';

  @override
  String get bookWorkerFromHome => 'ਹੋਮ ਤੋਂ ਕਾਮਾ ਬੁੱਕ ਕਰੋ';

  @override
  String get notLoggedIn => 'ਲੌਗਿਨ ਨਹੀਂ';

  @override
  String bookingId(int id) {
    return 'ਬੁਕਿੰਗ #$id';
  }

  @override
  String get statusRequested => 'ਬੇਨਤੀ ਕੀਤੀ';

  @override
  String get statusAccepted => 'ਮਨਜ਼ੂਰ';

  @override
  String get statusCompleted => 'ਪੂਰੀ';

  @override
  String get statusRejected => 'ਰੱਦ ਕੀਤੀ';

  @override
  String get statusCancelled => 'ਰੱਦ';

  @override
  String get workerNotFound => 'ਕਾਮਾ ਨਹੀਂ ਮਿਲਿਆ';

  @override
  String get changeLanguage => 'ਭਾਸ਼ਾ ਬਦਲੋ';

  @override
  String get language => 'ਭਾਸ਼ਾ';

  @override
  String get selectLanguage => 'ਭਾਸ਼ਾ ਚੁਣੋ';

  @override
  String get settings => 'ਸੈਟਿੰਗਾਂ';

  @override
  String get jobPosting => 'ਨੌਕਰੀ ਪੋਸਟ';

  @override
  String get postAJob => 'ਨੌਕਰੀ ਪੋਸਟ ਕਰੋ';

  @override
  String get postAJobDesc => 'ਤੁਹਾਨੂੰ ਲੋੜੀਂਦੇ ਕੰਮ ਦਾ ਵਰਣਨ ਕਰੋ';

  @override
  String get jobTitle => 'ਨੌਕਰੀ ਸਿਰਲੇਖ';

  @override
  String get jobDescription => 'ਵੇਰਵਾ';

  @override
  String get estimatedBudget => 'ਅੰਦਾਜ਼ਨ ਬਜਟ (₹)';

  @override
  String get submitJob => 'ਨੌਕਰੀ ਜਮ੍ਹਾਂ ਕਰੋ';

  @override
  String get jobPostedSuccess => 'ਨੌਕਰੀ ਸਫਲਤਾਪੂਰਵਕ ਪੋਸਟ ਕੀਤੀ ਗਈ!';

  @override
  String get fieldRequired => 'ਇਹ ਖੇਤਰ ਲੋੜੀਂਦਾ ਹੈ';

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
