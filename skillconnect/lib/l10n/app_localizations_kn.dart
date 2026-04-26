// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Kannada (`kn`).
class AppLocalizationsKn extends AppLocalizations {
  AppLocalizationsKn([String locale = 'kn']) : super(locale);

  @override
  String get appTitle => 'ಸ್ಕಿಲ್‌ಕನೆಕ್ಟ್';

  @override
  String get tagline => 'ನಿಮ್ಮ ಸಮೀಪದಲ್ಲಿ ಕುಶಲ ಕೆಲಸಗಾರರನ್ನು ಹುಡುಕಿ';

  @override
  String get login => 'ಲಾಗಿನ್';

  @override
  String get signup => 'ಸೈನ್ ಅಪ್';

  @override
  String get logout => 'ಲಾಗ್ ಔಟ್';

  @override
  String get email => 'ಇಮೇಲ್';

  @override
  String get password => 'ಪಾಸ್‌ವರ್ಡ್';

  @override
  String get fullName => 'ಪೂರ್ಣ ಹೆಸರು';

  @override
  String get phone => 'ಫೋನ್';

  @override
  String get address => 'ವಿಳಾಸ';

  @override
  String get addressOptional => 'ವಿಳಾಸ (ಐಚ್ಛಿಕ)';

  @override
  String get iAmA => 'ನಾನು...';

  @override
  String get customer => 'ಗ್ರಾಹಕ';

  @override
  String get worker => 'ಕೆಲಸಗಾರ';

  @override
  String get createAccount => 'ಖಾತೆ ರಚಿಸಿ';

  @override
  String get noAccountSignup => 'ಖಾತೆ ಇಲ್ಲವೇ? ಸೈನ್ ಅಪ್ ಮಾಡಿ';

  @override
  String get accountCreated =>
      'ಖಾತೆ ಯಶಸ್ವಿಯಾಗಿ ರಚಿಸಲಾಗಿದೆ! ದಯವಿಟ್ಟು ಲಾಗಿನ್ ಮಾಡಿ.';

  @override
  String get home => 'ಮುಖಪುಟ';

  @override
  String get dashboard => 'ಡ್ಯಾಶ್‌ಬೋರ್ಡ್';

  @override
  String get searchByArea => 'ಪ್ರದೇಶದ ಮೂಲಕ ಹುಡುಕಿ (ಉದಾ., ಬೆಂಗಳೂರು)';

  @override
  String get serviceCategories => 'ಸೇವಾ ವರ್ಗಗಳು';

  @override
  String get noServicesAvailable => 'ಸೇವೆಗಳು ಲಭ್ಯವಿಲ್ಲ';

  @override
  String get retry => 'ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get workers => 'ಕೆಲಸಗಾರರು';

  @override
  String get noWorkersFound => 'ಕೆಲಸಗಾರರು ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get adjustFilters => 'ಫಿಲ್ಟರ್‌ಗಳನ್ನು ಬದಲಾಯಿಸಿ ಪ್ರಯತ್ನಿಸಿ';

  @override
  String get available => 'ಲಭ್ಯ';

  @override
  String get busy => 'ಬ್ಯುಸಿ';

  @override
  String get currentlyBusy => 'ಪ್ರಸ್ತುತ ಬ್ಯುಸಿ';

  @override
  String yrsExp(int years) {
    return '$years ವರ್ಷಗಳ ಅನುಭವ';
  }

  @override
  String reviews(int count) {
    return '$count ವಿಮರ್ಶೆಗಳು';
  }

  @override
  String get workerProfile => 'ಕೆಲಸಗಾರನ ಪ್ರೊಫೈಲ್';

  @override
  String get about => 'ಕುರಿತು';

  @override
  String get servicesOffered => 'ನೀಡುವ ಸೇವೆಗಳು';

  @override
  String get bookNow => 'ಈಗ ಬುಕ್ ಮಾಡಿ';

  @override
  String perHour(String rate) {
    return '₹$rate/ಗಂಟೆ';
  }

  @override
  String get selectDate => 'ದಿನಾಂಕ ಆಯ್ಕೆಮಾಡಿ *';

  @override
  String get tapToSelectDate => 'ದಿನಾಂಕ ಆಯ್ಕೆ ಮಾಡಲು ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get preferredTime => 'ಇಷ್ಟದ ಸಮಯ (ಐಚ್ಛಿಕ)';

