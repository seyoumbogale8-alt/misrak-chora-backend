const String _urgentBloodyCoughAmharic =
    'አየር ሲያስገቡ ሕመም ከደም የተቀላቀለበት ሳል ጋር መኖሩ አስቸኳይ ምርመራ '
    'ይፈልጋል፤ ምክንያቱን በቻት ማወቅ አይቻልም። እባክዎ አሁኑኑ በአቅራቢያዎ ወዳለ '
    'የድንገተኛ ሕክምና ክፍል ይሂዱ ወይም እርዳታ እንዲያገኙ ሰው ይጠይቁ። '
    'በድሬዳዋ ከሆኑ፣ በኩባ ካምፕ የሚገኘው የምስራቅ ዕዝ ደረጃ 3 ሆስፒታል '
    'ይገኛል፤ ስልኩ 0252115095 ነው። ትንፋሽ ከተቸገሩ ወይም ደሙ ከበዛ '
    'አስቸኳይ እርዳታ ይጠሩ።';

const String _urgentBloodyCoughEnglish =
    'Pain when breathing in together with coughing blood needs urgent medical '
    'assessment; the cause cannot be determined in chat. Please go to an '
    'emergency department now and ask someone nearby to help you. If you are '
    'in Dire Dawa, East Command Level 3 Hospital is in Koba Camp; call '
    '0252115095. If breathing becomes difficult or the bleeding increases, '
    'seek emergency help immediately.';

bool isBloodyCoughWithBreathingPain(String question) {
  final query = question.toLowerCase();
  final hasBreathing = [
    'breath',
    'inhale',
    'inhaling',
    'breathing',
    'አየር ወደ ውስጥ',
    'ትንፋሽ',
    'መተንፈስ',
    'ስትተነፍስ',
    'ሲያስገቡ',
  ].any(query.contains);
  final hasPain = [
    'pain',
    'hurt',
    'ache',
    'ህመም',
    'ሕመም',
    'ውጋት',
    'የሚያመው',
    'ያመው',
    'ያመኛል',
  ].any(query.contains);
  final hasBloodyCough =
      (query.contains('blood') && query.contains('cough')) ||
      (query.contains('ደም') && query.contains('ሳል')) ||
      query.contains('hemoptysis');

  return hasBreathing && hasPain && hasBloodyCough;
}

String offlineBloodyCoughWithBreathingPainAnswer(String question) {
  final amharicLetters = question.runes
      .where((rune) => rune >= 0x1200 && rune <= 0x137f)
      .length;
  final latinLetters = RegExp(r'[A-Za-z]').allMatches(question).length;
  return amharicLetters > latinLetters
      ? _urgentBloodyCoughAmharic
      : _urgentBloodyCoughEnglish;
}
