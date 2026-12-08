import 'dart:convert';

import 'package:flutter/services.dart';

class ActivityQuestion {
  const ActivityQuestion({
    required this.number,
    required this.prompt,
    required this.options,
    this.correctLetter,
    this.explanation,
    this.sourceIssue,
  });

  final int number;
  final String prompt;
  final Map<String, String> options;
  final String? correctLetter;
  final String? explanation;
  final String? sourceIssue;

  bool get isGraded => correctLetter != null && sourceIssue == null;
}

class ActivityContent {
  const ActivityContent({required this.sourceTitle, required this.questions});

  final String sourceTitle;
  final List<ActivityQuestion> questions;
}

class ExampleContent {
  const ExampleContent({required this.title, required this.lines});

  final String title;
  final List<String> lines;
}

class DestinationContent {
  const DestinationContent({
    required this.examples,
    required this.activities,
    required this.documentHasAnswerKey,
  });

  final List<ExampleContent> examples;
  final List<ActivityContent> activities;
  final bool documentHasAnswerKey;

  List<ExampleContent> examplesForDay(int day) {
    if (day < 1 || day > 3) return const [];
    final start = (day - 1) * 5;
    if (start >= examples.length) return const [];
    return examples.skip(start).take(5).toList(growable: false);
  }

  ActivityContent activity(int day, int activityNumber) =>
      activities[(day - 1) * 2 + activityNumber - 1];
}

class DestinationSpec {
  const DestinationSpec({
    required this.id,
    required this.name,
    required this.week,
    required this.topic,
    required this.icon,
    required this.document,
    required this.intro,
    required this.discussion,
  });

  final String id;
  final String name;
  final int week;
  final String topic;
  final String icon;
  final String document;
  final String intro;
  final List<DiscussionSlide> discussion;
}

class DiscussionSlide {
  const DiscussionSlide({
    required this.title,
    required this.caption,
    required this.visual,
  });

  final String title;
  final String caption;
  final String visual;
}

