class BibleMapping {
  // Maps Calendar Abbreviation -> Bible Database Book ID
  static String getBookId(String calendarAbbr) {
    switch (calendarAbbr.trim()) {
      // --- Old Testament ---
      case "தொநூ": return "Gen"; // Genesis - ஆதியாகமம்
      case "விப": return "Exo"; // Exodus - யாத்திராகமம்
      case "லேவி": return "Lev"; // Leviticus - லேவியராகமம்
      case "எண்": return "Num"; // Numbers - எண்ணாகமம்
      case "இச": return "Deu"; // Deuteronomy - உபாகமம்
      case "யோசு": return "Jos"; // Joshua
      case "நீதி": return "Jdg"; // Judges
      case "ரூத்": return "Rut"; // Ruth
      case "1 சாமு": return "1Sa"; // 1 Samuel
      case "2 சாமு": return "2Sa"; // 2 Samuel
      case "1 அர": return "1Ki"; // 1 Kings
      case "2 அர": return "2Ki"; // 2 Kings
      case "1 குறி": return "1Ch"; // 1 Chronicles
      case "2 குறி": return "2Ch"; // 2 Chronicles
      case "எஸ்": case "எஸ்தர்": return "Est"; // Esther
      case "யோபு": return "Job"; // Job
      case "திபா": case "சங்": return "Psa"; // Psalms - சங்கீதம்
      case "நீமொ": return "Pro"; // Proverbs
      case "சபை": return "Ecc"; // Ecclesiastes
      case "இனி": return "Sng"; // Song of Solomon
      case "எசா": return "Isa"; // Isaiah
      case "எரே": return "Jer"; // Jeremiah
      case "புல": return "Lam"; // Lamentations
      case "எசே": return "Ezk"; // Ezekiel
      case "தானி": return "Dan"; // Daniel
      case "ஓசி": return "Hos"; // Hosea
      case "யோவே": return "Jol"; // Joel
      case "ஆமோ": return "Amo"; // Amos
      case "ஒப": return "Oba"; // Obadiah
      case "யோனா": return "Jon"; // Jonah
      case "மீக்கா": return "Mic"; // Micah
      case "நாகூ": case "நகூம்": return "Nam"; // Nahum
      case "அபா": return "Hab"; // Habakkuk
      case "செப்": return "Zep"; // Zephaniah
      case "ஆகாய்": return "Hag"; // Haggai
      case "செக்": return "Zec"; // Zechariah
      case "மலா": return "Mal"; // Malachi

      // --- New Testament ---
      case "மத்": return "Mat"; // Matthew - மத்தேயு
      case "மாற்": return "Mar"; // Mark - மாற்கு
      case "லூக்": return "Luk"; // Luke - லூக்கா
      case "யோவா": return "Joh"; // John - யோவான்
      case "திப": return "Act"; // Acts - திருத்தூதர் பணி
      case "உரோ": return "Rom"; // Romans
      case "1 கொரி": return "1Co"; // 1 Corinthians
      case "2 கொரி": return "2Co"; // 2 Corinthians
      case "கலா": return "Gal"; // Galatians
      case "எபே": return "Eph"; // Ephesians
      case "பிலி": return "Phi"; // Philippians
      case "கொலோ": return "Col"; // Colossians
      case "1 தெச": return "1Th"; // 1 Thessalonians
      case "2 தெச": return "2Th"; // 2 Thessalonians
      case "1 திமொ": return "1Ti"; // 1 Timothy
      case "2 திமொ": return "2Ti"; // 2 Timothy
      case "தீத்து": return "Tit"; // Titus
      case "பில": return "Phm"; // Philemon
      case "எபி": return "Heb"; // Hebrews
      case "யாக்": return "Jas"; // James
      case "1 பேது": return "1Pe"; // 1 Peter
      case "2 பேது": return "2Pe"; // 2 Peter
      case "1 யோவா": return "1Jo"; // 1 John
      case "2 யோவா": return "2Jo"; // 2 John
      case "3 யோவா": return "3Jo"; // 3 John
      case "யூதா": return "Jud"; // Jude
      case "திவெ": return "Rev"; // Revelation - திருவெளிப்பாடு

      default: return "UNKNOWN";
    }
  }
}