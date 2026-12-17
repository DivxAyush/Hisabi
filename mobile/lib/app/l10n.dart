import '../domain/models.dart';

class HisabiStrings {
  const HisabiStrings(this.locale);

  final AppLocale locale;

  String _pick(String rh, String hi, String en) {
    switch (locale) {
      case AppLocale.romanHindi:
        return rh;
      case AppLocale.hindi:
        return hi;
      case AppLocale.english:
        return en;
    }
  }

  String get appName => 'Hisabi';
  String get tagline => 'Apni Dukaan. Apna Hisaab.';
  String get welcomeSubtitle => _pick(
        'Udhar likhein, payment jodein aur baaki dekhein.',
        'उधार लिखें, पेमेंट जोड़ें और बाकी देखें।',
        'Record credit, add payments and see what is left.',
      );
  String get offlineReadyNote => _pick(
        'Bina internet bhi shuru kar sakte hain.',
        'बिना इंटरनेट भी शुरू कर सकते हैं।',
        'You can start without internet.',
      );
  String get createShopCta => _pick('Dukaan banayein', 'दुकान बनाएँ', 'Create shop');
  String get restoreBookCta => _pick(
        'Purana hisaab wapas laayein',
        'पुराना हिसाब वापस लाएँ',
        'Restore my ledger',
      );
  String get loadingBook => _pick(
        'Hisaab khul raha hai…',
        'हिसाब खुल रहा है…',
        'Opening your ledger…',
      );

  // Setup S03
  String get shopSetupTitle => _pick('Apni dukaan', 'अपनी दुकान', 'Your shop');
  String get shopNameLabel => _pick('Dukaan ka naam', 'दुकान का नाम', 'Shop name');
  String get shopNameExample => 'Gupta General Store';
  String get ownerNameLabel => _pick('Malik ka naam', 'मालिक का नाम', 'Owner name');
  String get moreDetails => _pick('Aur jaankari', 'और जानकारी', 'More details');
  String get startCta => _pick('Shuru karein', 'शुरू करें', 'Start');
  String get shopSaveFailed => _pick(
        'Dukaan save nahi hui',
        'दुकान सेव नहीं हुई',
        'Could not save shop',
      );
  String get onlyOnPhoneBanner => _pick(
        'Abhi sirf is phone par hai · Recovery on karein',
        'अभी सिर्फ़ इस फ़ोन पर है · रिकवरी चालू करें',
        'Only on this phone · Turn on recovery',
      );

  // Nav tabs
  String get tabHome => 'Home';
  String get tabCustomers => _pick('Customers', 'ग्राहक', 'Customers');
  String get tabReports => _pick('Reports', 'रिपोर्ट', 'Reports');
  String get tabSettings => _pick('Settings', 'सेटिंग्स', 'Settings');

  // Home S06
  String get outstandingNow => _pick('Abhi ka total baaki', 'अभी का कुल बकाया', 'Outstanding now');
  String get gaveCredit => _pick('Udhar diya', 'उधार दिया', 'Gave credit');
  String get receivedPayment => _pick('Paisa mila', 'पैसा मिला', 'Received payment');
  String get periodToday => _pick('Aaj', 'आज', 'Today');
  String get periodMonth => _pick('Is mahine', 'इस महीने', 'This month');
  String get periodAll => _pick('Ab tak', 'अब तक', 'All time');
  String get recentCustomers => _pick('Haal ke customers', 'हाल के ग्राहक', 'Recent customers');
  String get seeAll => _pick('Sab dekhein', 'सभी देखें', 'See all');
  String get newCustomer => _pick('Naya customer', 'नया ग्राहक', 'Add customer');
  String get firstCreditPrompt => _pick('Pehla udhar likhein', 'पहला उधार लिखें', 'Record first credit');
  String get allClearPrompt => _pick('Sabka hisaab clear hai', 'सबका हिसाब पूरा हो गया', 'Everyone is settled');
  String get seeFullReport => _pick('Poori report dekhein', 'पूरी रिपोर्ट देखें', 'Full report');

