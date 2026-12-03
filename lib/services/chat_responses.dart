const _healthMarkers = <String>{
  'pain',
  'hurt',
  'fever',
  'cough',
  'bleed',
  'blood',
  'sick',
  'symptom',
  'nausea',
  'headache',
  'vomit',
  'diarrhea',
  'dizzy',
  'rash',
  'injury',
  'breath',
  'sore',
  'health',
  'medical',
  'ህመም',
  'ሕመም',
  'ታምሜ',
  'ታሞኛል',
  'ምልክት',
  'ትኩሳት',
  'ሳል',
  'ደም ይፈሳል',
  'ማስታወክ',
  'ማቅለሽለሽ',
  'ሽፍታ',
  'ትንፋሽ',
  'በሽታ',
};

bool isSymptomQuestion(String query) {
  final normalized = query.toLowerCase();
  return _healthMarkers.any(normalized.contains);
}

String chatServiceUnavailableReply(String query) {
  final isAmharic = RegExp(r'[\u1200-\u137f]').hasMatch(query);
  if (isAmharic && isSymptomQuestion(query)) {
    return 'የሚሰማዎት ምልክት እንዳሳሰበዎት አውቃለሁ። አሁን በቂ መረጃ ሳይኖር ምክንያቱን መወሰን አይቻልም። '
        'ምልክቱ ከባድ ከሆነ ወይም እየባሰ ከሄደ ወዲያውኑ የምስራቅ ዕዝ ደረጃ 3 ሆስፒታልን በ0252115095 ይደውሉ '
        'ወይም “ከሐኪም ጋር ያማክሩ” ይክፈቱ።';
  }
  if (isAmharic) {
    return 'ይቅርታ፣ አሁን ለጥያቄዎ መልስ ማዘጋጀት አልቻልኩም። እባክዎ ከጥቂት ጊዜ በኋላ ደግመው ይሞክሩ።';
  }
  if (isSymptomQuestion(query)) {
    return 'I’m sorry you’re dealing with these symptoms. I can’t assess the cause reliably right now. '
        'If they are severe or getting worse, call East Command Level 3 Hospital at 0252115095 or seek urgent care; '
        'you can also open Consult a Doctor for follow-up.';
  }
  return 'Sorry, I can’t prepare an answer right now. Please try again in a little while.';
}
