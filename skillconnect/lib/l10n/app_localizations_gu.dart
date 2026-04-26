// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appTitle => 'સ્કિલકનેક્ટ';

  @override
  String get tagline => 'તમારી નજીકના કુશળ કામદારો શોધો';

  @override
  String get login => 'લૉગિન';

  @override
  String get signup => 'સાઇન અપ';

  @override
  String get logout => 'લૉગઆઉટ';

  @override
  String get email => 'ઇમેઇલ';

  @override
  String get password => 'પાસવર્ડ';

  @override
  String get fullName => 'પૂરું નામ';

  @override
  String get phone => 'ફોન';

  @override
  String get address => 'સરનામું';

  @override
  String get addressOptional => 'સરનામું (વૈકલ્પિક)';

  @override
  String get iAmA => 'હું છું...';

  @override
  String get customer => 'ગ્રાહક';

  @override
  String get worker => 'કામદાર';

  @override
  String get createAccount => 'એકાઉન્ટ બનાવો';

  @override
  String get noAccountSignup => 'એકાઉન્ટ નથી? સાઇન અપ કરો';

  @override
  String get accountCreated =>
      'એકાઉન્ટ સફળતાપૂર્વક બનાવ્યું! કૃપા કરીને લૉગિન કરો.';

  @override
  String get home => 'હોમ';

  @override
  String get dashboard => 'ડેશબોર્ડ';

  @override
  String get searchByArea => 'વિસ્તાર દ્વારા શોધો (દા.ત., અમદાવાદ)';

  @override
  String get serviceCategories => 'સેવા શ્રેણીઓ';

  @override
  String get noServicesAvailable => 'કોઈ સેવા ઉપલબ્ધ નથી';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get workers => 'કામદારો';

  @override
  String get noWorkersFound => 'કોઈ કામદાર મળ્યા નથી';

  @override
  String get adjustFilters => 'ફિલ્ટર બદલીને જુઓ';

  @override
  String get available => 'ઉપલબ્ધ';

  @override
  String get busy => 'વ્યસ્ત';

  @override
  String get currentlyBusy => 'હાલમાં વ્યસ્ત';

  @override
  String yrsExp(int years) {
    return '$years વર્ષનો અનુભવ';
  }

  @override
  String reviews(int count) {
    return '$count સમીક્ષાઓ';
  }

  @override
  String get workerProfile => 'કામદાર પ્રોફાઇલ';

  @override
  String get about => 'વિશે';

  @override
  String get servicesOffered => 'આપેલી સેવાઓ';

  @override
  String get bookNow => 'હવે બુક કરો';

  @override
  String perHour(String rate) {
    return '₹$rate/કલાક';
  }

  @override
  String get selectDate => 'તારીખ પસંદ કરો *';

  @override
  String get tapToSelectDate => 'તારીખ પસંદ કરવા ટેપ કરો';

  @override
  String get preferredTime => 'પસંદગીનો સમય (વૈકલ્પિક)';

  @override
  String get tapToSelectTime => 'સમય પસંદ કરવા ટેપ કરો';

  @override
  String get bookingType => 'બુકિંગ પ્રકાર';

  @override
  String get oneTime => 'એક વખત';

  @override
  String get weekly => 'સાપ્તાહિક';

  @override
  String get monthly => 'માસિક';

  @override
  String get serviceAddress => 'સેવા સરનામું';

  @override
  String get notesOptional => 'નોંધ (વૈકલ્પિક)';

  @override
  String get confirmBooking => 'બુકિંગ પુષ્ટિ કરો';

  @override
  String get creating => 'બનાવી રહ્યા છીએ...';

  @override
  String get pleaseSelectDate => 'કૃપા કરીને તારીખ પસંદ કરો';

  @override
  String get bookingCreated => 'બુકિંગ સફળતાપૂર્વક બનાવ્યું!';

  @override
  String get myBookings => 'મારી બુકિંગ';

  @override
  String get profile => 'પ્રોફાઇલ';

  @override
  String get noBookingsYet => 'હજી સુધી કોઈ બુકિંગ નથી';

  @override
  String get bookWorkerFromHome => 'હોમ સ્ક્રીનથી કામદાર બુક કરો';

  @override
  String get notLoggedIn => 'લૉગિન નથી';

  @override
  String bookingId(int id) {
    return 'બુકિંગ #$id';
  }

  @override
  String get statusRequested => 'વિનંતી કરેલ';

  @override
  String get statusAccepted => 'સ્વીકૃત';

  @override
  String get statusCompleted => 'પૂર્ણ';

  @override
  String get statusRejected => 'નકારેલ';

  @override
  String get statusCancelled => 'રદ';

  @override
  String get workerNotFound => 'કામદાર મળ્યા નથી';

  @override
  String get changeLanguage => 'ભાષા બદલો';

  @override
  String get language => 'ભાષા';

  @override
  String get selectLanguage => 'ભાષા પસંદ કરો';

  @override
  String get settings => 'સેટિંગ્સ';

  @override
  String get jobPosting => 'જોબ પોસ્ટિંગ';

  @override
  String get postAJob => 'જોબ પોસ્ટ કરો';

  @override
  String get postAJobDesc => 'તમને જોઈતા કામનું વર્ણન કરો';

  @override
  String get jobTitle => 'જોબ શીર્ષક';

  @override
  String get jobDescription => 'વર્ણન';

  @override
  String get estimatedBudget => 'અંદાજિત બજેટ (₹)';

  @override
  String get submitJob => 'જોબ સબમિટ કરો';

  @override
  String get jobPostedSuccess => 'જોબ સફળતાપૂર્વક પોસ્ટ કરાઈ!';

  @override
  String get fieldRequired => 'આ ફીલ્ડ જરૂરી છે';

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