const destinations = <DestinationSpec>[
  DestinationSpec(
    id: 'ice_cream_land',
    name: 'Ice Cream Land',
    week: 1,
    topic: 'Fractions',
    icon: '🍦',
    document: 'WEEK 1 FRACTION.docx',
    intro: 'Scoop up fractions, compare parts, and share fairly.',
    discussion: [
      DiscussionSlide(
        title: 'A whole treat',
        caption: 'A fraction names equal parts of one whole. If an ice cream bar is cut into 8 equal parts, all 8 parts make one whole bar.',
        visual: '🍫',
      ),
      DiscussionSlide(
        title: 'Top and bottom numbers',
        caption: 'The denominator tells how many equal parts make the whole. The numerator tells how many of those parts we are talking about.',
        visual: '3\n—\n8',
      ),
      DiscussionSlide(
        title: 'Compare the parts',
        caption: 'When fractions have the same denominator, compare their numerators. With the same numerator, a larger denominator means smaller parts.',
        visual: '3/8  <  5/8',
      ),
      DiscussionSlide(
        title: 'Same-size parts can join',
        caption: 'When denominators match, add or subtract the numerators and keep the denominator the same.',
        visual: '2/8 + 3/8 = 5/8',
      ),
    ],
  ),
  DestinationSpec(
    id: 'zoo',
    name: 'Zoo',
    week: 2,
    topic: 'Mass Measurement',
    icon: '🦒',
    document: 'WEEK 2 MASS MEASUREMENT.docx',
    intro: 'Visit the animals and measure their food and mass.',
    discussion: [
      DiscussionSlide(
        title: 'Mass tells how heavy',
        caption: 'Small, light things are often measured in grams. Heavy things, like a grown elephant, are measured in kilograms.',
        visual: '🐥  g   ·   🐘  kg',
      ),
      DiscussionSlide(
        title: 'Kilograms and grams',
        caption: 'One kilogram is equal to 1,000 grams. To change kilograms to grams, multiply by 1,000.',
        visual: '1 kg = 1,000 g',
      ),
      DiscussionSlide(
        title: 'Make units match',
        caption: 'Before comparing two masses, write them in the same unit. Then compare the numbers.',
        visual: '2 kg = 2,000 g',
      ),
      DiscussionSlide(
        title: 'Solve a mass story',
        caption: 'For totals, add the masses. For how much is left, subtract. Keep track of the unit in your answer.',
        visual: '320 g + 180 g',
      ),
    ],
  ),
  DestinationSpec(
    id: 'fruit_market',
    name: 'Fruit Market',
    week: 3,
    topic: 'Addition',
    icon: '🍊',
    document: 'WEEK 3 ADDITION.docx',
    intro: 'Add market orders by lining up matching place values.',
    discussion: [
      DiscussionSlide(
        title: 'Put numbers in columns',
        caption: 'Line up ones with ones, tens with tens, hundreds with hundreds, and thousands with thousands.',
        visual: '  268\n+ 157',
      ),
      DiscussionSlide(
        title: 'Add from the ones',
        caption: 'Start in the ones column and move left. When a column makes ten or more, regroup the extra into the next column.',
        visual: '268 + 157',
      ),
      DiscussionSlide(
        title: 'Check each column',
        caption: 'Add one place at a time, remember any regrouped value, then read the complete sum.',
        visual: '425',
      ),
      DiscussionSlide(
        title: 'Use addition in stories',
        caption: 'When a problem asks for a total or how many there are in all, combine the amounts with addition.',
        visual: '🍎 + 🍊',
      ),
    ],
  ),
  DestinationSpec(
    id: 'rainbow_railroad',
    name: 'Rainbow Railroad',
    week: 3,
    topic: 'Missing Number in Patterns',
    icon: '🚂',
    document: 'WEEK 3 MISSING NUMBER IN PATTERNS.docx',
    intro: 'Look for the rule that moves each number along the track.',
    discussion: [
      DiscussionSlide(
        title: 'A pattern follows a rule',
        caption: 'A number pattern changes in a regular way. Check the difference between each pair of numbers.',
        visual: '5, 10, 15, …',
      ),
      DiscussionSlide(
        title: 'Find the step',
        caption: 'In 5, 10, 15, each number goes up by 5. Keep using the same step to find the missing number.',
        visual: '+5  +5  +5',
      ),
      DiscussionSlide(
        title: 'Patterns can go down',
        caption: 'A pattern can also decrease. In 100, 90, 80, each number goes down by 10.',
        visual: '100, 90, 80, …',
      ),
      DiscussionSlide(
        title: 'Check the rule',
        caption: 'Put your missing number back into the sequence. The same change should work on both sides.',
        visual: '15 → 20 → 25',
      ),
    ],
  ),
  DestinationSpec(
    id: 'carnival',
    name: 'Carnival',
    week: 4,
    topic: 'Multiplication',
    icon: '🎡',
    document: 'WEEK 4 MULTIPLICATION.docx',
    intro: 'Count riders, tickets, and prizes with equal groups.',
    discussion: [
      DiscussionSlide(
        title: 'Equal groups',
        caption: 'Multiplication is a quick way to add the same number again and again. Count the groups and how many are in each group.',
        visual: '🎟️ 🎟️ 🎟️',
      ),
      DiscussionSlide(
        title: 'Multiply by place',
        caption: 'For a two-digit number times a one-digit number, multiply the ones and tens, then combine their values.',
        visual: '  47\n×  5',
      ),
      DiscussionSlide(
        title: 'Larger groups',
        caption: 'For a two-digit number times another two-digit number, use place value to find each partial product and then add them.',
        visual: '26 × 12',
      ),
      DiscussionSlide(
        title: 'Arrays make groups visible',
        caption: 'An array arranges equal groups in rows and columns. It can help count coins, seats, or prizes.',
        visual: '🪙 🪙 🪙\n🪙 🪙 🪙',
      ),
    ],
  ),
  DestinationSpec(
    id: 'clock_city',
    name: 'Clock City',
    week: 4,
    topic: 'Subtraction',
    icon: '🕰️',
    document: 'WEEK 4 SUBTRACTION.docx',
    intro:
        'Help the clockmakers find what remains after using or selling items.',
    discussion: [
      DiscussionSlide(
        title: 'Find what is left',
        caption: 'Subtraction helps us find the difference or the amount that remains after some are taken away.',
        visual: '568 − 235',
      ),
      DiscussionSlide(
        title: 'Line up place values',
        caption: 'Write ones under ones, tens under tens, and hundreds under hundreds before subtracting.',
        visual: '  742\n− 358',
      ),
      DiscussionSlide(
        title: 'Regroup when needed',
        caption: 'If a top digit is too small to subtract, regroup from the place to its left, then finish that column.',
        visual: 'borrow → subtract',
      ),
      DiscussionSlide(
        title: 'Money change',
        caption: 'To find change, subtract the cost from the amount paid. Include the money unit in the answer.',
        visual: '₱5,000 − ₱2,375',
      ),
    ],
  ),
  DestinationSpec(
    id: 'leyte_pacific',
    name: 'Leyte Pacific',
    week: 5,
    topic: 'Division',
    icon: '🐚',
    document: 'WEEK 5 DIVISION.docx',
    intro: 'Share shells, fish, and coconuts into equal groups.',
    discussion: [
      DiscussionSlide(
        title: 'Share equally',
        caption: 'Division tells how many are in each equal group, or how many equal groups can be made.',
        visual: '20 🥥 ÷ 4',
      ),
      DiscussionSlide(
        title: 'Use a multiplication fact',
        caption: 'Think of the multiplication fact that makes the total. If 4 times 5 is 20, then 20 divided by 4 is 5.',
        visual: '4 × 5 = 20',
      ),
      DiscussionSlide(
        title: 'Build a fact family',
        caption: 'Multiplication and division are related. The same three numbers can make a multiplication fact and its division facts.',
        visual: '20 ÷ 4 = 5',
      ),
      DiscussionSlide(
        title: 'Check the equal groups',
        caption: 'Multiply the group size by the number of groups. It should equal the starting total.',
        visual: '5 × 4 = 20',
      ),
    ],
  ),
  DestinationSpec(
    id: 'toy_land',
    name: 'Toy Land',
    week: 6,
    topic: 'Geometric Representation',
    icon: '🧸',
    document: 'WEEK 6 GEOMETRIC REPRESENTATION.docx',
    intro: 'Explore toy shapes, solids, lines, and repeating designs.',
    discussion: [
      DiscussionSlide(
        title: 'Flat shapes',
        caption: 'Plane shapes are flat. Notice their sides and corners: a triangle has three, a rectangle has four, and a circle has none.',
        visual: '△  ▭  ○',
      ),
      DiscussionSlide(
        title: 'Solid shapes',
        caption: 'Solid shapes take up space. A ball is like a sphere, a party hat is like a cone, and a toy drum is like a cylinder.',
        visual: '⚽  🎉  🥁',
      ),
      DiscussionSlide(
        title: 'Lines and paths',
        caption: 'A line continues both ways. A line segment has two endpoints, and a ray starts at one endpoint and continues one way.',
        visual: '←────→',
      ),
      DiscussionSlide(
        title: 'Look for relationships',
        caption: 'Parallel lines never meet. Perpendicular lines meet at a square corner. Matching halves show symmetry.',
        visual: '∥  ⟂  ♡',
      ),
    ],
  ),
];

