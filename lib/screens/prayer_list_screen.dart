import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:share_plus/share_plus.dart';
import 'about_us_screen.dart'; 

// ==========================================
// 1. PRAYER DATA 
// ==========================================

final Map<String, dynamic> dailyPrayersData = {
  'category_en': 'Daily Prayers',
  'category_ta': 'அன்றாட ஜெபங்கள்',
  'icon': Icons.wb_sunny_outlined,
  'prayers': [
    {
      'title_en': 'Morning Prayer', 
      'title_ta': 'காலை ஜெபம்',
      'body_ta': "என் இறைவா! இந்த புதிய நாளை எனக்குத் தந்ததற்காக உமக்கு நன்றி கூறுகிறேன். இன்று நான் செய்யும் எண்ணங்கள், சொற்கள், செயல்கள் அனைத்தையும் உமக்குக் காணிக்கையாக்குகிறேன். இன்று எனக்கு ஏற்படும் துன்பங்கள், ஏமாற்றங்கள் அனைத்தையும் உமது அன்பிற்காக ஏற்றுக்கொள்கிறேன். ஆமென்.",
      'body_en': "O Jesus, through the Immaculate Heart of Mary, I offer you my prayers, works, joys, and sufferings of this day for all the intentions of your Sacred Heart, in union with the Holy Sacrifice of the Mass throughout the world, for the salvation of souls, the reparation for sins, the reunion of all Christians, and in particular for the intentions of the Holy Father this month. Amen.",
    },
    {
      'title_en': 'Night Prayer', 
      'title_ta': 'இரவு ஜெபம்',
      'body_ta': "என் இறைவா! இன்று பகல் முழுவதும் எனக்குச் செய்த நன்மைகளுக்காக உமக்கு நன்றி கூறுகிறேன். இன்று நான் செய்த பாவங்களை மன்னித்தருளும். இந்த இரவில் என்னை ஆபத்துகளிலிருந்து காத்தருளும். அன்னை மரியே, என் காவல் தூதரே, எனக்காக வேண்டிக்கொள்ளுங்கள். ஆமென்.",
      'body_en': "O my God, I thank You for preserving me this day. I love You with my whole heart and I am sorry for having offended You. I place myself in Your hands. Jesus, Mary, and Joseph, I give You my heart and my soul. Amen.",
    },
    {
      'title_en': 'Prayer to Guardian Angel', 
      'title_ta': 'காவல் தூதர் ஜெபம்',
      'body_ta': "எனக்குக் காவலாய் இருக்கிற இறைவனின் தூதரே! தெய்வீகக் கிருபையால் உமக்கு ஒப்புவிக்கப்பட்டுள்ள எனக்கு ஞானப் பேரொளியூட்டி, என்னைக் காத்து வழிநடத்தி ஆண்டருளும். ஆமென்.",
      'body_en': "Angel of God, my guardian dear, to whom God's love commits me here, ever this day be at my side, to light and guard, to rule and guide. Amen.",
    },
    {
      'title_en': 'Prayer to St. Michael', 
      'title_ta': 'புனித மிக்கேல் அதிதூதர் ஜெபம்',
      'body_ta': "அதிதூதரான புனித மிக்கேலே, போர்க்களத்தில் எங்களுக்குத் துணையாயிரும். பிசாசின் தந்திரக் கண்ணிகளிடமிருந்து எங்களைக் காத்தருளும். இறைவன் அதை அதட்டி அடக்க வேண்டுமென்று தாழ்மையுடன் மன்றாடுகிறோம். வான்படைகளின் தளபதியே! ஆன்மாக்களைக் கெடுக்க உலகெங்கும் சுற்றித்திரியும் சாத்தானையும், மற்றப் பேய்களையும் இறைவனின் வல்லமையைக் கொண்டு நரகத்தில் தள்ளும். ஆமென்.",
      'body_en': "St. Michael the Archangel, defend us in battle, be our protection against the wickedness and snares of the devil. May God rebuke him we humbly pray; and do thou, O Prince of the Heavenly host, by the power of God, cast into hell Satan and all the evil spirits who prowl about the world seeking the ruin of souls. Amen.",
    },
    {
      'title_en': 'Our Father', 
      'title_ta': 'பரலோக மந்திரம்',
      'body_en': "Our Father, Who art in heaven, Hallowed be Thy Name. Thy Kingdom come. Thy Will be done, on earth as it is in Heaven. Give us this day our daily bread. And forgive us our trespasses, as we forgive those who trespass against us. And lead us not into temptation, but deliver us from evil. Amen.",
      'body_ta': "விண்ணுலகிலிருக்கிற எங்கள் தந்தையே, உமது பெயர் தூயதெனப் போற்றப்பெறுக! உமது ஆட்சி வருக! உமது திருவுளம் விண்ணுலகில் நிறைவேறுவது போல மண்ணுலகிலும் நிறைவேறுக! எங்கள் அன்றாட உணவை இன்று எங்களுக்குத் தாரும். எங்களுக்கு எதிராகக் குற்றம் செய்வோரை நாங்கள் மன்னிப்பது போல, எங்கள் குற்றங்களை மன்னியும். எங்களைச் சோதனைக்கு உட்படுத்தாதேயும், தீயோனிடமிருந்து எங்களை விடுவித்தருளும். ஆமென்.",
    },
    {
      'title_en': 'Hail Mary', 
      'title_ta': 'மங்கள வார்த்தை ஜெபம்',
      'body_en': "Hail Mary, Full of Grace, The Lord is with thee. Blessed art thou among women, and blessed is the fruit of thy womb, Jesus. Holy Mary, Mother of God, pray for us sinners now, and at the hour of our death. Amen.",
      'body_ta': "அருள்மிகப் பெற்ற மரியே வாழ்க! ஆண்டவர் உம்முடனே. பெண்களுக்குள் ஆசி பெற்றவர் நீரே. உம்முடைய திருவயிற்றின் கனியாகிய இயேசுவும் ஆசி பெற்றவரே. தூய மரியே இறைவனின் தாயே, பாவிகளாயிருக்கிற எங்களுக்காக இப்பொழுதும் எங்கள் இறப்பின் வேளையிலும் வேண்டிக்கொள்ளும். ஆமென்.",
    },
    {
      'title_en': 'Glory Be', 
      'title_ta': 'திரித்துவப் புகழ்',
      'body_en': "Glory be to the Father, and to the Son, and to the Holy Spirit. As it was in the beginning, is now, and ever shall be, world without end. Amen.",
      'body_ta': "தந்தைக்கும் மகனுக்கும் தூய ஆவியாருக்கும் மாட்சிமை உண்டாகுக. தொடக்கத்தில் இருந்தது போல இப்பொழுதும் எப்பொழுதும் என்றென்றும் இருப்பதாக. ஆமென்.",
    },
    {
      'title_en': "Apostles' Creed", 
      'title_ta': 'நம்பிக்கை பிரமாணம்',
      'body_en': "I believe in God, the Father Almighty, Creator of heaven and earth, and in Jesus Christ, His only Son, our Lord, who was conceived by the Holy Spirit, born of the Virgin Mary, suffered under Pontius Pilate, was crucified, died and was buried; He descended into hell; on the third day He rose again from the dead; He ascended into heaven, and is seated at the right hand of God the Father Almighty; from there He will come to judge the living and the dead. I believe in the Holy Spirit, the Holy Catholic Church, the communion of Saints, the forgiveness of sins, the resurrection of the body, and life everlasting. Amen.",
      'body_ta': "விண்ணகத்தையும் மண்ணகத்தையும் படைத்த எல்லாம் வல்ல தந்தையாகிய இறைவனை நம்புகிறேன். அவருடைய ஒரே மகனாகிய நம் ஆண்டவர் இயேசு கிறிஸ்துவையும் நம்புகிறேன். இவர் தூய ஆவியாரால் கருவாகி, தூய கன்னி மரியாளிடமிருந்து பிறந்தார். பொந்தியு பிலாத்தின் அதிகாரத்தில் பாடுபட்டு, சிலுவையில் அறையப்பட்டு, இறந்து அடக்கம் செய்யப்பட்டார். பாதாளத்தில் இறங்கி, மூன்றாம் நாள் இறந்தோரிடமிருந்து உயிர்த்தெழுந்தார். விண்ணகத்திற்கு எழுந்தருளி, எல்லாம் வல்ல தந்தையாகிய இறைவனின் வலப்பக்கத்தில் வீற்றிருக்கிறார். அங்கிருந்து வாழ்வோருக்கும் இறந்தோருக்கும் தீர்ப்பு வழங்க வருவார். தூய ஆவியாரை நம்புகிறேன். தூய கத்தோலிக்கத் திருஅவையை நம்புகிறேன். புனிதர்களின் உறவு ஒன்றிப்பை நம்புகிறேன். பாவ மன்னிப்பை நம்புகிறேன். உடலின் உயிர்ப்பை நம்புகிறேன். நிலை வாழ்வை நம்புகிறேன். ஆமென்.",
    }
  ]
};

