const _blockedEnglishTerms = [
  'military',
  'army',
  'weapon',
  'weapons',
  'combat',
  'battle',
  'war',
  'soldier',
  'warfare',
  'ammunition',
  'armed forces',
  'military operation',
  'religion',
  'religious',
  'faith',
  'god',
  'allah',
  'jesus',
  'bible',
  'quran',
  'church',
  'mosque',
  'prayer',
  'hindu',
  'hinduism',
  'buddhist',
  'buddhism',
  'judaism',
  'islam',
  'muslim',
  'christian',
  'christianity',
  'catholic',
  'protestant',
  'orthodox',
  'theology',
  'worship',
  'politics',
  'political',
  'politician',
  'election',
  'president',
  'parliament',
  'government',
  'vote',
  'voting',
  'political campaign',
  'government policy',
  'political policy',
  'democracy',
  'political party',
  'porn',
  'pornography',
  'sexual',
  'sex',
  'masturbation',
  'erotic',
  'intercourse',
  'nudity',
  'nude',
  'orgasm',
  'racism',
  'racist',
  'racial discrimination',
  'racial slur',
  'ethnic discrimination',
  'ethnic hate',
  'ethnic slur',
];

const _blockedAmharicTerms = [
  'ወታደር',
  'ወታደራዊ',
  'ጦርነት',
  'ጦር',
  'መሳሪያ',
  'መሣሪያ',
  'ጠመንጃ',
  'ቦምብ',
  'ጥይት',
  'ሃይማኖት',
  'ሃይማኖታዊ',
  'እምነት',
  'እግዚአብሔር',
  'አላህ',
  'ክርስቲያን',
  'ክርስትና',
  'ኦርቶዶክስ',
  'እስልምና',
  'ሙስሊም',
  'መስጊድ',
  'ቤተክርስቲያን',
  'ጸሎት',
  'አምልኮ',
  'የፖለቲካ ፓርቲ',
  'የፖለቲካ ፖሊሲ',
  'የመንግስት ፖሊሲ',
  'የምርጫ እጩ',
  'የምርጫ ድምፅ',
  'ፖለቲካ',
  'ፖለቲካዊ',
  'መንግስት',
  'ምርጫ',
  'ፕሬዝዳንት',
  'ፓርላማ',
  'ወሲብ',
  'ወሲባዊ',
  'ጾታዊ',
  'የጾታ ግንኙነት',
  'የግብረ ሥጋ',
  'ዘረኝነት',
  'ዘረኛ',
  'የዘር ጥላቻ',
  'የዘር ማጥላላት',
];

bool isBlockedChatTopic(String question) {
  final query = question.toLowerCase();
  final words = RegExp(r'[a-z0-9]+').allMatches(query).map((m) => m[0]).toSet();
  return _blockedEnglishTerms.any((term) {
        if (term.contains(' ')) {
          return RegExp('(^|[^a-z0-9])${RegExp.escape(term)}([^a-z0-9]|\$)')
              .hasMatch(query);
        }
        return words.contains(term);
      }) ||
      _blockedAmharicTerms.any(query.contains);
}

String blockedChatTopicReply(String question) {
  final amharicLetters = question.runes
      .where((rune) => rune >= 0x1200 && rune <= 0x137F)
      .length;
  final latinLetters = RegExp(r'[A-Za-z]').allMatches(question).length;
  final isAmharic = amharicLetters > latinLetters;
  if (isAmharic) {
    return 'ይቅርታ፣ ስለ ወታደራዊ፣ ሃይማኖታዊ፣ ፖለቲካዊ፣ ጾታዊ ወይም ዘረኝነት ጉዳዮች መመለስ አልተፈቀደልኝም። በዚህ ርዕስ ላይ ውይይቱን እቋርጣለሁ።';
  }
  return 'Sorry, I’m not permitted to assist with military, religious, political, sexual, or racist requests. I’ll stop this topic here.';
}