List<ExampleContent> _ensureFifteenExamples(
  DestinationSpec destination,
  List<ExampleContent> sourceExamples,
) {
  final examples = List<ExampleContent>.from(sourceExamples);
  final extraExamples = switch (destination.id) {
    'ice_cream_land' => const <List<String>>[
      [
        'A bar is cut into 8 equal pieces. 3 pieces are strawberry.',
        '3 of the 8 equal pieces are shaded, so the fraction is 3/8.',
      ],
      [
        'A box has 10 equal mini cones. 7 are chocolate.',
        '7 of 10 are chocolate, so the fraction is 7/10.',
      ],
      [
        'Compare 3/8 and 5/8.',
        'The denominators match. Compare the numerators: 5 is greater than 3, so 5/8 is greater.',
      ],
      [
        'Add 2/8 + 3/8.',
        'The parts are the same size, so add the top numbers: 2 + 3 = 5. The answer is 5/8.',
      ],
      [
        'There are 4 strawberry popsicles out of 6 popsicles.',
        'The fraction that are strawberry is 4/6.',
      ],
    ],
    'zoo' => const <List<String>>[
      [
        'Change 2 kilograms to grams.',
        '1 kilogram = 1,000 grams, so 2 kilograms = 2,000 grams.',
      ],
      [
        'Change 1,500 grams to kilograms and grams.',
        '1,000 grams = 1 kilogram. 1,500 grams = 1 kilogram and 500 grams.',
      ],
      [
        'Add 3 kg and 500 g. Write the total in grams.',
        '3 kg = 3,000 g. 3,000 g + 500 g = 3,500 g.',
      ],
      [
        'Which is heavier: 1,800 g or 2 kg?',
        '2 kg = 2,000 g. Since 2,000 g is greater than 1,800 g, 2 kg is heavier.',
      ],
      [
        'A 24 kg sack of hay is shared equally among 8 bins.',
        '24 ÷ 8 = 3, so each bin gets 3 kg.',
      ],
    ],
    'fruit_market' => const <List<String>>[
      [
        'Add 245 + 132.',
        'Ones: 5 + 2 = 7. Tens: 4 + 3 = 7. Hundreds: 2 + 1 = 3. The sum is 377.',
      ],
      [
        'Add 368 + 157.',
        '8 + 7 = 15, write 5 and carry 1. Then add the tens and hundreds. The sum is 525.',
      ],
      ['Add 1,245 + 632.', 'Add matching place values: 1,245 + 632 = 1,877.'],
      [
        'A fruit stand sells 126 mangoes and 238 bananas. How many fruits are sold?',
        'Add the two amounts: 126 + 238 = 364 fruits.',
      ],
      [
        'Estimate 487 + 312 by rounding to the nearest hundred.',
        '487 is about 500 and 312 is about 300. The estimated sum is about 800.',
      ],
    ],
    'rainbow_railroad' => const <List<String>>[
      [
        'Find the missing number: 5, 10, 15, __, 25.',
        'The pattern adds 5 each time. 15 + 5 = 20.',
      ],
      [
        'Find the missing number: 100, 90, 80, __, 60.',
        'The pattern subtracts 10 each time. 80 - 10 = 70.',
      ],
      [
        'Find the next number: 3, 6, 9, 12, __.',
        'Each number increases by 3. 12 + 3 = 15.',
      ],
      [
        'Find the next number: 2, 4, 8, 16, __.',
        'Each number doubles. 16 × 2 = 32.',
      ],
      [
        'A pattern starts at 45 and subtracts 5 each time. What are the next two numbers?',
        '45 - 5 = 40, then 40 - 5 = 35.',
      ],
    ],
    'carnival' => const <List<String>>[
      [
        'There are 4 rows with 3 balloons in each row.',
        '4 equal groups of 3 make 4 × 3 = 12 balloons.',
      ],
      ['Find 23 × 4.', '20 × 4 = 80 and 3 × 4 = 12. 80 + 12 = 92.'],
      [
        'Find 125 × 3.',
        '100 × 3 = 300, 20 × 3 = 60, and 5 × 3 = 15. The product is 375.',
      ],
      ['Find 12 × 11.', '12 × 10 = 120 and 12 × 1 = 12. 120 + 12 = 132.'],
      [
        'A Ferris wheel has 5 cars in each of 6 rows. How many cars are there?',
        '6 groups of 5 make 6 × 5 = 30 cars.',
      ],
    ],
    'clock_city' => const <List<String>>[
      ['Subtract 241 from 563.', '563 - 241 = 322. Check: 322 + 241 = 563.'],
      [
        'Subtract 358 from 742.',
        'Regroup one hundred as 10 tens. 742 - 358 = 384.',
      ],
      [
        'Find 4,000 - 1,785.',
        'Regroup across the place values, then subtract. The difference is 2,215.',
      ],
      [
        'A clock costs ₱2,375. You pay ₱5,000. How much change do you get?',
        '₱5,000 - ₱2,375 = ₱2,625 change.',
      ],
      [
        'Solve 825 - 467 and check by addition.',
        '825 - 467 = 358. Check: 358 + 467 = 825.',
      ],
    ],
    'leyte_pacific' => const <List<String>>[
      ['Solve 12 ÷ 3.', 'Think 3 × 4 = 12, so 12 ÷ 3 = 4.'],
      ['Solve 35 ÷ 5.', 'Think 5 × 7 = 35, so 35 ÷ 5 = 7.'],
      [
        'Share 20 coconuts equally among 4 baskets.',
        '20 ÷ 4 = 5. Each basket gets 5 coconuts.',
      ],
      ['Solve 48 ÷ 6.', 'Think 6 × 8 = 48, so 48 ÷ 6 = 8.'],
      [
        'Share 56 shells equally among 8 children.',
        '56 ÷ 8 = 7. Each child gets 7 shells.',
      ],
    ],
    'toy_land' => const <List<String>>[
      [
        'A triangle has how many sides and corners?',
        'A triangle has 3 straight sides and 3 corners.',
      ],
      [
        'How many flat faces does a cube have?',
        'A cube has 6 flat square faces.',
      ],
      [
        'What do we call lines that never meet?',
        'Lines that never meet are parallel lines.',
      ],
      [
        'How is a square different from a rectangle?',
        'A square has 4 equal sides. A rectangle has 2 long sides and 2 short sides.',
      ],
      [
        'A shape is folded into two matching halves. What is this called?',
        'The matching halves show symmetry.',
      ],
    ],
    _ => const <List<String>>[],
  };

  final additionalExamples = switch (destination.id) {
    'ice_cream_land' => const <List<String>>[
      ['What is the numerator in 3/8?', 'The numerator is the top number, 3.'],
      [
        'What is the denominator in 5/6?',
        'The denominator is the bottom number, 6.',
      ],
      [
        'Which is greater: 2/7 or 5/7?',
        'The denominators match. Since 5 is greater than 2, 5/7 is greater.',
      ],
      [
        'Add 1/6 + 4/6.',
        'Keep the denominator 6 and add the numerators: 1 + 4 = 5. The sum is 5/6.',
      ],
      [
        'Subtract 2/9 from 7/9.',
        'Keep the denominator 9 and subtract: 7 - 2 = 5. The difference is 5/9.',
      ],
      [
        'A cake is cut into 8 equal pieces. Mia eats 3. What fraction is left?',
        '8 - 3 = 5 pieces remain, so 5/8 is left.',
      ],
      [
        'Which is smaller: 1/4 or 1/6?',
        'The numerators match. Sixth-size pieces are smaller, so 1/6 is smaller.',
      ],
      [
        'How many fourths make one whole?',
        'Four equal fourths make one whole: 4/4 = 1.',
      ],
      [
        'Add 3/10 + 2/10.',
        'Add the numerators and keep the denominator: 3/10 + 2/10 = 5/10.',
      ],
      [
        'A bar has 6 equal pieces and 2 are shaded. What fraction is not shaded?',
        '6 - 2 = 4 pieces are not shaded, so 4/6 is not shaded.',
      ],
    ],
    'zoo' => const <List<String>>[
      [
        'A puppy weighs 4 kg. How many grams is that?',
        '1 kg = 1,000 g, so 4 kg = 4,000 g.',
      ],
      ['Write 3,250 g in kilograms and grams.', '3,250 g = 3 kg 250 g.'],
      [
        'Which is heavier: 2 kg or 1,750 g?',
        '2 kg = 2,000 g. Since 2,000 g is greater, 2 kg is heavier.',
      ],
      [
        'A basket has 800 g of apples and 650 g of oranges. What is the total mass?',
        '800 g + 650 g = 1,450 g.',
      ],
      [
        'A 5 kg bag of rice loses 1 kg. How much mass remains?',
        '5 kg - 1 kg = 4 kg remains.',
      ],
      [
        'A cat weighs 3 kg and a dog weighs 7 kg. What is their total mass?',
        '3 kg + 7 kg = 10 kg.',
      ],
      ['Change 6,000 g to kilograms.', '1,000 g = 1 kg, so 6,000 g = 6 kg.'],
      [
        'Which is lighter: 900 g or 1 kg?',
        '1 kg = 1,000 g. Since 900 g is less, 900 g is lighter.',
      ],
      [
        'A box weighs 2 kg 300 g. How many grams is that?',
        '2,000 g + 300 g = 2,300 g.',
      ],
      [
        'A 4 kg pumpkin is cut into two pieces. One weighs 1 kg. What is the other mass?',
        '4 kg - 1 kg = 3 kg.',
      ],
    ],
    'fruit_market' => const <List<String>>[
      ['Add 536 + 248.', '536 + 200 = 736, then 736 + 48 = 784.'],
      ['Add 1,376 + 2,415.', '1,376 + 2,415 = 3,791.'],
      [
        'A shop sold 328 apples in the morning and 276 in the afternoon. How many were sold?',
        '328 + 276 = 604 apples.',
      ],
      ['Find 2,508 + 1,397.', '2,508 + 1,397 = 3,905.'],
      ['Add 649 + 185.', '649 + 185 = 834.'],
      [
        'A library has 1,245 storybooks and 876 math books. How many books?',
        '1,245 + 876 = 2,121 books.',
      ],
      ['Add 3,625 + 2,148.', '3,625 + 2,148 = 5,773.'],
      [
        'Estimate 728 + 164 to the nearest hundred.',
        '728 rounds to 700 and 164 rounds to 200. The estimate is 900.',
      ],
      [
        'A farmer picked 2,350 mangoes and 1,825 bananas. How many fruits?',
        '2,350 + 1,825 = 4,175 fruits.',
      ],
      ['Find 4,095 + 2,608.', '4,095 + 2,608 = 6,703.'],
    ],
    'rainbow_railroad' => const <List<String>>[
      [
        'Find the missing number: 8, 16, 24, __, 40.',
        'The pattern adds 8. 24 + 8 = 32.',
      ],
      [
        'Find the missing number: 7, 14, __, 28.',
        'The pattern adds 7. 14 + 7 = 21.',
      ],
      [
        'What comes next: 60, 55, 50, __?',
        'The pattern subtracts 5. 50 - 5 = 45.',
      ],
      [
        'Find the missing number: 120, 100, __, 60.',
        'The pattern subtracts 20. 100 - 20 = 80.',
      ],
      [
        'A sequence starts at 12 and adds 4. What are the next three numbers?',
        '12 + 4 = 16, then 20, then 24.',
      ],
      [
        'Find the missing number: 9, 18, 27, __.',
        'The pattern adds 9. 27 + 9 = 36.',
      ],
      [
        'What comes next: 75, 65, 55, __?',
        'The pattern subtracts 10. 55 - 10 = 45.',
      ],
      [
        'Find the missing number: 2, 6, 10, __, 18.',
        'The pattern adds 4. 10 + 4 = 14.',
      ],
      [
        'A pattern starts at 30 and subtracts 3. What are the next three numbers?',
        '30 - 3 = 27, then 24, then 21.',
      ],
      [
        'Find the missing number: 11, 22, __, 44.',
        'The pattern adds 11. 22 + 11 = 33.',
      ],
    ],
    'carnival' => const <List<String>>[
      [
        'There are 7 bags with 4 marbles in each. How many marbles?',
        '7 x 4 = 28 marbles.',
      ],
      ['Find 36 x 3.', '30 x 3 = 90 and 6 x 3 = 18. The product is 108.'],
      ['An array has 5 rows of 8 stars. How many stars?', '5 x 8 = 40 stars.'],
      ['Find 24 x 5.', '20 x 5 = 100 and 4 x 5 = 20. The product is 120.'],
      [
        'There are 9 tables with 6 chairs each. How many chairs?',
        '9 x 6 = 54 chairs.',
      ],
      ['Find 43 x 2.', '40 x 2 = 80 and 3 x 2 = 6. The product is 86.'],
      [
        'Four teams have 12 players each. How many players?',
        '4 x 12 = 48 players.',
      ],
      ['Find 32 x 3.', '30 x 3 = 90 and 2 x 3 = 6. The product is 96.'],
      ['A prize box has 8 rows of 7 toys. How many toys?', '8 x 7 = 56 toys.'],
      ['Find 15 x 6.', '10 x 6 = 60 and 5 x 6 = 30. The product is 90.'],
    ],
    'clock_city' => const <List<String>>[
      ['Subtract 126 from 450.', '450 - 126 = 324.'],
      ['Find 903 - 478.', 'Regroup as needed: 903 - 478 = 425.'],
      [
        'A clock costs 1,250 pesos. You pay 2,000 pesos. How much change?',
        '2,000 - 1,250 = 750 pesos change.',
      ],
      ['Find 2,000 - 856.', 'Regroup across the places: 2,000 - 856 = 1,144.'],
      [
        'A shop had 735 toys and sold 268. How many remain?',
        '735 - 268 = 467 toys.',
      ],
      ['Subtract 349 from 800.', '800 - 349 = 451.'],
      ['Find 1,204 - 586.', '1,204 - 586 = 618.'],
      [
        'You have 500 pesos and spend 275 pesos. How much is left?',
        '500 - 275 = 225 pesos.',
      ],
      [
        'A bus traveled 925 km of a 1,500 km trip. How many km remain?',
        '1,500 - 925 = 575 km.',
      ],
      ['Find 3,000 - 1,468.', '3,000 - 1,468 = 1,532.'],
    ],
    'leyte_pacific' => const <List<String>>[
      [
        'Share 18 mangoes equally among 3 baskets.',
        '18 / 3 = 6 mangoes in each basket.',
      ],
      ['Solve 42 / 6.', 'Think 6 x 7 = 42, so 42 / 6 = 7.'],
      ['Share 32 shells equally among 4 children.', '32 / 4 = 8 shells each.'],
      ['Solve 63 / 9.', 'Think 9 x 7 = 63, so 63 / 9 = 7.'],
      [
        'Twenty-four fish are placed equally in 6 tanks. How many per tank?',
        '24 / 6 = 4 fish per tank.',
      ],
      ['Solve 54 / 6.', 'Think 6 x 9 = 54, so 54 / 6 = 9.'],
      [
        'Share 40 coconuts equally among 5 families.',
        '40 / 5 = 8 coconuts for each family.',
      ],
      ['Solve 72 / 8.', 'Think 8 x 9 = 72, so 72 / 8 = 9.'],
      [
        'Thirty-six shells are shared equally among 9 groups. How many per group?',
        '36 / 9 = 4 shells per group.',
      ],
      ['Solve 49 / 7.', 'Think 7 x 7 = 49, so 49 / 7 = 7.'],
    ],
    'toy_land' => const <List<String>>[
      ['How many sides does a hexagon have?', 'A hexagon has 6 sides.'],
      ['Which solid shape is like a ball?', 'A ball is shaped like a sphere.'],
      ['How many corners does a rectangle have?', 'A rectangle has 4 corners.'],
      ['What shape has 3 sides?', 'A triangle has 3 sides.'],
      [
        'How many flat faces does a rectangular prism have?',
        'A rectangular prism has 6 flat faces.',
      ],
      [
        'What is a part of a line with two endpoints called?',
        'It is called a line segment.',
      ],
      ['Do parallel lines meet?', 'No. Parallel lines never meet.'],
      [
        'How many equal sides does a square have?',
        'A square has 4 equal sides.',
      ],
      [
        'Which solid shape is like a party hat?',
        'A party hat is shaped like a cone.',
      ],
      [
        'A shape is folded in half and both parts match. What does it show?',
        'The matching halves show symmetry.',
      ],
    ],
    _ => const <List<String>>[],
  };

  while (examples.length < 5 && extraExamples.isNotEmpty) {
    final lines =
        extraExamples[examples.length.clamp(0, extraExamples.length - 1)];
    examples.add(
      ExampleContent(title: 'Example ${examples.length + 1}', lines: lines),
    );
  }
  while (examples.length < 15 && additionalExamples.isNotEmpty) {
    final index = (examples.length - 5).clamp(0, additionalExamples.length - 1);
    examples.add(
      ExampleContent(
        title: 'Example ${examples.length + 1}',
        lines: additionalExamples[index],
      ),
    );
  }
  return examples;
}

