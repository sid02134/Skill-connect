// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'SkillConnect';

  @override
  String get tagline => 'Find skilled workers near you';

  @override
  String get login => 'Login';

  @override
  String get signup => 'Sign Up';

  @override
  String get logout => 'Logout';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get addressOptional => 'Address (optional)';

  @override
  String get iAmA => 'I am a...';

  @override
  String get customer => 'Customer';

  @override
  String get worker => 'Worker';

  @override
  String get createAccount => 'Create Account';

  @override
  String get noAccountSignup => 'Don\'t have an account? Sign Up';

  @override
  String get accountCreated => 'Account created successfully! Please login.';

  @override
  String get home => 'Home';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get searchByArea => 'Search workers, services…';

  @override
  String get serviceCategories => 'Service Categories';

  @override
  String get noServicesAvailable => 'No services available';

  @override
  String get retry => 'Retry';

  @override
  String get workers => 'Workers';

  @override
  String get noWorkersFound => 'No workers found';

  @override
  String get adjustFilters => 'Try adjusting your search filters';

  @override
  String get available => 'Available';

  @override
  String get busy => 'Busy';

  @override
  String get currentlyBusy => 'Currently Busy';

  @override
  String yrsExp(int years) {
    return '$years yrs exp';
  }

  @override
  String reviews(int count) {
    return '$count reviews';
  }

  @override
  String get workerProfile => 'Worker Profile';

  @override
  String get about => 'About';

  @override
  String get servicesOffered => 'Services Offered';

  @override
  String get bookNow => 'Book Now';

  @override
  String perHour(String rate) {
    return '₹$rate/hr';
  }

  @override
  String get selectDate => 'Select Date *';

  @override
  String get tapToSelectDate => 'Tap to select date';

  @override
  String get preferredTime => 'Preferred Time (optional)';

  @override
  String get tapToSelectTime => 'Tap to select time';

  @override
  String get bookingType => 'Booking Type';

  @override
  String get oneTime => 'One Time';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get serviceAddress => 'Service Address';

  @override
  String get notesOptional => 'Notes (optional)';

  @override
  String get confirmBooking => 'Confirm Booking';

  @override
  String get creating => 'Creating...';

  @override
  String get pleaseSelectDate => 'Please select a date';

  @override
  String get bookingCreated => 'Booking created successfully!';

  @override
  String get myBookings => 'My Bookings';

  @override
  String get profile => 'Profile';

  @override
  String get noBookingsYet => 'No bookings yet';

  @override
  String get bookWorkerFromHome => 'Book a worker from the Home screen';

  @override
  String get notLoggedIn => 'Not logged in';

  @override
  String bookingId(int id) {
    return 'Booking #$id';
  }

  @override
  String get statusRequested => 'Requested';

  @override
  String get statusAccepted => 'Accepted';

  @override
  String get statusCompleted => 'Completed';

  @override
  String get statusRejected => 'Rejected';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get workerNotFound => 'Worker not found';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Select Language';

  @override
  String get settings => 'Settings';

  @override
  String get jobPosting => 'Job Posting';

  @override
  String get postAJob => 'Post a Job';

  @override
  String get postAJobDesc => 'Describe the work you need done';

  @override
  String get jobTitle => 'Job Title';

  @override
  String get jobDescription => 'Description';

  @override
  String get estimatedBudget => 'Estimated Budget (₹)';

  @override
  String get submitJob => 'Submit Job';

  @override
  String get jobPostedSuccess => 'Job posted successfully!';

  @override
  String get fieldRequired => 'This field is required';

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