final Map<String, dynamic> novenaPrayersData = {
  'category_en': 'Novena Prayers',
  'category_ta': 'நவநாள் ஜெபங்கள்',
  'icon': Icons.church_outlined,
  'prayers': [
    {
      'title_en': 'St. Anthony Novena', 'title_ta': 'புனித அந்தோனியார் நவநாள்',
      'body_en': "O Holy St. Anthony, gentlest of Saints, your love for God and charity for His creatures made you worthy to possess miraculous powers. Encouraged by this thought, I implore you to obtain for me (mention your request). O gentle and loving St. Anthony, whose heart was ever full of human sympathy, whisper my petition into the ears of the sweet Infant Jesus, who loved to be folded in your arms, and the gratitude of my heart will ever be yours. Amen.",
      'body_ta': "அதிசயப் புகழுடைய புனித அந்தோனியாரே! இறைவனிடமும் மனிதர்களிடமும் நீர் கொண்டிருந்த அன்பினால் வியக்கத்தக்க புதுமைகளைச் செய்யும் வரத்தைப் பெற்றீர். இந்த நம்பிக்கையுடன் என் தேவையை (உங்கள் மன்றாட்டைக் கூறவும்) உமது திருப்பாதங்களில் வைக்கிறேன். இரக்கமுள்ள புனிதரே, உமது கைகளில் தவழ விரும்பிய குழந்தை இயேசுவிடம் எனக்காகப் பரிந்துபேசும். உமக்கு என்றென்றும் நன்றியுள்ளவனாக இருப்பேன். ஆமென்.",
    },
    {
      'title_en': 'Sacred Heart Novena', 'title_ta': 'இயேசுவின் திரு இருதய நவநாள்',
      'body_en': "O Lord Jesus Christ, to Your most Sacred Heart I confide this intention (mention request). Only look upon me, then do what Your love inspires. Let Your Sacred Heart decide. I count on You. I trust in You. I throw myself on Your mercy. Lord Jesus, You will not fail me. Sacred Heart of Jesus, I trust in You. Sacred Heart of Jesus, I believe in Your love for me. Sacred Heart of Jesus, Your kingdom come. Amen.",
      'body_ta': "மிகவும் இரக்கமுள்ள இயேசுவின் திரு இருதயமே! என் விண்ணப்பங்களை (உங்கள் மன்றாட்டைக் கூறவும்) உமது திரு இருதயத்தில் ஒப்படைக்கிறேன். என்னை உமது கருணைக் கண்களால் நோக்கியருளும். என் மீது இரக்கமாயிரும். இயேசுவே, உம்மீது முழு நம்பிக்கை வைக்கிறேன். உமது திரு இருதயத்தின் அன்பை நம்புகிறேன். இயேசுவின் திவ்விய இருதயமே, உமது அரசு வருக. ஆமென்.",
    },
    {
      'title_en': 'Our Lady of Perpetual Help', 'title_ta': 'சகாய மாதா நவநாள்',
      'body_en': "O Mother of Perpetual Help, grant that I may ever invoke thy most powerful name. O purest Mary, O sweetest Mary, let thy name henceforth be ever on my lips. Delay not, O Blessed Lady, to help me whenever I call on thee, for, in all my needs, in all my temptations I shall never cease to call on thee, ever repeating thy sacred name, Mary, Mary. Amen.",
      'body_ta': "ஓ நித்திய சகாய மாதாவே! உமது அடைக்கலம் தேடி வரும் எங்களை ஒருபோதும் கைவிடாதீர். எங்கள் குடும்பங்களை ஆசீர்வதியும். எங்கள் நோய்களில் ஆறுதலாகவும், துன்பங்களில் துணையாகவும் இரும். தாய்மையுள்ள உம் திருக்கரங்களால் எங்களை அரவணைத்து, எங்கள் வேண்டுதல்களை (உங்கள் மன்றாட்டைக் கூறவும்) உம் திருமகனிடம் எடுத்துரைத்து அருள் பெற்றுத் தாரும். ஆமென்.",
    },
    {
      'title_en': 'St. Jude Novena', 'title_ta': 'புனித யூதா ததேயு நவநாள்',
      'body_en': "Most holy Apostle, St. Jude, faithful servant and friend of Jesus, the Church honors and invokes you universally, as the patron of hopeless cases, of things almost despaired of. Pray for me, I am so helpless and alone. Make use I implore you, of that particular privilege given to you, to bring visible and speedy help where help is almost despaired of. Amen.",
      'body_ta': "இயேசுவின் உண்மையுள்ள ஊழியரும் நண்பருமாகிய புனித யூதா ததேயுவே! நம்பிக்கையற்ற காரியங்களில் உதவி செய்யும் பாதுகாவலராக திருச்சபை உம்மைப் போற்றுகிறது. தனிமையிலும் துன்பத்திலும் வாடும் எனக்காக மன்றாடும். மனித உதவியற்ற இந்த நிலையில் எனக்கு விரைவாகவும் தெளிவாகவும் உதவி செய்தருளும் (உங்கள் மன்றாட்டைக் கூறவும்). ஆமென்.",
    },
    {
      'title_en': 'St. Therese Novena', 'title_ta': 'புனித தெரசாள் நவநாள்',
      'body_en': "O Little Flower of Jesus, ever consoling to troubled souls with your heavenly graces. In your unfailing intercession I place my confident trust. Pray for me to the Holy Child Jesus, to grant me the favors I ask. I will strive to follow your little way of trust and love. Amen.",
      'body_ta': "குழந்தை இயேசுவின் புனித தெரசாம்பாளே, பூலோகத்தில் நன்மைகள் செய்ய விண்ணகத்தில் வசிக்கிறவரே, என் தேவைகளில் எனக்காக இறைவனிடம் பரிந்து பேசும். உமது மாசற்ற தூய்மையாலும், அன்பினாலும் இறைவனை மகிமைப்படுத்திய நீர், என் விண்ணப்பங்களை நிறைவேற்றித் தாரும். ஆமென்.",
    },
    {
      'title_en': 'Divine Mercy Novena', 'title_ta': 'இறை இரக்க நவநாள்',
      'body_en': "Eternal Father, I offer You the Body and Blood, Soul and Divinity of Your dearly beloved Son, Our Lord Jesus Christ, in atonement for our sins and those of the whole world. For the sake of His sorrowful Passion, have mercy on us and on the whole world. Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world. Amen.",
      'body_ta': "நித்திய பிதாவே! எங்கள் பாவங்கள் மற்றும் முழு உலகத்தின் பாவங்களுக்காகப் பரிகாரமாக உமது அன்பு மகனும் எங்கள் ஆண்டவருமாகிய இயேசு கிறிஸ்துவின் திருவுடல், திருஇரத்தம், ஆன்மா மற்றும் தெய்வீகத்தன்மையை உமக்கு ஒப்புக்கொடுக்கிறோம். இயேசுவின் துயரமிக்கப் பாடுகளின் வழியாக எங்கள் மீதும் முழு உலகத்தின் மீதும் இரக்கமாயிரும். தூயவரான இறைவா, தூய வல்லவரே, தூய இறவாமல் இருப்பவரே, எங்கள் மீதும் முழு உலகத்தின் மீதும் இரக்கமாயிரும். ஆமென்.",
    },
  ]
};