class CurriculumRepository {
  CurriculumRepository(this._documents);

  final Map<String, List<String>> _documents;
  final Map<String, DestinationContent> _cache = {};

  static Future<CurriculumRepository> load() async {
    final raw = await rootBundle.loadString('assets/curriculum.json');
    final root = jsonDecode(raw) as Map<String, dynamic>;
    final documents = <String, List<String>>{};
    for (final entry in root['documents'] as List<dynamic>) {
      final item = entry as Map<String, dynamic>;
      documents[item['source'] as String] =
          (item['paragraphs'] as List<dynamic>).cast<String>();
    }
    return CurriculumRepository(documents);
  }

  DestinationContent contentFor(DestinationSpec destination) =>
      _cache.putIfAbsent(destination.id, () => _parse(destination));

  DestinationContent _parse(DestinationSpec destination) {
    final lines = _documents[destination.document] ?? const <String>[];
    final activities = <_RawActivity>[];
    final examples = <ExampleContent>[];
    final answers = <int, Map<int, String>>{};
    final explanations = <int, Map<int, String>>{};
    final activityTitles = <int, String>{};

    var currentExampleTitle = '';
    var currentExampleLines = <String>[];
    var insideActivitySection = false;
    _RawActivity? activeActivity;
    var inAnswerKey = false;
    var answerActivity = 0;
    var answerSequence = 0;
    var answerQuestion = 0;
    var explanationBuffer = <String>[];
    var pendingKeyQuestions = <int>[];
    var answerCursor = 0;

    void finishExample() {
      if (currentExampleLines.isNotEmpty) {
        examples.add(
          ExampleContent(
            title: currentExampleTitle,
            lines: List.unmodifiable(currentExampleLines),
          ),
        );
      }
      currentExampleTitle = '';
      currentExampleLines = <String>[];
    }

    void finishActivity() {
      if (activeActivity != null) {
        activities.add(activeActivity!);
        activeActivity = null;
      }
    }

    void saveExplanation() {
      if (answerActivity > 0 &&
          answerQuestion > 0 &&
          explanationBuffer.isNotEmpty) {
        explanations.putIfAbsent(answerActivity, () => {})[answerQuestion] =
            explanationBuffer.join(' ');
      }
      explanationBuffer = <String>[];
    }

    final activityHeader = RegExp(
      r'^Day\s*\d+\s*[–—-]?\s*:?\s*Activity\s*\d+\s*$',
      caseSensitive: false,
    );
    final keyedActivityHeader = RegExp(
      r'^Activity\s+(\d+)\s*:\s*(.+)$',
      caseSensitive: false,
    );
    final dayActivityHeader = RegExp(
      r'^Day\s*\d+\s*[–—-]?\s*:?[ ]*Activity\s*\d+(?:\s*\([^)]*\))?\s*$',
      caseSensitive: false,
    );
    final exampleHeader = RegExp(
      r'^(Example\s*\d+\s*[.:]?)(.*)$',
      caseSensitive: false,
    );

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty) continue;