  @override
  String get tapToSelectTime => 'ಸಮಯ ಆಯ್ಕೆ ಮಾಡಲು ಟ್ಯಾಪ್ ಮಾಡಿ';

  @override
  String get bookingType => 'ಬುಕಿಂಗ್ ಪ್ರಕಾರ';

  @override
  String get oneTime => 'ಒಮ್ಮೆ';

  @override
  String get weekly => 'ವಾರಕ್ಕೊಮ್ಮೆ';

  @override
  String get monthly => 'ತಿಂಗಳಿಗೊಮ್ಮೆ';

  @override
  String get serviceAddress => 'ಸೇವಾ ವಿಳಾಸ';

  @override
  String get notesOptional => 'ಟಿಪ್ಪಣಿಗಳು (ಐಚ್ಛಿಕ)';

  @override
  String get confirmBooking => 'ಬುಕಿಂಗ್ ಖಚಿತಪಡಿಸಿ';

  @override
  String get creating => 'ರಚಿಸಲಾಗುತ್ತಿದೆ...';

  @override
  String get pleaseSelectDate => 'ದಯವಿಟ್ಟು ದಿನಾಂಕ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get bookingCreated => 'ಬುಕಿಂಗ್ ಯಶಸ್ವಿಯಾಗಿ ರಚಿಸಲಾಗಿದೆ!';

  @override
  String get myBookings => 'ನನ್ನ ಬುಕಿಂಗ್‌ಗಳು';

  @override
  String get profile => 'ಪ್ರೊಫೈಲ್';

  @override
  String get noBookingsYet => 'ಇನ್ನೂ ಬುಕಿಂಗ್ ಇಲ್ಲ';

  @override
  String get bookWorkerFromHome => 'ಮುಖಪುಟದಿಂದ ಕೆಲಸಗಾರನನ್ನು ಬುಕ್ ಮಾಡಿ';

  @override
  String get notLoggedIn => 'ಲಾಗಿನ್ ಆಗಿಲ್ಲ';

  @override
  String bookingId(int id) {
    return 'ಬುಕಿಂಗ್ #$id';
  }

  @override
  String get statusRequested => 'ವಿನಂತಿಸಲಾಗಿದೆ';

  @override
  String get statusAccepted => 'ಸ್ವೀಕರಿಸಲಾಗಿದೆ';

  @override
  String get statusCompleted => 'ಪೂರ್ಣಗೊಂಡಿದೆ';

  @override
  String get statusRejected => 'ತಿರಸ್ಕರಿಸಲಾಗಿದೆ';

  @override
  String get statusCancelled => 'ರದ್ದುಗೊಂಡಿದೆ';

  @override
  String get workerNotFound => 'ಕೆಲಸಗಾರ ಕಂಡುಬಂದಿಲ್ಲ';

  @override
  String get changeLanguage => 'ಭಾಷೆ ಬದಲಾಯಿಸಿ';

  @override
  String get language => 'ಭಾಷೆ';

  @override
  String get selectLanguage => 'ಭಾಷೆ ಆಯ್ಕೆಮಾಡಿ';

  @override
  String get settings => 'ಸೆಟ್ಟಿಂಗ್‌ಗಳು';

  @override
  String get jobPosting => 'ಕೆಲಸ ಪೋಸ್ಟ್';

  @override
  String get postAJob => 'ಕೆಲಸ ಪೋಸ್ಟ್ ಮಾಡಿ';

  @override
  String get postAJobDesc => 'ನಿಮಗೆ ಬೇಕಾದ ಕೆಲಸವನ್ನು ವಿವರಿಸಿ';

  @override
  String get jobTitle => 'ಕೆಲಸದ ಶೀರ್ಷಿಕೆ';

  @override
  String get jobDescription => 'ವಿವರಣೆ';

  @override
  String get estimatedBudget => 'ಅಂದಾಜು ಬಜೆಟ್ (₹)';

  @override
  String get submitJob => 'ಕೆಲಸ ಸಲ್ಲಿಸಿ';

  @override
  String get jobPostedSuccess => 'ಕೆಲಸ ಯಶಸ್ವಿಯಾಗಿ ಪೋಸ್ಟ್ ಆಗಿದೆ!';

  @override
  String get fieldRequired => 'ಈ ಕ್ಷೇತ್ರ ಅಗತ್ಯವಿದೆ';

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