final Map<String, dynamic> wayOfCrossData = {
  'category_en': 'Way of the Cross',
  'category_ta': 'சிலுவைப் பாதை',
  'icon': Icons.add_circle_outline,
  'prayers': [
    {
      'title_en': 'Opening Prayer', 'title_ta': 'ஆரம்ப ஜெபம்',
      'body_ta': "என் அன்பான இயேசுவே! எனக்காக மரிக்க அளவற்ற அன்போடு இந்தச் சிலுவைப் பாதையை மேற்கொண்டீர். உம்மை ஆராதித்து போற்றுகிறேன். என் பாவங்களை மன்னித்தருளும். உமக்கு எதிராக நான் செய்த பாவங்களுக்காக முழு மனதோடு மனம் வருந்துகிறேன். நான் எப்பொழுதும் உம்மை அன்பு செய்யவும், உமது திருவுளப்படி வாழவும் அருள்தாரும். ஆமென்.",
      'body_en': "My Lord, Jesus Christ, You have made this journey to die for me with unspeakable love. I adore You and praise You. Forgive me my sins. I repent with my whole heart for having offended You. Grant that I may love You always; and then do with me as You will. Amen.",
    },
    {
      'title_en': 'Station 1: Jesus is condemned to death', 'title_ta': '1-ம் நிலயம்: இயேசுவுக்கு மரணத் தீர்ப்பு',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். கற்றூணில் கட்டப்பட்டு அடிக்கப்பட்டதும், முள்முடி சூட்டப்பட்டதும் அல்லாமல், பிலாத்துவினால் அநியாயமாக சிலுவை மரணத் தீர்ப்பு வழங்கப்பட்ட இயேசுவைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how Jesus Christ, after being scourged and crowned with thorns, was unjustly condemned by Pilate to die on the cross.",
    },
    {
      'title_en': 'Station 2: Jesus takes up His Cross', 'title_ta': '2-ம் நிலயம்: இயேசு சிலுவையைச் சுமக்கிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். கனமான சிலுவையைத் தம் தோள்களில் சுமந்துகொண்டு, நமக்காகவும் நமது பாவங்களுக்காகவும் கல்வாரி மலையை நோக்கி நடக்கும் இயேசுவைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider Jesus as He walked this journey with the cross on His shoulders, thinking of us, and offering to His Father the death He was about to suffer.",
    },
    {
      'title_en': 'Station 3: Jesus falls the first time', 'title_ta': '3-ம் நிலயம்: இயேசு முதல் முறை கீழே விழுகிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இரத்த இழப்பினாலும், சிலுவையின் பாரத்தினாலும் சோர்வுற்று, இயேசு முதன்முறையாகக் கீழே விழுவதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider the first fall of Jesus. Loss of blood from the scourging and crowning with thorns had so weakened Him that He could hardly walk.",
    },
    {
      'title_en': 'Station 4: Jesus meets His Mother', 'title_ta': '4-ம் நிலயம்: இயேசு தமது திருத்தாயைச் சந்திக்கிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். சிலுவைச் சுமந்து செல்லும் வழியில், வியாகுல மாதா தம் திருமகனைச் சந்தித்து வேதனைப்படுவதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how the Son met His Mother on His way to Calvary. Jesus and Mary looked at each other, and their looks became as so many arrows to wound those hearts.",
    },
    {
      'title_en': 'Station 5: Simon helps Jesus', 'title_ta': '5-ம் நிலயம்: இயேசுவுக்கு சீமோன் உதவி செய்கிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இயேசுவின் சோர்வைக் கண்ட யூதர்கள், சிரேன் ஊரானாகிய சீமோனைப் பிடித்து இயேசுவோடு சிலுவையைச் சுமக்கக் கட்டாயப்படுத்தியதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how the Jews, seeing that at each step Jesus from weakness was on the point of expiring, compelled Simon of Cyrene to help Him carry the cross.",
    },
    {
      'title_en': 'Station 6: Veronica wipes the face of Jesus', 'title_ta': '6-ம் நிலயம்: வெரோனிக்கம்மாள் இயேசுவின் முகத்தைத் துடைக்கிறாள்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இரத்தமும் வியர்வையும் வடிந்த இயேசுவின் திருமுகத்தை, வெரோனிக்கம்மாள் இரக்கத்தோடு தன் துவாலையால் துடைத்ததைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider the compassion of the holy woman, Veronica. Seeing Jesus in such distress, she wiped His face with her veil.",
    },
    {
      'title_en': 'Station 7: Jesus falls the second time', 'title_ta': '7-ம் நிலயம்: இயேசு இரண்டாம் முறை கீழே விழுகிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். வலியினாலும் பலவீனத்தினாலும் இயேசு மீண்டும் இரண்டாம் முறை சிலுவையின் பாரத்தால் கீழே விழுவதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider the second fall of Jesus. The pain of His wounds and the loss of blood renewed the agony of this journey.",
    },
    {
      'title_en': 'Station 8: Jesus meets the women of Jerusalem', 'title_ta': '8-ம் நிலயம்: இயேசு எருசலேம் பெண்களை ஆற்றுப்படுத்துகிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். தமக்காக அழுது புலம்பிய எருசலேம் பெண்களைப் பார்த்து, 'எனக்காக அழ வேண்டாம், உங்களுக்காகவும் உங்கள் குழந்தைகளுக்காகவும் அழுங்கள்' என்று இயேசு ஆறுதல் கூறியதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how the women wept with compassion seeing Jesus so pitiable. But He said to them: 'Weep not for Me, but for yourselves and your children.'",
    },
    {
      'title_en': 'Station 9: Jesus falls the third time', 'title_ta': '9-ம் நிலயம்: இயேசு மூன்றாம் முறை கீழே விழுகிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். கல்வாரி மலையை நெருங்கியபோது, கொடிய வேதனையால் இயேசு மூன்றாம் முறை வதைபட்டு கீழே விழுவதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider the third fall of Jesus Christ. His weakness was extreme, and the cruelty of His executioners excessive.",
    },
    {
      'title_en': 'Station 10: Jesus is stripped of His garments', 'title_ta': '10-ம் நிலயம்: இயேசுவின் ஆடைகள் களையப்படுகின்றன',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். கல்வாரி மலையை அடைந்ததும், போர்வீரர்கள் இயேசுவின் ஆடைகளை இரக்கமின்றி உரிந்து, அவருடைய காயங்களை மீண்டும் கிழித்ததைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how Jesus was stripped of His garments by the executioners, re-opening His bleeding wounds.",
    },
    {
      'title_en': 'Station 11: Jesus is nailed to the Cross', 'title_ta': '11-ம் நிலயம்: இயேசு சிலுவையில் அறையப்படுகிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இயேசுவைச் சிலுவையில் கிடத்தி, அவருடைய கைகளிலும் கால்களிலும் கொடூரமான ஆணிகளை அறைந்ததைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider Jesus, thrown down upon the cross, offering His hands and feet to be nailed.",
    },
    {
      'title_en': 'Station 12: Jesus dies on the Cross', 'title_ta': '12-ம் நிலயம்: இயேசு சிலுவையில் மரிக்கிறார்',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். மூன்று மணி நேரம் சிலுவையில் கடும் வேதனை அனுபவித்த பின், நமக்காகத் தன் உயிரை தந்தையிடம் ஒப்படந்து இயேசு மரித்ததைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how Jesus, after three hours of agony on the cross, abandoned Himself to the weight of His body and died.",
    },
    {
      'title_en': 'Station 13: Jesus is taken down from the Cross', 'title_ta': '13-ம் நிலயம்: இயேசுவின் திருவுடல் சிலுவையிலிருந்து இறக்கப்படுகிறது',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இயேசுவின் திருவுடலைச் சிலுவையிலிருந்து இறக்கி, வியாகுல மாதாவின் மடியில் கிடத்தியதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how two of His disciples took Jesus down from the cross and placed Him in the arms of His afflicted Mother.",
    },
    {
      'title_en': 'Station 14: Jesus is laid in the tomb', 'title_ta': '14-ம் நிலயம்: இயேசுவின் திருவுடல் கல்லறையில் அடக்கம் செய்யப்படுகிறது',
      'body_ta': "திவ்விய இயேசுவே, உம்மை ஆராதித்து வணங்குகிறோம். ஏனயெனில் உமது திருச்சிலுவையால் உலகத்தை மீட்டருளினீர். இயேசுவின் சீடர்கள் அவருடைய திருவுடலை ஒரு புதிய கல்லறையில் அடக்கம் செய்து, கல்லை மூடியதைத் தியானிப்போம்.",
      'body_en': "We adore You, O Christ, and we praise You. Because by Your holy cross You have redeemed the world. Consider how the disciples carried the body of Jesus to its burial and closed the tomb.",
    },
    {
      'title_en': 'Closing Prayer', 'title_ta': 'இறுதி ஜெபம்',
      'body_ta': "எல்லாம் வல்ல இறைவா! உமது திருமகன் இயேசுவின் பாடுகள், மரணம் மற்றும் உயிர்ப்பின் வழியாக எங்களைப் பாவத்திலிருந்தும் மரணத்திலிருந்தும் மீட்டீர். இயேசுவின் சிலுவைப் பாதையைத் தியானித்த நாங்கள், அவருடைய உயிர்ப்பின் மகிமையிலும் பங்குபெற அருள்தாரும். ஆமென்.",
      'body_en': "O God, who by the Passion, Death, and Resurrection of Your Son, Jesus Christ, has delivered us from the slavery of sin and death, grant that we who have meditated on His holy Way of the Cross may share in the glory of His resurrection. Amen.",
    },
  ]
};