      if (line.toLowerCase().startsWith('answer key:') &&
          activeActivity != null) {
        activeActivity!.lines.add(line);
        continue;
      }

      if (line.toLowerCase().startsWith('answer key')) {
        finishExample();
        finishActivity();
        insideActivitySection = false;
        inAnswerKey = true;
        saveExplanation();
        final inlineKey = RegExp(
          r'(\d+)\s*[-–]\s*([A-D])',
          caseSensitive: false,
        );
        final matches = inlineKey.allMatches(line).toList();
        if (matches.isNotEmpty && answerActivity > 0) {
          for (final match in matches) {
            answers.putIfAbsent(answerActivity, () => {})[int.parse(
              match.group(1)!,
            )] = match
                .group(2)!
                .toUpperCase();
          }
        }
        continue;
      }

      final sourceActivityTitle = keyedActivityHeader.firstMatch(line);
      if (inAnswerKey && sourceActivityTitle != null) {
        saveExplanation();
        answerActivity = int.tryParse(sourceActivityTitle.group(1)!) ?? 0;
        answerSequence = answerActivity;
        answerQuestion = 0;
        pendingKeyQuestions = <int>[];
        answerCursor = 0;
        activityTitles[answerActivity] = sourceActivityTitle.group(2)!.trim();
        continue;
      }