  String summaryCounts(int pending, int overdue) => _pick(
        '$pending customers · $overdue overdue',
        '$pending ग्राहक · $overdue बाकी समय से ऊपर',
        '$pending customers · $overdue overdue',
      );

  // Picker S07
  String get whoGaveCredit => _pick('Kisko udhar diya?', 'किसको उधार दिया?', 'Who did you give credit to?');
  String get whoPaid => _pick('Kis se paisa mila?', 'किससे पैसा मिला?', 'Who paid you?');
  String get searchNameHint => _pick('Naam ya number dhoondhein', 'नाम या नंबर खोजें', 'Search name or phone');
  String addNamedPerson(String name) => _pick(
        "+ '$name' ko jodein",
        "+ '$name' को जोड़ें",
        "+ Add '$name'",
      );

  // Customers S08 / S09
  String get filterPending => _pick('Baaki', 'बाकी', 'Pending');
  String get filterSettled => _pick('Settled', 'पूरा हुआ', 'Settled');
  String get filterAll => _pick('Sab', 'सभी', 'All');
  String get noEntriesYet => _pick('Abhi koi entry nahi', 'अभी कोई एंट्री नहीं', 'No entries yet');
  String get settledLabel => _pick('Hisaab clear hai', 'हिसाब पूरा हो गया', 'Settled');
  String get customerNameLabel => _pick('Customer ka naam', 'ग्राहक का नाम', 'Customer name');
  String get hintLabel => _pick('Pata / pehchaan (jaise Gali 2)', 'पता / पहचान', 'Hint (e.g. Gali 2)');
  String get mobileOptionalLabel => _pick('Mobile number (zaruri nahi)', 'मोबाइल नंबर (ज़रूरी नहीं)', 'Mobile (optional)');
  String get limitLabel => _pick('Warning limit (₹, zaruri nahi)', 'चेतावनी सीमा (₹)', 'Warning limit (₹, optional)');
  String get openingBalanceLabel => _pick('Purana baaki (₹)', 'पुराना बकाया (₹)', 'Opening dues (₹)');
  String get saveCustomer => _pick('Save customer', 'ग्राहक सेव करें', 'Save customer');
  String get saveAndWriteCredit => _pick('Save aur udhar likhein', 'सेव करें और उधार लिखें', 'Save & add credit');

  // Ledger & Entry S10-S14
  String customerReceivableTitle(String name) => _pick(
        '$name se lena hai',
        '$name से लेना है',
        'Due from $name',
      );
  String get copyStyleLedger => _pick('Copy jaisa hisaab', 'कॉपी जैसा हिसाब', 'Notebook view');
  String get saveAndNext => _pick('Save aur agla', 'जोड़ें और अगला लिखें', 'Save & next');
  String addCreditAmount(String formattedAmount) => _pick(
        '$formattedAmount udhar jodein',
        '$formattedAmount उधार जोड़ें',
        'Add $formattedAmount credit',
      );
  String receiveAmount(String formattedAmount) => _pick(
        '$formattedAmount mila',
        '$formattedAmount मिले',
        'Received $formattedAmount',
      );
  String fullSettleChip(String formattedAmount) => _pick(
        'Poora $formattedAmount',
        'पूरे $formattedAmount',
        'Full $formattedAmount',
      );
  String get noteOptional => _pick('Note likhein, agar chahein', 'चाहें तो नोट लिखें', 'Add a note, optional');
  String get done => _pick('Done', 'हो गया', 'Done');
  String get undo => _pick('Wapas lein', 'वापस लें', 'Undo');
  String get correctEntry => _pick('Sudhaarein', 'सुधारें', 'Correct');
  String get reverseEntry => _pick('Entry reverse karein', 'एंट्री वापस लें', 'Reverse entry');
  String get exceedsBalance => _pick('Baaki se zyada hai', 'बकाया से ज़्यादा है', 'Exceeds outstanding');
  String get saveFailed => _pick(
        'Save nahi hua · Dobara koshish karein',
        'सेव नहीं हुआ · फिर कोशिश करें',
        'Could not save · Try again',
      );
  String paymentSuccess(String paid, String left) => _pick(
        '$paid mila · $left baaki',
        '$paid मिले · $left बाकी',
        '$paid received · $left left',
      );
  String settledSuccess(String paid) => _pick(
        '$paid mila · Hisaab clear · History Settled mein hai',
        '$paid मिले · हिसाब पूरा · हिस्ट्री Settled में है',
        '$paid received · Settled · History kept in Settled',
      );