final Map<String, dynamic> rosaryData = {
  'category_en': 'Holy Rosary',
  'category_ta': 'பரிசுத்த ஜெபமாலை',
  'icon': Icons.adjust,
  'prayers': [
    {
      'title_en': 'Opening Prayers', 'title_ta': 'ஆரம்ப ஜெபங்கள்',
      'body_ta': "(சிலுவை அடையாளம் வரைதல்) தந்தை, மகன், தூய ஆவியாரின் பெயராலே. ஆமென். நம்பிக்கை பிரமாணம் சொல்லவும். 1 கர்த்தர் கற்பித்த ஜெபம், 3 அருள்நிறைந்த மரியே (விசுவாசம், நம்பிக்கை, அன்பு வளர), மற்றும் 1 திரித்துவப் புகழ் சொல்லவும்.",
      'body_en': "Make the Sign of the Cross. Recite the Apostles' Creed, 1 Our Father, 3 Hail Marys, 1 Glory Be.",
    },
    {
      'title_en': 'The Joyful Mysteries (Mon, Sat)', 'title_ta': 'மகிழ்ச்சி நிறை மறைபொருள்கள் (திங்கள், சனி)',
      'body_ta': "1. கபிரியேல் தூதர் கன்னி மரியாளுக்கு மங்கள வார்த்தை சொன்னதை தியானிப்போம். 2. கன்னி மரியாள் எலிசபெத்தம்மாளை சந்தித்ததை தியானிப்போம். 3. இயேசு கிறிஸ்து மாட்டுத் தொழுவத்தில் பிறந்ததை தியானிப்போம். 4. இயேசுவை தேவாலயத்தில் காணிக்கையாக ஒப்புக்கொடுத்ததை தியானிப்போம். 5. காணாமற்போன சிறுவன் இயேசுவை தேவாலயத்தில் கண்டடைந்ததை தியானிப்போம். (ஒவ்வொரு மறைபொருளுக்கும்: 1 பரலோக மந்திரம், 10 அருள்நிறைந்த மரியே, 1 திரித்துவப் புகழ், 1 பாத்திமா செபம்).",
      'body_en': "1. The Annunciation. 2. The Visitation. 3. The Nativity. 4. The Presentation. 5. The Finding of Jesus in the Temple.",
    },
    {
      'title_en': 'The Luminous Mysteries (Thu)', 'title_ta': 'ஒளி நிறை மறைபொருள்கள் (வியாழன்)',
      'body_ta': "1. இயேசு யோர்தான் நதியில் திருமுழுக்கு பெற்றதை தியானிப்போம். 2. கானா ஊர் திருமணத்தில் தண்ணீரை திராட்சை இரசமாக மாற்றியதை தியானிப்போம். 3. இயேசு இறையாட்சியை அறிவித்து மனம் திரும்ப அழைத்ததை தியானிப்போம். 4. தாபோர் மலையில் இயேசு தோற்றம் மாறியதை தியானிப்போம். 5. இயேசு நற்கருணையை ஏற்படுத்தியதை தியானிப்போம்.",
      'body_en': "1. The Baptism in the Jordan. 2. The Wedding at Cana. 3. The Proclamation of the Kingdom. 4. The Transfiguration. 5. The Institution of the Eucharist.",
    },
    {
      'title_en': 'The Sorrowful Mysteries (Tue, Fri)', 'title_ta': 'துயர நிறை மறைபொருள்கள் (செவ்வாய், வெள்ளி)',
      'body_ta': "1. இயேசு கெத்சமனி பூங்காவனத்தில் இரத்த வேர்வை சிந்தியதை தியானிப்போம். 2. இயேசு கற்றூணில் கட்டப்பட்டு அடிக்கப்பட்டதை தியானிப்போம். 3. இயேசுவுக்கு முள்முடி சூட்டப்பட்டதை தியானிப்போம். 4. இயேசு சிலுவையைச் சுமந்து கல்வாரி மலைக்குச் சென்றதை தியானிப்போம். 5. இயேசு சிலுவையில் அறையப்பட்டு மரித்ததை தியானிப்போம்.",
      'body_en': "1. The Agony in the Garden. 2. The Scourging at the Pillar. 3. The Crowning with Thorns. 4. The Carrying of the Cross. 5. The Crucifixion.",
    },
    {
      'title_en': 'The Glorious Mysteries (Wed, Sun)', 'title_ta': 'மகிமை நிறை மறைபொருள்கள் (புதன், ஞாயிறு)',
      'body_ta': "1. இயேசு மரித்தோரிலிருந்து உயிர்த்தெழுந்ததை தியானிப்போம். 2. இயேசு விண்ணேற்றமடைந்ததை தியானிப்போம். 3. தூய ஆவியானவர் திருத்தூதர்கள் மற்றும் அன்னை மரியாள் மீது இறங்கி வந்ததை தியானிப்போம். 4. அன்னை மரியாள் உடலோடும் ஆத்மாவோடும் விண்ணேற்பு அடைந்ததை தியானிப்போம். 5. அன்னை மரியாளுக்கு விண்ணக மண்ணக அரசியாக முடிசூட்டப்பட்டதை தியானிப்போம்.",
      'body_en': "1. The Resurrection. 2. The Ascension. 3. The Descent of the Holy Spirit. 4. The Assumption. 5. The Coronation of Mary.",
    },
    {
      'title_en': 'Hail Holy Queen (Salve Regina)', 'title_ta': 'பரிசுத்த கன்னி மரியாயே (இறுதி ஜெபம்)',
      'body_ta': "பரிசுத்த கன்னி மரியாயே, இரக்கத்தின் தாயே வாழ்க! எங்கள் ஜீவியமே, எங்கள் தஞ்சமே, எங்கள் மதுரமே வாழ்க! பரதேசிகளாயிருக்கிற நாங்கள் ஏவாளின் மக்கள், உம்மைப் பார்த்துக் கூப்பிடுகிறோம். இந்தக் கண்ணீர்ப் பள்ளத்தாக்கிலே நின்று அழுது புலம்பி, உம்மையே நோக்கிப் பெருமூச்சு விடுகிறோம். ஆதலால் எங்களுக்காக மன்றாடுகிற தயையுள்ள தாயே! உம்முடைய இரக்கமுள்ள கண்களை எங்கள் பேரில் திருப்பியருளும். இதன்றியும் நாங்கள் இந்தப் பரதேசத்தை விட்டுக் கடந்த பின், உம்முடைய திருவயிற்றின் ஆசீர்வாதமுடைய கனியாகிய இயேசுநாதரை எங்களுக்குத் தந்தருளும். கிருபாகரியே, தயாபரியே, பேரின்ப ரசமுள்ள கன்னி மரியாயே! இயேசு கிறிஸ்துவின் வாக்குறுதிகளுக்கு நாங்கள் தகுதியுள்ளவர்களாகும்படி, இறைவனின் தூய அன்னையே எங்களுக்காக மன்றாடும். ஆமென்.",
      'body_en': "Hail, Holy Queen, Mother of Mercy, our life, our sweetness, and our hope. To thee do we cry, poor banished children of Eve. To thee do we send up our sighs, mourning and weeping in this valley of tears. Turn then, most gracious advocate, thine eyes of mercy toward us, and after this our exile, show unto us the blessed fruit of thy womb, Jesus. O clement, O loving, O sweet Virgin Mary! Pray for us, O Holy Mother of God, that we may be made worthy of the promises of Christ. Amen.",
    },
    {
      'title_en': 'Litany of Loreto', 'title_ta': 'மாதா பிராத்தனை (லொரேட்டோ மன்றாட்டு)',
      'body_ta': "ஆண்டவரே இரக்கமாயிரும். கிறிஸ்துவே இரக்கமாயிரும். கிறிஸ்துவே எங்கள் மன்றாட்டைக் கேட்டருளும். கிறிஸ்துவே எங்கள் மன்றாட்டை நன்றாகக் கேட்டருளும். விண்ணகத் தந்தையாகிய இறைவா - எங்கள் மேல் இரக்கமாயிரும். உலகத்தை மீட்ட சுதனாகிய இறைவா - எங்கள் மேல் இரக்கமாயிரும். தூய ஆவியாகிய இறைவா - எங்கள் மேல் இரக்கமாயிரும். மூவொரு கடவுளாகிய ஒரே இறைவா - எங்கள் மேல் இரக்கமாயிரும். புனித மரியாயே - எங்களுக்காக வேண்டிக்கொள்ளும். புனித இறைவனின் தாயே - எங்களுக்காக வேண்டிக்கொள்ளும். கன்னியரில் சிறந்த கன்னிகையே - எங்களுக்காக வேண்டிக்கொள்ளும். உலகின் பாவங்களைப் போக்கும் இறைவனின் செம்மறியே - எங்கள் பாவங்களைப் பொறுத்தருளும். உலகின் பாவங்களைப் போக்கும் இறைவனின் செம்மறியே - எங்கள் மன்றாட்டைக் கேட்டருளும். உலகின் பாவங்களைப் போக்கும் இறைவனின் செம்மறியே - எங்கள் மேல் இரக்கமாயிரும். ஜெபிப்போமாக: இறைவா! முழு மனதோடு உம்மை வணங்கும் இந்தக் குடும்பத்தைப் பாரும். எப்பொழுதும் கன்னியான புனித மரியாளுடைய வேண்டுதலால், எங்களைச் சகல சத்துருக்களிடையிநின்றும் காப்பாற்றும். எங்கள் ஆண்டவராகிய கிறிஸ்து வழியாக உம்மை மன்றாடுகிறோம். ஆமென்.",
      'body_en': "Lord have mercy. Christ have mercy. Lord have mercy. Christ hear us. Christ graciously hear us. God, the Father of heaven, have mercy on us. God the Son, Redeemer of the world, have mercy on us. God the Holy Spirit, have mercy on us. Holy Trinity, one God, have mercy on us. Holy Mary, pray for us. Holy Mother of God, pray for us. Holy Virgin of virgins, pray for us. Lamb of God, who takes away the sins of the world, spare us, O Lord. Lamb of God, who takes away the sins of the world, graciously hear us, O Lord. Lamb of God, who takes away the sins of the world, have mercy on us. Let us pray. Grant, we beseech Thee, O Lord God, that we Thy servants may enjoy perpetual health of mind and body and by the glorious intercession of the Blessed Mary, ever Virgin, be delivered from present sorrow and enjoy eternal happiness. Through Christ Our Lord. Amen.",
    },
  ]
};