      if (inAnswerKey && dayActivityHeader.hasMatch(line)) {
        saveExplanation();
        answerActivity = ++answerSequence;
        answerQuestion = 0;
        pendingKeyQuestions = <int>[];
        answerCursor = 0;
        continue;
      }

      if (inAnswerKey) {
        final answerLine = RegExp(
          r'^(\d+)\.\s*([A-D])\.',
          caseSensitive: false,
        ).firstMatch(line);
        if (answerLine != null && answerActivity > 0) {
          saveExplanation();
          answerQuestion = int.parse(answerLine.group(1)!);
          answers.putIfAbsent(answerActivity, () => {})[answerQuestion] =
              answerLine.group(2)!.toUpperCase();
        } else if (answerActivity > 0 && RegExp(r'^\d+$').hasMatch(line)) {
          saveExplanation();
          answerQuestion = int.parse(line);
          pendingKeyQuestions.add(answerQuestion);
        } else if (answerActivity > 0) {
          final letterAnswer = RegExp(
            r'^([A-D])\.\s*(.*)$',
            caseSensitive: false,
          ).firstMatch(line);
          if (letterAnswer != null &&
              (pendingKeyQuestions.isNotEmpty || answerQuestion > 0)) {
            saveExplanation();
            final keyQuestion = answerCursor < pendingKeyQuestions.length
                ? pendingKeyQuestions[answerCursor++]
                : answerQuestion;
            answers.putIfAbsent(answerActivity, () => {})[keyQuestion] =
                letterAnswer.group(1)!.toUpperCase();
          } else {
            explanationBuffer.add(line);
          }
        }
        continue;
      }

