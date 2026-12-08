import 'package:flutter/foundation.dart';

enum AppLanguage { english, bisaya }

final appLanguage = ValueNotifier<AppLanguage>(AppLanguage.english);

const _bisayaStrings = <String, String>{
  'Settings': 'Mga Setting',
  'Offline learning': 'Pagkat-on bisan walay internet',
  'Student': 'Estudyante',
  'BUS ROUTE': 'AGIANAN SA BUS',
  '8 cities': '8 ka siyudad',
  'We will ride to 8 destinations. Each stop has a new math skill, a discussion, guided examples, and two activities.': 'Moadto kita sa 8 ka dapit. Sa matag hunongan, makakat-on ka og bag-ong matematika pinaagi sa panaghisgot, mga pananglitan, ug duha ka aktibidad.',
  'Follow the examples from the': 'Sunda ang mga pananglitan sa',
  'Start a new ride?': 'Magsugod og bag-ong biyahe?',
  'Reset saved progress': 'I-reset ang natipig nga kalamboan',
  'Animated discussion with captions and optional narration':
      'Animadong panaghisgot nga adunay mga caption ug opsyonal nga pagsaysay',
  'Topic video discussion Â· play, pause, and replay anytime': 'Bidyo sa panaghisgot Â· patukar, ihunong, o ipatukar pag-usab bisan kanus-a',
  'Lessons, examples, questions, and progress are stored locally. Weeks 1â€“5 use topic videos; Week 6 keeps its narrated lesson.': 'Gitipigan dinhi sa device ang mga leksyon, pananglitan, pangutana, ug kalamboan. Bidyo ang gigamit sa Semana 1â€“5; nagpabilin ang gisaysay nga leksyon sa Semana 6.',
  'English is the app default. Choose Binisaya to show Cebuano translations.': 'English ang sinugdanang pinulongan. Pilia ang Binisaya aron mogamit og hubad sa Cebuano.',
  'Scoop up fractions, compare parts, and share fairly.':
      'Tun-i ang mga tipik, itandi ang mga bahin, ug pagbahin nga patas.',
  'Visit the animals and measure their food and mass.':
      'Bisitaha ang mga hayop ug sukda ang ilang pagkaon ug gibug-aton.',
  'Add market orders by lining up matching place values.': 'Idugang ang mga baligya pinaagi sa pagpahimutang sa parehas nga digit sa ilang kolum.',
  'Look for the rule that moves each number along the track.':
      'Pangitaa ang lagda nga gisunod sa matag numero sa agianan.',
  'Count riders, tickets, and prizes with equal groups.':
      'Ihap ang mga pasahero, tiket, ug premyo gamit ang patas nga mga grupo.',
  'Help the clockmakers find what remains after using or selling items.': 'Tabangi ang mga tigbuhat og orasan sa pagpangita sa nahibilin human makagamit o makabaligya og butang.',
  'Share shells, fish, and coconuts into equal groups.':
      'Bahina nga patas ang mga kabhang, isda, ug lubi.',
  'Explore toy shapes, solids, lines, and repeating designs.': 'Susihon ang mga porma sa dulaan, mga solidong porma, linya, ug balik-balik nga disenyo.',
  'A whole treat': 'Usa ka tibuok nga pagkaon',
  'Top and bottom numbers': 'Numerador ug denominator',
  'Compare the parts': 'Itandi ang mga bahin',
  'Same-size parts can join': 'Mapundok ang parehas og gidak-on nga mga bahin',
  'A whole bar': 'Usa ka tibuok nga bar',
  'Find what is left': 'Pangitaa ang nahibilin',
  'Line up place values': 'Ihan-ay ang mga digit sumala sa ilang puwesto',
  'Regroup when needed': 'Pagpundok pag-usab kon gikinahanglan',
  'Money change': 'Sukli sa kwarta',
  'equal groups': 'parehas nga mga grupo',
  'Multiply by place': 'Pagpadaghan sumala sa puwesto sa digit',
  'Larger groups': 'Mas dagkong grupo',
  'Arrays make groups visible':
      'Makita ang mga grupo pinaagi sa han-ay nga mga tuldok',
  'A pattern follows a rule': 'Nagsunod og lagda ang sumbanan',
  'Find the step': 'Pangitaa ang lakang',
  'Patterns can go down': 'Mahimong mokunhod ang mga sumbanan',
  'Check the rule': 'Susiha ang lagda',
  'Share equally': 'Bahina nga patas',
  'Use a multiplication fact': 'Gamita ang kamatuoran sa pagpadaghan',
  'Build a fact family': 'Paghimo og pamilya sa mga kamatuoran',
  'Check the equal groups': 'Susiha ang patas nga mga grupo',
  'Flat shapes': 'Patag nga mga porma',
  'Solid shapes': 'Mga porma nga lig-on',
  'Lines and paths': 'Mga linya ug agianan',
  'Look for relationships': 'Pangitaa ang mga kalambigitan',
  'You have arrived at School Station!':
      'Miabot na ka sa Estasyon sa Eskwelahan!',
  'Response recorded': 'Natipigan ang tubag',
  'Good try!': 'Maayo ang pagsulay!',
  'Correct answer: ': 'Hustong tubag: ',
  'The source file has no answer key, so this response is not scored.':
      'Walay tubag nga giya ang source file, busa walay puntos kining tubaga.',
  'Return to day overview': 'Balik sa kinatibuk-ang pahina sa adlaw',
  'Turn narration off': 'Palonga ang pagsaysay',
  'Read captions aloud': 'Basaha og kusog ang mga caption',
  'Skip movie ': 'Laktawi ang salida ',
  'Replay discussion': 'Ipatukar pag-usab ang panaghisgot',
  'Discussion Â· Examples Â· 2 activities':
      'Panaghisgot Â· Mga pananglitan Â· 2 ka aktibidad',
  'This worksheet refers to a picture that is missing from the DOCX file. This response is recorded without a score until the illustration is reviewed.': 'Naghisgot ang worksheet og hulagway nga wala sa DOCX file. Tipigan ang tubag nga walay puntos hangtod masusi ang hulagway.',
  'Activity 1 has not been marked complete. Please check the lesson file.':
      'Wala pa mahuman ang Aktibidad 1. Susiha ang file sa leksyon.',
  'One whole split into equal parts':
      'Usa ka tibuok nga gibahin sa patas nga mga bahin',
  'equal rows': 'parehas nga mga laray',
  'Ready to play offline': 'Andam na bisan walay internet',
  'Back': 'Balik',
  'Exit': 'Gawas',
  'Type your name to board the train.':
      'Isulat ang imong ngalan aron mosakay sa tren.',
  'TRIP MAP': 'MAPA SA BIYAHE',
  'School': 'Eskwelahan',
  'School Station': 'Estasyon sa Eskwelahan',
  'JOURNEY COMPLETE': 'NAHUMAN ANG BIYAHE',
  'Return to School Station': 'Balik sa Estasyon sa Eskwelahan',
  'Choose a learning day': 'Pilia ang adlaw sa pagkat-on',
  'Guided examples': 'Mga pananglitan nga giya',
  'worksheet.': 'worksheet.',
  'Start Activity 1': 'Sugdi ang Aktibidad 1',
  'Continue to guided examples': 'Padayon sa mga pananglitan',
  'Submit answer': 'Isumite ang tubag',
  'Your answer': 'Imong tubag',
  'What is your name?': 'Unsa imong ngalan?',
  'Welcome to NUMERIDE!': 'Maayong pag-abot sa NUMERIDE!',
  'Driver: Good day, passenger!': 'Drayber: Maayong adlaw, pasahero!',
  'This clears the saved name and all lesson progress on this device.': 'Papason niini ang natipig nga ngalan ug tanang kalamboan sa leksyon niini nga device.',
  'Keep progress': 'Tipigi ang kalamboan',
  'Clear progress': 'Papasa ang kalamboan',
  'Close': 'Sirad-i',
  'Audio': 'Tingog',
  'Background music': 'Musika sa background',
  'Music volume': 'Kusog sa musika',
  'Button and answer sounds': 'Mga tingog sa buton ug tubag',
  'Sound effects volume': 'Kusog sa mga sound effect',
  'Sound effects': 'Mga sound effect',
  'English': 'English',
  'Binisaya': 'Binisaya',
  'Language': 'Pinulongan',
  'Discussion': 'Panaghisgot',
  'Continue': 'Padayon',
  'Replay': 'Ipatukar pag-usab',
  'Replay video': 'Ipatukar pag-usab ang bidyo',
  'Play or pause': 'Patukar o ihunong kadiyot',
  'Full screen': 'Tibuok nga screen',
  'Playing lesson': 'Nagpatukar ang leksyon',
  'Paused': 'Gihunong kadiyot',
  'Complete': 'Nahuman',
  'All three days complete. Your next stop is ready when you are.':
      'Nahuman na ang tulo ka adlaw. Andam na ang sunod nga hunongan.',
  'Fraction': 'Tipik',
  'Fractions': 'Mga Tipik',
  'Mass Measurement': 'Pagsukod sa Gibug-aton',
  'Addition': 'Pagdugang',
  'Missing Number in Patterns': 'Wala nga Numero sa mga Sumbanan',
  'Multiplication': 'Pagpadaghan',
  'Subtraction': 'Pagbawas',
  'Division': 'Pagbahin',
  'Geometric Representation': 'Pagrepresentar sa mga Porma',
  'That is correct!': 'Husto kana!',
  'Not quite': 'Dili pa husto',
  'What fraction of the ice cream bar is shaded?':
      'Unsa nga tipik sa ice cream bar ang gikoloran?',
  'Saving activityâ€¦': 'Gitipigan ang aktibidadâ€¦',
  'Next questionâ€¦': 'Sunod nga pangutanaâ€¦',
  'This worksheet does not provide an answer key. This activity will be saved without a score.': 'Walay tubag nga giya sa worksheet. Tipigan kini nga aktibidad nga walay puntos.',
  'These questions could not be read from the source document.':
      'Dili mabasa ang mga pangutana gikan sa source document.',
  'Start the Bus!': 'Paandara ang Bus!',
  'What fraction of the sandwich did Sam eat?':
      'Unsa nga tipik sa sandwich ang gikaon ni Sam?',
  'What fraction of the popsicles are strawberry?':
      'Unsa nga tipik sa mga popsicle ang strawberry?',
  'What fraction has sprinkles?': 'Unsa nga tipik ang naay sprinkles?',
  'What fraction of the scoops are mango?':
      'Unsa nga tipik sa mga scoop ang mangga?',
  'What fraction of the mini cones are chocolate?':
      'Unsa nga tipik sa mga mini cone ang tsokolate?',
  'A fraction names equal parts of one whole. If an ice cream bar is cut into 8 equal parts, all 8 parts make one whole bar.': 'Ang tipik nagpakita sa patas nga mga bahin sa usa ka tibuok. Kon putlon ang ice cream bar ngadto sa 8 ka patas nga bahin, ang 8 ka bahin mao ang tibuok nga bar.',
  'The denominator tells how many equal parts make the whole. The numerator tells how many of those parts we are talking about.': 'Ang denominator nagsulti kon pila ka patas nga bahin ang anaa sa tibuok. Ang numerator nagsulti kon pila nianang mga bahina ang atong gihisgotan.',
  'When fractions have the same denominator, compare their numerators. With the same numerator, a larger denominator means smaller parts.': 'Kon parehas ang denominator sa mga tipik, itandi ang ilang numerator. Kon parehas ang numerator, mas gagmay ang mga bahin kon mas dako ang denominator.',
  'When denominators match, add or subtract the numerators and keep the denominator the same.': 'Kon parehas ang denominator, idugang o ibawas ang numerator ug pasagdi nga parehas ang denominator.',
  'Mass tells how heavy': 'Gipakita sa gibug-aton kon unsa kabug-at ang butang',
  'Kilograms and grams': 'Kilogram ug gram',
  'Make units match': 'Iparehas ang mga yunit',
  'Solve a mass story': 'Sulbara ang problema sa gibug-aton',
  'Small, light things are often measured in grams. Heavy things, like a grown elephant, are measured in kilograms.': 'Kasagarang sukdon sa gram ang gagmay ug gaan nga butang. Sukdon sa kilogram ang bug-at nga butang sama sa hamtong nga elepante.',
  'One kilogram is equal to 1,000 grams. To change kilograms to grams, multiply by 1,000.': 'Ang usa ka kilogram katumbas sa 1,000 ka gram. Aron ilisan ang kilogram ngadto sa gram, i-multiply sa 1,000.',
  'Before comparing two masses, write them in the same unit. Then compare the numbers.': 'Sa dili pa itandi ang duha ka gibug-aton, isulat una sila sa parehas nga yunit. Dayon itandi ang mga numero.',
  'For totals, add the masses. For how much is left, subtract. Keep track of the unit in your answer.': 'Aron makuha ang kinatibuk-an, idugang ang mga gibug-aton. Aron mahibaloan ang nahibilin, ibawas. Ayaw kalimti ang yunit sa tubag.',
  'Multiplication is a quick way to add the same number again and again. Count the groups and how many are in each group.': 'Paspas nga paagi ang pagpadaghan sa balik-balik nga pagdugang sa parehas nga numero. Ihapa ang mga grupo ug ang gidaghanon sa matag grupo.',
  'A triangle has three, a rectangle has four, and a circle has none.': 'Ang triyanggulo adunay tulo, ang rektanggulo adunay upat, ug ang lingin walay kilid.',
  'Put numbers in columns': 'Ibutang ang mga numero sa hustong kolum',
  'Add from the ones': 'Sugdi ang pagdugang sa mga usa',
  'Check each column': 'Susiha ang matag kolum',
  'Use addition in stories': 'Gamita ang pagdugang sa mga sugilanon',
  'In 5, 10, 15, each number goes up by 5. Keep using the same step to find the missing number.': 'Sa 5, 10, 15, mosaka og 5 ang matag numero. Padayona ang samang lakang aron makit-an ang nawalang numero.',
  'A pattern can also decrease. In 100, 90, 80, each number goes down by 10.': 'Mahimo usab nga mokunhod ang sumbanan. Sa 100, 90, 80, moubos og 10 ang matag numero.',
  'Put your missing number back into the sequence. The same change should work on both sides.': 'Ibutang pag-usab ang nawalang numero sa han-ay. Kinahanglan parehas ang kausaban sa wala ug tuo niini.',
  'For a two-digit number times a one-digit number, multiply the ones and tens, then combine their values.': 'Sa pagpadaghan sa duha ka digit nga numero ug usa ka digit, padagana una ang mga usa ug napulo, dayon ipundok ang ilang mga bili.',
  'For a two-digit number times another two-digit number, use place value to find each partial product and then add them.': 'Sa pagpadaghan sa duha ka numero nga adunay duha ka digit, gamita ang bili sa puwesto aron makuha ang matag bahin sa produkto, dayon idugang kini.',
  'An array arranges equal groups in rows and columns. It can help count coins, seats, or prizes.': 'Ang han-ay sa mga butang nagbutang sa patas nga mga grupo sa laray ug kolum. Makatabang kini sa pag-ihap sa sensilyo, lingkoranan, o premyo.',
  'Subtraction helps us find the difference or the amount that remains after some are taken away.': 'Ang pagbawas makatabang sa pagpangita sa kalainan o sa nahibilin human kuhaan og pipila.',
  'Write ones under ones, tens under tens, and hundreds under hundreds before subtracting.': 'Ihan-ay ang mga usa ilalom sa usa, napulo ilalom sa napulo, ug gatos ilalom sa gatos sa dili pa mobawas.',
  'If a top digit is too small to subtract, regroup from the place to its left, then finish that column.': 'Kon gamay ra kaayo ang ibabaw nga digit aron bawasan, manghulam gikan sa puwesto sa wala, dayon humanon ang kolum.',
  'To find change, subtract the cost from the amount paid. Include the money unit in the answer.': 'Aron makuha ang sukli, bawasa ang presyo gikan sa gibayad. Iapil ang yunit sa kwarta sa tubag.',
  'Division tells how many are in each equal group, or how many equal groups can be made.': 'Ang pagbahin nagsulti kon pila ang anaa sa matag patas nga grupo, o pila ka patas nga grupo ang mahimo.',
  'Think of the multiplication fact that makes the total. If 4 times 5 is 20, then 20 divided by 4 is 5.': 'Hunahunaa ang kamatuoran sa pagpadaghan nga makahatag sa kinatibuk-an. Kon 4 Ã— 5 = 20, nan ang 20 Ã· 4 = 5.',
  'Multiplication and division are related. The same three numbers can make a multiplication fact and its division facts.': 'Magkadugtong ang pagpadaghan ug pagbahin. Ang samang tulo ka numero makahimo og pahayag sa pagpadaghan ug mga pahayag sa pagbahin.',
  'Multiply the group size by the number of groups. It should equal the starting total.': 'Ipadaghan ang gidak-on sa grupo sa gidaghanon sa mga grupo. Kinahanglan katumbas kini sa sinugdanang kinatibuk-an.',
  'Plane shapes are flat. Notice their sides and corners: a triangle has three, a rectangle has four, and a circle has none.': 'Patag ang mga porma sa eroplano. Tan-awa ang mga kilid ug kanto niini: tulo ang triyanggulo, upat ang rektanggulo, ug walay kanto ang lingin.',
  'Solid shapes take up space. A ball is like a sphere, a party hat is like a cone, and a toy drum is like a cylinder.': 'Ang mga solidong porma adunay gidaghanon. Sama sa sphere ang bola, cone ang kalo sa pista, ug cylinder ang tambol nga dulaan.',
  'A line continues both ways. A line segment has two endpoints, and a ray starts at one endpoint and continues one way.': 'Nagpadayon sa duha ka direksiyon ang linya. Duha ang tumoy sa line segment, samtang ang ray magsugod sa usa ka tumoy ug mopadayon sa usa ka direksiyon.',
  'Parallel lines never meet. Perpendicular lines meet at a square corner. Matching halves show symmetry.': 'Dili magtagbo ang magkaparalelong linya. Magtagbo sa hustong anggulo ang magkatindog nga linya. Nagpakita og simetriya ang duha ka magkaparehas nga bahin.',
  'WEEK': 'SEMANA',
  'Day': 'Adlaw',
  'Example': 'Pananglitan',
  'n stars': 'n ka bituon',
  'Line up ones with ones, tens with tens, hundreds with hundreds, and thousands with thousands.': 'Ihan-ay ang mga usa sa usa, napulo sa napulo, gatos sa gatos, ug libo sa libo.',
  'Start in the ones column and move left. When a column makes ten or more, regroup the extra into the next column.': 'Sugdi sa kolum sa mga usa ug lihok paingon sa wala. Kon mokabat og napulo o labaw pa ang kolum, ibalhin ang sobra ngadto sa sunod nga kolum.',
  'Add one place at a time, remember any regrouped value, then read the complete sum.': 'Idugang ang usa ka puwesto matag higayon, hinumdomi ang gipundok pag-usab nga bili, dayon basaha ang kinatibuk-ang suma.',
  'When a problem asks for a total or how many there are in all, combine the amounts with addition.': 'Kon gipangutana ang kinatibuk-an o pila kabuok tanan, idugang ang mga kantidad.',
  'A number pattern changes in a regular way. Check the difference between each pair of numbers.': 'Regular ang paagi sa kausaban sa sumbanan sa numero. Susiha ang kalainan sa matag pares sa numero.',
  'Tap the cat': 'Pislita ang iring',
  'Tap the dog': 'Pislita ang iro',
  'Tap the bird': 'Pislita ang langgam',
  'cat says hello! Keep exploring the route.':
      'Nangumusta ang iring! Padayon sa pagsuroy sa agianan.',
  'dog says hello! Keep exploring the route.':
      'Nangumusta ang iro! Padayon sa pagsuroy sa agianan.',
  'bird says hello! Keep exploring the route.':
      'Nangumusta ang langgam! Padayon sa pagsuroy sa agianan.',
};

