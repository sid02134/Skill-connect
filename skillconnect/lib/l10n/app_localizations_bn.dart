// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Bengali Bangla (`bn`).
class AppLocalizationsBn extends AppLocalizations {
  AppLocalizationsBn([String locale = 'bn']) : super(locale);

  @override
  String get appTitle => 'স্কিলকানেক্ট';

  @override
  String get tagline => 'আপনার কাছের দক্ষ কর্মী খুঁজুন';

  @override
  String get login => 'লগইন';

  @override
  String get signup => 'সাইন আপ';

  @override
  String get logout => 'লগআউট';

  @override
  String get email => 'ইমেল';

  @override
  String get password => 'পাসওয়ার্ড';

  @override
  String get fullName => 'পুরো নাম';

  @override
  String get phone => 'ফোন';

  @override
  String get address => 'ঠিকানা';

  @override
  String get addressOptional => 'ঠিকানা (ঐচ্ছিক)';

  @override
  String get iAmA => 'আমি...';

  @override
  String get customer => 'গ্রাহক';

  @override
  String get worker => 'কর্মী';

  @override
  String get createAccount => 'অ্যাকাউন্ট তৈরি করুন';

  @override
  String get noAccountSignup => 'অ্যাকাউন্ট নেই? সাইন আপ করুন';

  @override
  String get accountCreated =>
      'অ্যাকাউন্ট সফলভাবে তৈরি হয়েছে! দয়া করে লগইন করুন।';

  @override
  String get home => 'হোম';

  @override
  String get dashboard => 'ড্যাশবোর্ড';

  @override
  String get searchByArea => 'এলাকা দিয়ে খুঁজুন (যেমন, কলকাতা)';

  @override
  String get serviceCategories => 'সেবা বিভাগ';

  @override
  String get noServicesAvailable => 'কোনো সেবা পাওয়া যায়নি';

  @override
  String get retry => 'আবার চেষ্টা করুন';

  @override
  String get workers => 'কর্মীরা';

  @override
  String get noWorkersFound => 'কোনো কর্মী পাওয়া যায়নি';

  @override
  String get adjustFilters => 'ফিল্টার পরিবর্তন করে দেখুন';

  @override
  String get available => 'পাওয়া যায়';

  @override
  String get busy => 'ব্যস্ত';

  @override
  String get currentlyBusy => 'বর্তমানে ব্যস্ত';

  @override
  String yrsExp(int years) {
    return '$years বছরের অভিজ্ঞতা';
  }

  @override
  String reviews(int count) {
    return '$count পর্যালোচনা';
  }

  @override
  String get workerProfile => 'কর্মী প্রোফাইল';

  @override
  String get about => 'সম্পর্কে';

  @override
  String get servicesOffered => 'প্রদত্ত সেবাসমূহ';

  @override
  String get bookNow => 'এখনই বুক করুন';

  @override
  String perHour(String rate) {
    return '₹$rate/ঘণ্টা';
  }

  @override
  String get selectDate => 'তারিখ নির্বাচন করুন *';

  @override
  String get tapToSelectDate => 'তারিখ নির্বাচন করতে ট্যাপ করুন';

  @override
  String get preferredTime => 'পছন্দসই সময় (ঐচ্ছিক)';

  @override
  String get tapToSelectTime => 'সময় নির্বাচন করতে ট্যাপ করুন';

  @override
  String get bookingType => 'বুকিং ধরন';

  @override
  String get oneTime => 'একবার';

  @override
  String get weekly => 'সাপ্তাহিক';

  @override
  String get monthly => 'মাসিক';

  @override
  String get serviceAddress => 'সেবা ঠিকানা';

  @override
  String get notesOptional => 'নোট (ঐচ্ছিক)';

  @override
  String get confirmBooking => 'বুকিং নিশ্চিত করুন';

  @override
  String get creating => 'তৈরি হচ্ছে...';

  @override
  String get pleaseSelectDate => 'দয়া করে তারিখ নির্বাচন করুন';

  @override
  String get bookingCreated => 'বুকিং সফলভাবে তৈরি হয়েছে!';

  @override
  String get myBookings => 'আমার বুকিং';

  @override
  String get profile => 'প্রোফাইল';

  @override
  String get noBookingsYet => 'এখনো কোনো বুকিং নেই';

  @override
  String get bookWorkerFromHome => 'হোম থেকে কর্মী বুক করুন';

  @override
  String get notLoggedIn => 'লগইন হয়নি';

  @override
  String bookingId(int id) {
    return 'বুকিং #$id';
  }

  @override
  String get statusRequested => 'অনুরোধ করা হয়েছে';

  @override
  String get statusAccepted => 'গৃহীত';

  @override
  String get statusCompleted => 'সম্পন্ন';

  @override
  String get statusRejected => 'প্রত্যাখ্যাত';

  @override
  String get statusCancelled => 'বাতিল';

  @override
  String get workerNotFound => 'কর্মী পাওয়া যায়নি';

  @override
  String get changeLanguage => 'ভাষা পরিবর্তন করুন';

  @override
  String get language => 'ভাষা';

  @override
  String get selectLanguage => 'ভাষা নির্বাচন করুন';

  @override
  String get settings => 'সেটিংস';

  @override
  String get jobPosting => 'কাজ পোস্ট';

  @override
  String get postAJob => 'একটি কাজ পোস্ট করুন';

  @override
  String get postAJobDesc => 'আপনার প্রয়োজনীয় কাজের বিবরণ দিন';

  @override
  String get jobTitle => 'কাজের শিরোনাম';

  @override
  String get jobDescription => 'বিবরণ';

  @override
  String get estimatedBudget => 'আনুমানিক বাজেট (₹)';

  @override
  String get submitJob => 'কাজ জমা দিন';

  @override
  String get jobPostedSuccess => 'কাজ সফলভাবে পোস্ট হয়েছে!';

  @override
  String get fieldRequired => 'এই ক্ষেত্রটি প্রয়োজন';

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