      if (activityHeader.hasMatch(line)) {
        finishExample();
        finishActivity();
        insideActivitySection = true;
        activeActivity = _RawActivity();
        continue;
      }

      if (insideActivitySection) {
        activeActivity?.lines.add(line);
        continue;
      }

      final exampleMatch = exampleHeader.firstMatch(line);
      if (exampleMatch != null) {
        finishExample();
        currentExampleTitle = exampleMatch
            .group(1)!
            .replaceAll(RegExp(r'[:.]$'), '');
        final rest = exampleMatch.group(2)!.trim();
        if (rest.isNotEmpty) currentExampleLines.add(rest);
        continue;
      }

      if (currentExampleTitle.isNotEmpty) currentExampleLines.add(line);
    }
    finishExample();
    finishActivity();
    saveExplanation();

    if (examples.isEmpty) {
      final exampleStart = lines.indexWhere(
        (line) =>
            line.trim().toLowerCase() == 'examples' ||
            line.trim().toLowerCase() == 'solved examples',
      );
      final activityStart = lines.indexWhere(
        (line) => activityHeader.hasMatch(line),
      );
      if (exampleStart >= 0 && activityStart > exampleStart) {
        var number = 0;
        var exampleLines = <String>[];
        for (final line in lines.sublist(exampleStart + 1, activityStart)) {
          if (line.trim().toLowerCase().startsWith('direction')) continue;
          final questionStart = RegExp(r'^\s*\d+[.)]\s*').hasMatch(line);
          if (questionStart && exampleLines.isNotEmpty) {
            number++;
            examples.add(
              ExampleContent(
                title: 'Example $number',
                lines: List.unmodifiable(exampleLines),
              ),
            );
            exampleLines = <String>[];
          }
          if (line.trim().isNotEmpty) exampleLines.add(line.trim());
        }
        if (exampleLines.isNotEmpty) {
          number++;
          examples.add(
            ExampleContent(
              title: 'Example $number',
              lines: List.unmodifiable(exampleLines),
            ),
          );
        }
      }
    }

    for (var i = 0; i < activities.length; i++) {
      final activityIndex = i + 1;
      _parseInlineAnswers(activities[i].lines, activityIndex, answers);
      activityTitles.putIfAbsent(activityIndex, () => '');
    }

    final parsedActivities = activities
        .mapIndexed((index, raw) {
          final activityIndex = index + 1;
          return ActivityContent(
            sourceTitle: activityTitles[activityIndex] ?? '',
            questions: _parseQuestions(
              raw.lines,
              answers[activityIndex] ?? const {},
              explanations[activityIndex] ?? const {},
            ),
          );
        })
        .toList(growable: false);

    final appActivities = List<ActivityContent>.from(parsedActivities);
    if (destination.id == 'ice_cream_land') {
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        0,
        'An ice cream sandwich is cut into 8 equal pieces. Sam eats 3 pieces. What fraction of the sandwich did Sam eat?',
        'There are 8 equal pieces in all, and Sam eats 3, so the fraction is 3/8.',
      );
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        1,
        'A tray has 6 equal popsicles. Five are strawberry. What fraction of the popsicles are strawberry?',
        'Five of the 6 equal popsicles are strawberry, so the fraction is 5/6.',
      );
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        2,
        'A frozen yogurt cup has 4 equal topping sections. Sprinkles cover 1 section. What fraction has sprinkles?',
        'One of the 4 equal sections has sprinkles, so the fraction is 1/4.',
      );
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        3,
        'A sundae has 5 equal scoops. Two scoops are mango. What fraction of the scoops are mango?',
        'Two of the 5 equal scoops are mango, so the fraction is 2/5.',
      );
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        4,
        'A box has 10 equal mini cones. Seven are chocolate. What fraction of the mini cones are chocolate?',
        'Seven of the 10 equal mini cones are chocolate, so the fraction is 7/10.',
      );
    }
    if (destination.id == 'carnival') {
      appActivities[0] = _replaceQuestion(
        appActivities[0],
        4,
        'The balloon booth fills 4 rows with 9 balloons in each row. How many balloons are there in all?',
        'There are 4 equal rows of 9 balloons: 4 × 9 = 36 balloons.',
      );
      appActivities[3] = _replaceQuestion(
        appActivities[3],
        4,
        'The ring toss booth sets up 6 rows with 5 prize cans in each row. How many cans are there in all?',
        'There are 6 equal rows of 5 cans: 6 × 5 = 30 cans.',
      );
    }

    return DestinationContent(
      examples: List.unmodifiable(
        _ensureFifteenExamples(destination, examples).take(15),
      ),
      activities: List.unmodifiable(appActivities),
      documentHasAnswerKey: answers.values.any((map) => map.isNotEmpty),
    );
  }

  ActivityContent _replaceQuestion(
    ActivityContent activity,
    int questionIndex,
    String prompt,
    String explanation,
  ) {
    final questions = List<ActivityQuestion>.from(activity.questions);
    final original = questions[questionIndex];
    questions[questionIndex] = ActivityQuestion(
      number: original.number,
      prompt: prompt,
      options: original.options,
      correctLetter: original.correctLetter,
      explanation: explanation,
    );
    return ActivityContent(
      sourceTitle: activity.sourceTitle,
      questions: List.unmodifiable(questions),
    );
  }

  void _parseInlineAnswers(
    List<String> lines,
    int activityIndex,
    Map<int, Map<int, String>> answers,
  ) {
    final keyLine = lines.where(
      (line) => line.toLowerCase().startsWith('answer key:'),
    );
    final pattern = RegExp(r'(\d+)\s*[-–]\s*([A-D])', caseSensitive: false);
    for (final line in keyLine) {
      for (final match in pattern.allMatches(line)) {
        answers.putIfAbsent(activityIndex, () => {})[int.parse(
          match.group(1)!,
        )] = match
            .group(2)!
            .toUpperCase();
      }
    }
  }

  List<ActivityQuestion> _parseQuestions(
    List<String> lines,
    Map<int, String> answerKey,
    Map<int, String> explanations,
  ) {
    final builders = <_QuestionBuilder>[];
    _QuestionBuilder? active;

    void finishQuestion() {
      if (active != null && active!.prompt.trim().isNotEmpty) {
        builders.add(active!);
      }
      active = null;
    }

    final questionStart = RegExp(r'^\s*(\d+)[.)]\s*(.*)$');
    final optionPattern = RegExp(r'([A-D])\.\s*(.*?)(?=[A-D]\.\s*|$)');

    for (final originalLine in lines) {
      final line = originalLine.trim();
      if (line.isEmpty ||
          line.toLowerCase().startsWith('score:') ||
          line.toLowerCase().startsWith('direction') ||
          line.toLowerCase() == 'solution:' ||
          line.toLowerCase().startsWith('answer:') ||
          line.toLowerCase().startsWith('answer key:')) {
        continue;
      }

      final questionMatch = questionStart.firstMatch(line);
      if (questionMatch != null) {
        finishQuestion();
        active = _QuestionBuilder(number: int.parse(questionMatch.group(1)!));
        final rest = questionMatch.group(2)!.trim();
        if (rest.isNotEmpty) _addLineOrOptions(active!, rest, optionPattern);
        continue;
      }
      if (active == null) continue;
      _addLineOrOptions(active!, line, optionPattern);
    }
    finishQuestion();

    return builders
        .map((builder) {
          final correct = answerKey[builder.number];
          return ActivityQuestion(
            number: builder.number,
            prompt: builder.prompt.trim(),
            options: Map.unmodifiable(builder.options),
            correctLetter: correct,
            explanation: explanations[builder.number],
            sourceIssue: _sourceIssueFor(builder.prompt),
          );
        })
        .toList(growable: false);
  }

  String? _sourceIssueFor(String prompt) {
    final normalized = prompt.toLowerCase();
    final referencesPicture =
        normalized.contains('shaded') || normalized.contains('as shown');
    final containsTextDiagram = RegExp(r'\n\s*\d').hasMatch(prompt);
    if (referencesPicture && !containsTextDiagram) {
      return 'The source worksheet refers to a picture that is missing from the DOCX file. This response is recorded without a score until the illustration is reviewed.';
    }
    return null;
  }

  void _addLineOrOptions(
    _QuestionBuilder builder,
    String line,
    RegExp optionPattern,
  ) {
    final firstOption = RegExp(r'[A-D]\.\s*').firstMatch(line);
    if (firstOption == null) {
      builder.promptLines.add(line);
      return;
    }

    final prefix = line.substring(0, firstOption.start).trim();
    if (prefix.isNotEmpty) builder.promptLines.add(prefix);
    final matches = optionPattern.allMatches(line.substring(firstOption.start));
    for (final match in matches) {
      final letter = match.group(1)!.toUpperCase();
      final text = match.group(2)!.trim();
      if (text.isNotEmpty) builder.options[letter] = text;
    }
  }
}

class _RawActivity {
  final List<String> lines = [];
}

class _QuestionBuilder {
  _QuestionBuilder({required this.number});

  final int number;
  final List<String> promptLines = [];
  final Map<String, String> options = {};

  String get prompt => promptLines.join('\n');
}

extension _IndexedIterable<T> on Iterable<T> {
  Iterable<R> mapIndexed<R>(R Function(int index, T value) convert) sync* {
    var index = 0;
    for (final value in this) {
      yield convert(index++, value);
    }
  }
}