final Map<String, dynamic> otherPrayersData = {
  'category_en': 'Other Prayers',
  'category_ta': 'பிற ஜெபங்கள்',
  'icon': Icons.menu_book_outlined,
  'prayers': [
    {
      'title_en': 'The Angelus', 'title_ta': 'மூவேளை ஜெபம்',
      'body_ta': "ஆண்டவருடைய தூதர் மரியாளுக்குத் தூது உரைத்தார். அவள் தூய ஆவியாரால் கருவுற்றாள். (அருள்நிறைந்த மரியே...) இதோ ஆண்டவரின் அடிமை. உமது வார்த்தையின்படியே எனக்காகட்டும். (அருள்நிறைந்த மரியே...) வாக்கு மனிதர் ஆனார். நம்மிடையே குடிகொண்டார். (அருள்நிறைந்த மரியே...) இயேசு கிறிஸ்துவின் வாக்குறுதிகளுக்கு நாங்கள் தகுதியுள்ளவர்களாகும்படி, இறைவனின் தூய அன்னையே எங்களுக்காக மன்றாடும். ஜெபிப்போமாக: இறைவா, தூதர் அறிவித்தபடியே உமது திருமகன் மனிதரானதை நாங்கள் அறிந்திருக்கிறோம். அவருடைய பாடுகளினாலும், சிலுவையினாலும் நாங்கள் உயிர்ப்பின் மகிமையை அடைய உமது அருளைப் பொழிவீராக. எங்கள் ஆண்டவராகிய இயேசு கிறிஸ்து வழியாக உம்மை மன்றாடுகிறோம். ஆமென்.",
      'body_en': "The Angel of the Lord declared to Mary: And she conceived of the Holy Spirit. (Hail Mary...) Behold the handmaid of the Lord: Be it done unto me according to Thy word. (Hail Mary...) And the Word was made Flesh: And dwelt among us. (Hail Mary...) Pray for us, O Holy Mother of God, that we may be made worthy of the promises of Christ. Let us pray: Pour forth, we beseech Thee, O Lord, Thy grace into our hearts; that we, to whom the incarnation of Christ, Thy Son, was made known by the message of an angel, may by His Passion and Cross be brought to the glory of His Resurrection, through the same Christ Our Lord. Amen.",
    },
    {
      'title_en': 'Divine Mercy Chaplet', 'title_ta': 'இறை இரக்கக் கொண்டை மணிமாலை',
      'body_ta': "(ஜெபமாலையில் சொல்லவும்) தொடக்கத்தில்: 1 பரலோக மந்திரம், 1 மங்கள வார்த்தை ஜெபம், 1 விசுவாசப் பிரமாணம். பெரிய மணியில்: நித்திய பிதாவே! எங்கள் பாவங்கள் மற்றும் முழு உலகத்தின் பாவங்களுக்காகப் பரிகாரமாக உமது அன்பு மகனும் எங்கள் ஆண்டவருமாகிய இயேசு கிறிஸ்துவின் திருவுடல், திருஇரத்தம், ஆன்மா மற்றும் தெய்வீகத்தன்மையை உமக்கு ஒப்புக்கொடுக்கிறோம். சிறிய மணிகளில் (10 முறை): இயேசுவின் துயரமிக்கப் பாடுகளின் வழியாக - எங்கள் மீதும் முழு உலகத்தின் மீதும் இரக்கமாயிரும். முடிவில் (3 முறை): தூயவரான இறைவா, தூய வல்லவரே, தூய இறவாமல் இருப்பவரே, எங்கள் மீதும் முழு உலகத்தின் மீதும் இரக்கமாயிரும்.",
      'body_en': "(On Rosary Beads) Start with: 1 Our Father, 1 Hail Mary, 1 Apostles Creed. On Large Beads: Eternal Father, I offer You the Body and Blood, Soul and Divinity of Your dearly beloved Son, Our Lord Jesus Christ, in atonement for our sins and those of the whole world. On Small Beads (10 times): For the sake of His sorrowful Passion - have mercy on us and on the whole world. Conclude with (3 times): Holy God, Holy Mighty One, Holy Immortal One, have mercy on us and on the whole world.",
    },
    {
      'title_en': 'Grace Before Meals', 'title_ta': 'உணவுக்கு முன் ஜெபம்',
      'body_ta': "ஆண்டவரே, எங்களையும் நாங்கள் உண்ணப் போகும் இந்த உணவையும் ஆசீர்வதித்தருளும். உமது கொடையால் நாங்கள் பெறும் இவ்வுணவை உமது திருமகனும் எங்கள் ஆண்டவருமாகிய இயேசு கிறிஸ்து வழியாக ஆசீர்வதியும். ஆமென்.",
      'body_en': "Bless us, O Lord, and these Thy gifts, which we are about to receive from Thy bounty, through Christ our Lord. Amen.",
    },
    {
      'title_en': 'Prayer for the Sick', 'title_ta': 'நோயாளிகளுக்கான ஜெபம்',
      'body_ta': "இரக்கமுள்ள இறைவா, நோயுற்றிருக்கும் எங்கள் சகோதர சகோதரிகளுக்காக மன்றாடுகிறோம். உமது குணமாக்கும் கரத்தை அவர்கள் மீது நீட்டி, உடல் மற்றும் உள்ளத்தின் ஆரோக்கியத்தை அருளுமாறு வேண்டுகிறோம். ஆமென்.",
      'body_en': "Merciful God, we pray for our sick brothers and sisters. Stretch forth Your healing hand upon them, granting them health of mind and body. Amen.",
    },
    {
      'title_en': 'Consecration of the Family', 'title_ta': 'குடும்ப ஒப்புக்கொடுத்தல் ஜெபம்',
      'body_ta': "இயேசுவின் திரு இருதயமே, இன்று எங்கள் குடும்பத்தை உமக்கு ஒப்புக்கொடுக்கிறோம். எங்கள் வீட்டில் அமைதியும், அன்பும், மகிழ்ச்சியும் நிறைந்திருக்கச் செய்தருளும். ஆமென்.",
      'body_en': "Sacred Heart of Jesus, today we consecrate our family to You. May peace, love, and joy overflow in our home always. Amen.",
    },
    {
      'title_en': 'Act of Contrition', 'title_ta': 'மனஸ்தாப மந்திரம்',
      'body_ta': "என் இறைவா! நன்மை நிறைந்தவர் நீர். அனைத்திற்கும் மேலாக அன்புக்குரியவர் நீர். என் பாவங்களால் உம்மை மனம் நோகச் செய்துவிட்டேன். ஆகவே, நான் செய்த பாவங்களை வெறுக்கிறேன். உமது அருளுதவியால் இனிமேல் பாவம் செய்வதில்லை என்றும், பாவத்திற்கு ஏதுவான சூழ்நிலைகளை விலக்குவேன் என்றும் உறுதி கூறுகிறேன். ஆமென்.",
      'body_en': "O my God, I am heartily sorry for having offended Thee, and I detest all my sins because of Thy just punishments, but most of all because they offend Thee, my God, Who art all-good and deserving of all my love. I firmly resolve, with the help of Thy grace, to sin no more and to avoid the near occasions of sin. Amen.",
    },
    {
      'title_en': 'I Confess (Confiteor)', 'title_ta': 'பாவ அறிக்கை (எல்லாம் வல்ல இறைவனிடம்)',
      'body_ta': "எல்லாம் வல்ல இறைவனிடமும், சகோதர சகோதரிகளே, உங்களிடமும் நான் பாவி என ஏற்றுக்கொள்கிறேன். ஏனெனில் என் சிந்தனையாலும், சொல்லாலும், செயலாலும், கடமை தவறியதாலும் பாவங்கள் பல செய்தேன். (மார்பில் தட்டி) என் பாவமே! என் பாவமே! என் பெரும் பாவமே! ஆகையால் இப்பொழுது எப்பொழுதும் கன்னியான புனித மரியாளையும், வானதூதர் புனிதர் அனைவரையும், சகோதர சகோதரிகளே, உங்களையும் நம் இறைவனாகிய ஆண்டவரிடம் எனக்காக வேண்டிக்கொள்ள மன்றாடுகிறேன். ஆமென்.",
      'body_en': "I confess to almighty God and to you, my brothers and sisters, that I have greatly sinned, in my thoughts and in my words, in what I have done and in what I have failed to do, (strike breast) through my fault, through my fault, through my most grievous fault; therefore I ask blessed Mary ever-Virgin, all the Angels and Saints, and you, my brothers and sisters, to pray for me to the Lord our God. Amen.",
    },
    {
      'title_en': 'The Memorare', 'title_ta': 'மிகவும் இரக்கமுள்ள தாயே (மெமொராரே)',
      'body_ta': "மிகவும் இரக்கமுள்ள தாயே! உமது அடைக்கலமாக ஓடிவந்து, உம்முடைய உபகாரங்களை இரந்து, உம்முடைய மன்றாட்டுகளைக் கேட்ட ஒருவனாகிலும் உம்மால் கைவிடப்பட்டதாக ஒருபோதும் உலகில் கேள்விப்பட்டதில்லை என்று நினைத்தருளும். கன்னியருடைய ராக்கினியான கன்னிகையே! தயையுள்ள தாயே! இப்படிப்பட்ட நம்பிக்கையால் ஏவப்பட்டு உமது திருப்பாதத்தை அண்டி வருகிறேன். பெருமூச்சுவிட்டு அழுது பாவியாகிய நான் உமது தயாபரத்தைக் காத்துக்கொண்டு உமது சமுகத்தில் நிற்கிறேன். அவதரித்த வார்த்தையின் தாயே! என் மன்றாட்டையைப் புறக்கணியாமல் தயாபரியாய் கேட்டுத் தந்தருளும். ஆமென்.",
      'body_en': "Remember, O most gracious Virgin Mary, that never was it known that anyone who fled to thy protection, implored thy help, or sought thine intercession was left unaided. Inspired by this confidence, I fly unto thee, O Virgin of virgins, my Mother; to thee do I come, before thee I stand, sinful and sorrowful. O Mother of the Word Incarnate, despise not my petitions, but in thy mercy hear and answer me. Amen.",
    },
  ]
};