String tr(String english) {
  if (appLanguage.value == AppLanguage.english) return english;
  final exact = _bisayaStrings[english];
  if (exact != null) return exact;

  if (english.startsWith('Student: ')) {
    return 'Estudyante: ${english.substring('Student: '.length)}';
  }
  if (english.startsWith('Train at ')) {
    final end = english.indexOf('3 days per stop');
    final stop = end < 0
        ? english.substring('Train at '.length)
        : english
              .substring('Train at '.length, end)
              .replaceAll('Â·', '')
              .trim();
    return 'Ang tren naa sa $stop Â· 3 ka adlaw matag hunongan';
  }
  final stars = RegExp(r'^(\d+) stars$').firstMatch(english);
  if (stars != null) return '${stars.group(1)} ka bituon';
  final examples = RegExp(r'^(\d+) examples$').firstMatch(english);
  if (examples != null) return '${examples.group(1)} ka pananglitan';
  final activityCount = RegExp(r'^(\d+) of 2 activities done$')
      .firstMatch(english);
  if (activityCount != null) {
    return '${activityCount.group(1)} sa 2 ka aktibidad nahuman';
  }
  final dayDone = RegExp(r'^Day (\d+) complete!$').firstMatch(english);
  if (dayDone != null) return 'Nahuman ang Adlaw ${dayDone.group(1)}!';
  if (english.startsWith('Arrived at ')) {
    return 'Miabot na sa ${english.substring('Arrived at '.length)}';
  }
  if (english.startsWith('You have arrived at ')) {
    return 'Miabot na sa ${english.substring('You have arrived at '.length)}';
  }
  if (english.startsWith('Hi, ')) return 'Kumusta, ${english.substring(4)}';
  if (english.startsWith('Driver:')) {
    return english.replaceFirst('Driver:', 'Drayber:');
  }
  if (english.startsWith('You made it back to')) {
    return 'Nakabalik ka na sa Estasyon sa Eskwelahan!';
  }
  if (english.startsWith('Day ') && english.contains(' is now unlocked at ')) {
    final match = RegExp(r'^Day (\d+) is now unlocked at (.+)\.$')
        .firstMatch(english);
    if (match != null) {
      return 'Abli na ang Adlaw ${match.group(1)} sa ${match.group(2)}.';
    }
  }
  if (english.startsWith('You completed all three learning days at ')) {
    return 'Nahuman nimo ang tulo ka adlaw sa pagkat-on sa ${english.substring('You completed all three learning days at '.length)}';
  }
  if (english.startsWith('Day ') && english.endsWith(' complete!')) {
    final day = RegExp(r'^Day (\d+) complete!$').firstMatch(english);
    if (day != null) return 'Nahuman ang Adlaw ${day.group(1)}!';
  }

  for (final prefix in ['Drive to ', 'Open ', 'At ', 'To ']) {
    if (english.startsWith(prefix)) {
      final place = english.substring(prefix.length);
      final translatedPrefix = switch (prefix) {
        'Drive to ' => 'Padulong sa ',
        'Open ' => 'Ablihi ang ',
        'At ' => 'Naa sa ',
        _ => 'Padulong sa ',
      };
      return '$translatedPrefix${tr(place)}';
    }
  }
  final day = RegExp(r'^Day (\d+)(.*)$').firstMatch(english);
  if (day != null) {
    return 'Adlaw ${day.group(1)}${day.group(2)}';
  }
  final activity = RegExp(r'^Activity (\d+)$').firstMatch(english);
  if (activity != null) return 'Aktibidad ${activity.group(1)}';
  final question = RegExp(r'^Question (\d+)$').firstMatch(english);
  if (question != null) return 'Pangutana ${question.group(1)}';
  final example = RegExp(r'^Example (\d+)$').firstMatch(english);
  if (example != null) return 'Pananglitan ${example.group(1)}';
  var translated = english;
  const phrases = <String, String>{
    'What fraction of': 'Unsa nga tipik sa',
    'What fraction': 'Unsa nga tipik',
    'What is the missing number': 'Unsa ang numero nga nawala',
    'What number is missing': 'Unsa nga numero ang nawala',
    'Find the missing number': 'Pangitaa ang numero nga nawala',
    'How many': 'Pila ka',
    'How much': 'Pila ka',
    'Choose the correct answer': 'Pilia ang hustong tubag',
    'Which shape': 'Hain nga porma',
    'Which number': 'Hain nga numero',
    'There are': 'Adunay',
    'equally among': 'nga patas nga giapod-apod ngadto sa',
    'equal parts': 'parehas nga mga bahin',
    'in all': 'sa tanan',
    ' each': ' matag',
    'more than': 'mas dako kay sa',
    'less than': 'mas gamay kay sa',
    'How many are there': 'Pila kabuok ang anaa',
    'is shaded': 'ang gikoloran',
    'are shaded': 'ang gikoloran',
    'is missing': 'ang nawala',
    'Add ': 'Idugang ang ',
    'Subtract ': 'Ibawas ang ',
    'Find ': 'Pangitaa ang ',
    'Solve ': 'Sulbara ang ',
    'Compare ': 'Itandi ang ',
    'change to grams': 'ilisan ngadto sa gram',
    'kilograms': 'kilogram',
    'grams': 'gram',
    'baskets': 'mga bukag',
    'children': 'mga bata',
    'missing number': 'numero nga nawala',
    'pattern': 'sumbanan',
    'number': 'numero',
    'answer': 'tubag',
  };
  for (final phrase in phrases.entries) {
    translated = translated.replaceAll(phrase.key, phrase.value);
  }
  return translated;
}

String localizedTopic(String english) => tr(english);
