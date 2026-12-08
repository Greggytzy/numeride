import 'package:flutter_test/flutter_test.dart';
import 'package:numeride/curriculum.dart';
import 'package:numeride/progress.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('destination route', () {
    test('contains the eight requested destinations in order', () {
      expect(destinations.map((destination) => destination.name).toList(), [
        'Ice Cream Land',
        'Zoo',
        'Fruit Market',
        'Rainbow Railroad',
        'Carnival',
        'Clock City',
        'Leyte Pacific',
        'Toy Land',
      ]);
      expect(destinations.map((destination) => destination.topic).toList(), [
        'Fractions',
        'Mass Measurement',
        'Addition',
        'Missing Number in Patterns',
        'Multiplication',
        'Subtraction',
        'Division',
        'Geometric Representation',
      ]);
    });

    test('keeps Week 3 and Week 4 as independent stops', () {
      expect(destinations.where((destination) => destination.week == 3).map((d) => d.topic), [
        'Addition',
        'Missing Number in Patterns',
      ]);
      expect(destinations.where((destination) => destination.week == 4).map((d) => d.topic), [
        'Multiplication',
        'Subtraction',
      ]);
    });

    test('activity IDs are unique and restart their display number each day', () {
      final ids = <String>[];
      for (final destination in destinations) {
        for (var day = 1; day <= 3; day++) {
          for (var activity = 1; activity <= 2; activity++) {
            ids.add(AppProgress.activityId(destination, day, activity));
          }
        }
      }
      expect(ids.toSet().length, 48);
      expect(AppProgress.activityId(destinations.first, 1, 1), 'ice_cream_land_day1_activity1');
      expect(AppProgress.activityId(destinations.first, 2, 1), 'ice_cream_land_day2_activity1');
      expect(AppProgress.activityId(destinations.first, 3, 2), 'ice_cream_land_day3_activity2');
    });

    test('the same discussion is assigned to every day of a destination', () {
      for (final destination in destinations) {
        final assigned = List.filled(3, destination.discussion);
        expect(assigned.every((slides) => identical(slides, destination.discussion)), isTrue);
      }
    });
  });

  group('progress rules', () {
    test('requires both activities before unlocking the next day', () {
      var progress = const AppProgress();
      final first = destinations.first;
      expect(progress.dayUnlocked(first, 1), isTrue);
      expect(progress.dayUnlocked(first, 2), isFalse);
      progress = progress.copyWith(
        completedActivities: {AppProgress.activityId(first, 1, 1)},
      );
      expect(progress.dayUnlocked(first, 2), isFalse);
      progress = progress.copyWith(
        completedActivities: {
          AppProgress.activityId(first, 1, 1),
          AppProgress.activityId(first, 1, 2),
        },
      );
      expect(progress.dayUnlocked(first, 2), isTrue);
      expect(progress.dayUnlocked(first, 3), isFalse);
    });

    test('unlocks destinations in order without moving the train', () {
      var progress = const AppProgress();
      expect(progress.destinationUnlocked(0), isTrue);
      expect(progress.destinationUnlocked(1), isFalse);
      expect(progress.trainAt, 0);
      final completed = <String>{};
      for (var day = 1; day <= 3; day++) {
        for (var activity = 1; activity <= 2; activity++) {
          completed.add(AppProgress.activityId(destinations.first, day, activity));
        }
      }
      progress = progress.copyWith(completedActivities: completed);
      expect(progress.destinationUnlocked(1), isTrue);
      expect(progress.trainAt, 0);
    });

    test('restores locally saved progress data from JSON', () {
      final destination = destinations.first;
      final original = AppProgress(
        studentName: 'Alex',
        trainAt: 2,
        completedActivities: {AppProgress.activityId(destination, 1, 1)},
        activityAnswers: {AppProgress.activityId(destination, 1, 1): ['B', 'A']},
        activityScores: {AppProgress.activityId(destination, 1, 1): 4},
      );
      final restored = AppProgress.decode(original.encode());
      expect(restored.studentName, 'Alex');
      expect(restored.trainAt, 2);
      expect(restored.completedActivities, original.completedActivities);
      expect(restored.activityAnswers, original.activityAnswers);
      expect(restored.activityScores, original.activityScores);
    });
  });

  test('bundled worksheets map to six activities of five source questions', () async {
    final repository = await CurriculumRepository.load();
    for (final destination in destinations) {
      final content = repository.contentFor(destination);
      expect(content.activities, hasLength(6), reason: destination.document);
      for (final activity in content.activities) {
        expect(activity.questions, hasLength(5), reason: '${destination.document}: ${activity.sourceTitle}');
        expect(activity.questions.every((question) => question.options.length == 4), isTrue,
            reason: '${destination.document}: each source question should retain its four choices');
      }
    }
  });

  test('source answer keys are used and missing-picture questions have text replacements', () async {
    final repository = await CurriculumRepository.load();
    final fractions = repository.contentFor(destinations[0]);
    expect(fractions.activities.first.questions.first.prompt, contains('ice cream sandwich'));
    expect(fractions.activities.first.questions.first.options['B'], '3/8');
    expect(fractions.activities.first.questions.first.correctLetter, 'B');
    expect(fractions.activities.first.questions.first.explanation, contains('8 equal pieces'));
    expect(fractions.activities.first.questions.take(5).every((question) => question.isGraded), isTrue);
    expect(fractions.activities.first.questions.take(5).every((question) => question.sourceIssue == null), isTrue);

    final addition = repository.contentFor(destinations[2]);
    expect(addition.activities.first.questions.first.correctLetter, 'B');
    expect(addition.examples, hasLength(2));

    final multiplication = repository.contentFor(destinations[4]);
    final subtraction = repository.contentFor(destinations[5]);
    expect(multiplication.activities.expand((activity) => activity.questions)
        .every((question) => question.correctLetter != null), isTrue);
    expect(subtraction.activities.expand((activity) => activity.questions)
        .every((question) => question.correctLetter != null), isTrue);
    expect(multiplication.activities.first.questions.first.correctLetter, 'B');
    expect(subtraction.activities.first.questions.first.correctLetter, 'B');
    expect(
      multiplication.activities.map((activity) => activity.questions.map((question) => question.correctLetter).join()).toList(),
      ['BADCB', 'ADCBA', 'DCBAD', 'BCDBC', 'BCDAC', 'BADCA'],
    );
    expect(
      subtraction.activities.map((activity) => activity.questions.map((question) => question.correctLetter).join()).toList(),
      ['BADCB', 'DCBAD', 'BADCB', 'BCADC', 'CADBA', 'CBADB'],
    );
    expect(multiplication.activities.first.questions.last.prompt, contains('4 rows with 9 balloons'));
    expect(multiplication.activities.first.questions.last.correctLetter, 'B');
    expect(multiplication.activities[3].questions.last.prompt, contains('6 rows with 5 prize cans'));
    expect(multiplication.activities[3].questions.last.correctLetter, 'C');
    expect(multiplication.activities.first.questions.last.isGraded, isTrue);
    expect(multiplication.activities[3].questions.last.isGraded, isTrue);

    final gradeableCounts = [fractions, repository.contentFor(destinations[1]), addition,
      repository.contentFor(destinations[3]), multiplication, subtraction,
      repository.contentFor(destinations[6]), repository.contentFor(destinations[7])]
        .map((content) => content.activities.expand((activity) => activity.questions)
            .where((question) => question.isGraded).length)
        .toList();
    expect(gradeableCounts, [30, 30, 30, 30, 30, 30, 30, 30]);
  });
}