// ==========================================
// 2. MAIN PRAYER SCREEN 
// ==========================================

class PrayerListScreen extends StatefulWidget {
  final bool isTamil;
  final Color? liturgicalColor; 

  const PrayerListScreen({super.key, required this.isTamil, this.liturgicalColor});

  @override
  _PrayerListScreenState createState() => _PrayerListScreenState();
}

class _PrayerListScreenState extends State<PrayerListScreen> {
  
  final List<Map<String, dynamic>> mainScreenPrayers = [
    dailyPrayersData,
    otherPrayersData,
  ];

  @override
  Widget build(BuildContext context) {
    // ✅ Properly using the centralized theme color passed down
    Color mainColor = widget.liturgicalColor ?? Theme.of(context).primaryColor;
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color titleColor = isDark ? Colors.white : Colors.black87;
    Color bodyColor = isDark ? Colors.grey[300]! : Colors.grey[800]!;

    return Scaffold(
      backgroundColor: bgColor,
      
      // ✅ SIDE MENU (DRAWER)
      drawer: Drawer(
        backgroundColor: cardColor,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: mainColor),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.church, size: 50, color: Colors.white), // Standardized to white
                  const SizedBox(height: 10),
                  Text(
                    widget.isTamil ? "சிறப்பு ஜெபங்கள்" : "Special Prayers",
                    style: GoogleFonts.hindMadurai(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
            
            ListTile(
              leading: Icon(Icons.church_outlined, color: mainColor),
              title: Text(widget.isTamil ? "நவநாள் ஜெபங்கள்" : "Novena Prayers", style: TextStyle(color: titleColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context); 
                Navigator.push(context, MaterialPageRoute(builder: (context) => SpecificPrayerScreen(
                  category: novenaPrayersData, isTamil: widget.isTamil, liturgicalColor: mainColor
                )));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),

            ListTile(
              leading: Icon(Icons.add_circle_outline, color: mainColor),
              title: Text(widget.isTamil ? "சிலுவைப் பாதை" : "Way of the Cross", style: TextStyle(color: titleColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => SpecificPrayerScreen(
                  category: wayOfCrossData, isTamil: widget.isTamil, liturgicalColor: mainColor
                )));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),

            ListTile(
              leading: Icon(Icons.adjust, color: mainColor),
              title: Text(widget.isTamil ? "பரிசுத்த ஜெபமாலை" : "Holy Rosary", style: TextStyle(color: titleColor, fontSize: 16)),
              trailing: const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
              onTap: () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => SpecificPrayerScreen(
                  category: rosaryData, isTamil: widget.isTamil, liturgicalColor: mainColor
                )));
              },
            ),
            Divider(color: Colors.grey.withValues(alpha: 0.2)),
            
            ListTile(
              leading: Icon(Icons.share, color: mainColor),
              title: Text(widget.isTamil ? "பகிர்" : "Share App", style: TextStyle(color: titleColor)),
              onTap: () {
                Navigator.pop(context); 
                Share.share("Download Anbin Kaditham!");
              },
            ),

            ListTile(
              leading: Icon(Icons.info_outline, color: mainColor),
              title: Text(widget.isTamil ? "எங்களை பற்றி" : "About Us", style: TextStyle(color: titleColor)),
              onTap: () {
                Navigator.pop(context); 
                Navigator.push(
                  context, 
                  MaterialPageRoute(builder: (context) => AboutUsScreen(isTamil: widget.isTamil))
                );
              },
            ),
          ],
        ),
      ),

      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        title: Text(
          widget.isTamil ? "ஜெபங்கள்" : "Prayers",
          style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: mainScreenPrayers.length,
        itemBuilder: (context, catIndex) {
          final category = mainScreenPrayers[catIndex];
          
          return Card(
            color: cardColor,
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: true, 
                iconColor: mainColor, // ✅ Dynamically syncs with liturgical color
                collapsedIconColor: Colors.grey,
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: mainColor.withValues(alpha: 0.1), // ✅ Dynamically syncs
                    shape: BoxShape.circle,
                  ),
                  child: Icon(category['icon'], color: mainColor, size: 22),
                ),
                title: Text(
                  widget.isTamil ? category['category_ta'] : category['category_en'],
                  style: GoogleFonts.hindMadurai(
                    fontSize: 18, 
                    fontWeight: FontWeight.bold,
                    color: mainColor
                  ),
                ),
                // ✅ Added <Widget> cast and passes mainColor properly
                children: (category['prayers'] as List<dynamic>).map<Widget>((prayer) {
                  return PrayerExpansionItem(
                    prayer: prayer, 
                    isTamil: widget.isTamil, 
                    mainColor: mainColor, 
                    titleColor: titleColor, 
                    bodyColor: bodyColor
                  );
                }).toList(),
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 3. SUB SCREEN FOR SPECIFIC PRAYERS
// ==========================================

class SpecificPrayerScreen extends StatelessWidget {
  final Map<String, dynamic> category;
  final bool isTamil;
  final Color? liturgicalColor; 

  const SpecificPrayerScreen({
    super.key, 
    required this.category, 
    required this.isTamil, 
    this.liturgicalColor,
  });

  @override
  Widget build(BuildContext context) {
    Color mainColor = liturgicalColor ?? Theme.of(context).primaryColor;
    bool isDark = Theme.of(context).brightness == Brightness.dark;
    
    Color bgColor = isDark ? const Color(0xFF121212) : const Color(0xFFF5F6FA);
    Color cardColor = isDark ? const Color(0xFF1E1E1E) : Colors.white;
    Color titleColor = isDark ? Colors.white : Colors.black87;
    Color bodyColor = isDark ? Colors.grey[300]! : Colors.grey[800]!;

    List<dynamic> prayers = category['prayers'];

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        backgroundColor: mainColor,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil ? category['category_ta'] : category['category_en'],
          style: GoogleFonts.hindMadurai(fontWeight: FontWeight.bold, color: Colors.white),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(15),
        itemCount: prayers.length,
        itemBuilder: (context, index) {
          final prayer = prayers[index];
          return Card(
            color: cardColor,
            elevation: 2,
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: PrayerExpansionItem(
                prayer: prayer, 
                isTamil: isTamil, 
                mainColor: mainColor, // ✅ Passes the liturgical color explicitly
                titleColor: titleColor, 
                bodyColor: bodyColor
              ),
            ),
          );
        },
      ),
    );
  }
}