  // Sync labels
  String syncLabel(SyncLabelState state, {int pendingCount = 0}) {
    switch (state) {
      case SyncLabelState.phoneOnly:
        return _pick('Abhi sirf is phone par', 'अभी सिर्फ़ इस फ़ोन पर', 'Only on this phone');
      case SyncLabelState.waitingInternet:
        return _pick('Internet ka intezaar', 'इंटरनेट का इंतज़ार', 'Waiting for internet');
      case SyncLabelState.pendingChanges:
        return _pick('$pendingCount badlaav pending', '$pendingCount बदलाव बाकी', '$pendingCount changes pending');
      case SyncLabelState.syncing:
        return _pick('Sync ho raha hai', 'सिंक हो रहा है', 'Syncing');
      case SyncLabelState.synced:
        return _pick('Cloud se mil gaya', 'क्लाउड से मिल गया', 'Synced');
      case SyncLabelState.reauthRequired:
        return _pick('Dobara login karein', 'दोबारा लॉगिन करें', 'Sign in again');
      case SyncLabelState.needsAttention:
        return _pick('Ek entry check karein', 'एक एंट्री जाँचें', 'Check an entry');
    }
  }

  // Recovery & Reports
  String get recoveryTitle => _pick('Aaj kisse lena hai?', 'आज किससे लेना है?', 'Who to follow up with?');
  String get recoveryTotalLabel => _pick(
        'Reminder wale customers ka total baaki',
        'रिमाइंडर वाले ग्राहकों का कुल बकाया',
        'Total due for reminder list',
      );
  String get exportDisclaimer => _pick(
        'Excel aur PDF dekhne aur share karne ke liye hain. Phone badalne ke liye Restore use karein.',
        'Excel और PDF देखने और शेयर करने के लिए हैं। फ़ोन बदलने के लिए Restore उपयोग करें।',
        'Excel and PDF are for viewing and sharing. Use Restore when changing phones.',
      );
  String get noOldBookFound => _pick(
        'Is number par purana hisaab nahi mila',
        'इस नंबर पर पुराना हिसाब नहीं मिला',
        'No existing ledger found on this number',
      );
  String get syncWarningBeforeLoss => _pick(
        'Sync se pehle phone kho gaya toh pending entries wapas nahi aa payengi',
        'सिंक से पहले फ़ोन खो गया तो पेंडिंग एंट्री वापस नहीं आ पाएँगी',
        'Unsynced entries cannot be recovered if the phone is lost before sync.',
      );

  String bucketLabel(AgingBucket b) {
    switch (b) {
      case AgingBucket.normal:
        return _pick('Normal', 'सामान्य', 'Normal');
      case AgingBucket.reminder:
        return _pick('Reminder', 'रिमाइंडर', 'Reminder');
      case AgingBucket.overdue:
        return _pick('Overdue', 'समय से ऊपर', 'Overdue');
      case AgingBucket.critical:
        return _pick('Critical', 'गंभीर', 'Critical');
      case AgingBucket.settled:
        return _pick('Settled', 'पूरा हुआ', 'Settled');
      case AgingBucket.newCustomer:
        return _pick('Naya', 'नया', 'New');
    }
  }
}