// ==========================================
// 4. REUSABLE EXPANSION ITEM (Independent)
// ==========================================

class PrayerExpansionItem extends StatelessWidget {
  final dynamic prayer;
  final bool isTamil;
  final Color mainColor; // ✅ Changed variable from gold to mainColor
  final Color titleColor;
  final Color bodyColor;

  const PrayerExpansionItem({
    super.key, 
    required this.prayer, 
    required this.isTamil, 
    required this.mainColor, // ✅ Changed required constructor var
    required this.titleColor, 
    required this.bodyColor
  });

  @override
  Widget build(BuildContext context) {
    String pTitle = isTamil ? prayer['title_ta'] : prayer['title_en'];
    String pBody = isTamil ? prayer['body_ta'] : prayer['body_en'];

    return ExpansionTile(
      tilePadding: const EdgeInsets.symmetric(horizontal: 20),
      iconColor: mainColor, // ✅ Matches Liturgical Color
      collapsedIconColor: Colors.grey,
      leading: Icon(Icons.menu_book, size: 18, color: mainColor), // ✅ Matches Liturgical Color
      title: Text(
        pTitle,
        style: GoogleFonts.hindMadurai(
          fontSize: 16, 
          fontWeight: FontWeight.w600, 
          color: titleColor
        ),
      ),
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Divider(color: Colors.grey.withValues(alpha: 0.2)),
              const SizedBox(height: 10),
              
              Text(
                pBody,
                style: GoogleFonts.hindMadurai(
                  fontSize: 16, 
                  height: 1.8, 
                  color: bodyColor
                ),
              ),
              const SizedBox(height: 15),
              
              Align(
                alignment: Alignment.bottomRight,
                child: TextButton.icon(
                  onPressed: () {
                    Share.share("$pTitle\n\n$pBody");
                  },
                  icon: Icon(Icons.share, size: 18, color: mainColor), // ✅ Matches Liturgical Color
                  label: Text(
                    isTamil ? "பகிர்" : "Share",
                    style: TextStyle(color: mainColor, fontWeight: FontWeight.bold), // ✅ Matches Liturgical Color
                  ),
                ),
              ),
            ],
          ),
        )
      ],
    );
  }
}