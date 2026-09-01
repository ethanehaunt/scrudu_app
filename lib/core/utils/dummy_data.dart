import '../../shared/models/profile_model.dart';
import '../../shared/models/exam_model.dart';
import '../../shared/models/exam_attempt_model.dart';
import '../../shared/models/attempt_answer_model.dart';
import '../../shared/models/question_model.dart';
import '../../shared/models/question_option_model.dart';
import '../../shared/widgets/status_badge.dart';

class DummyData {
  static ProfileModel generateStudent() => ProfileModel.dummyStudent();
  static ProfileModel generateTeacher() => ProfileModel.dummyTeacher();

  static List<QuestionModel> generateQuestions(String examId, int count) {
    final bank = [
      (
        'What is the capital of India?',
        ['Mumbai', 'New Delhi', 'Kolkata', 'Chennai'],
        1,
      ),
      (
        'Which planet is known as the Red Planet?',
        ['Venus', 'Jupiter', 'Mars', 'Saturn'],
        2,
      ),
      (
        'What is 12 × 12?',
        ['124', '144', '134', '154'],
        1,
      ),
      (
        'Who wrote the national anthem of India?',
        ['Bankim Chandra', 'Rabindranath Tagore', 'Subhas Chandra Bose', 'Mahatma Gandhi'],
        1,
      ),
      (
        'What is the chemical formula of water?',
        ['CO2', 'H2O2', 'H2O', 'NaCl'],
        2,
      ),
      (
        'Which is the largest ocean on Earth?',
        ['Atlantic', 'Indian', 'Arctic', 'Pacific'],
        3,
      ),
      (
        'What is the speed of light (approx)?',
        ['3×10⁸ m/s', '3×10⁶ m/s', '3×10¹⁰ m/s', '3×10⁴ m/s'],
        0,
      ),
      (
        'How many bones are in the adult human body?',
        ['196', '206', '216', '226'],
        1,
      ),
      (
        'What does CPU stand for?',
        ['Central Processing Unit', 'Computer Personal Unit', 'Central Program Unit', 'Core Processing Unit'],
        0,
      ),
      (
        'Which gas do plants absorb during photosynthesis?',
        ['Oxygen', 'Nitrogen', 'Carbon Dioxide', 'Hydrogen'],
        2,
      ),
    ];

    return List.generate(count.clamp(0, bank.length), (i) {
      final (text, opts, correctIdx) = bank[i];
      final qId = 'q-$examId-$i';
      return QuestionModel(
        id: qId,
        examId: examId,
        text: text,
        marks: 2,
        orderIndex: i,
        options: List.generate(opts.length, (j) => QuestionOptionModel(
          id: 'opt-$qId-$j',
          questionId: qId,
          text: opts[j],
          orderIndex: j,
          isCorrect: j == correctIdx,
        )),
      );
    });
  }

  static List<ExamModel> generateExams({int count = 5}) {
    final data = [
      ('General Knowledge Test', 'Test your general awareness with questions from science, history, and geography.', ExamStatus.published, 30, 20),
      ('Science Chapter 3 Quiz', 'Quiz on atomic structure, periodic table, and chemical bonding.', ExamStatus.published, 45, 10),
      ('Mathematics Mid-Term', 'Covers algebra, geometry, and basic calculus for Class 10 students.', ExamStatus.closed, 60, 25),
      ('History — Ancient India', 'Questions on Indus Valley, Maurya Empire, and Gupta period.', ExamStatus.draft, 30, 15),
      ('English Grammar Test', 'Test on tenses, prepositions, articles, and sentence correction.', ExamStatus.published, 20, 10),
      ('Computer Science Basics', 'Fundamentals of programming, data structures, and networking.', ExamStatus.draft, 40, 20),
    ];

    return List.generate(count.clamp(0, data.length), (i) {
      final (title, desc, status, duration, qCount) = data[i];
      final examId = 'exam-00${i + 1}';
      return ExamModel(
        id: examId,
        teacherId: 'teacher-001',
        title: title,
        description: desc,
        status: status,
        totalMarks: qCount * 2,
        durationMinutes: duration,
        questionCount: qCount,
        questions: generateQuestions(examId, qCount.clamp(0, 10)),
        createdAt: DateTime(2024, 6 + i, 1),
        publishedAt: status != ExamStatus.draft ? DateTime(2024, 6 + i, 3) : null,
      );
    });
  }

  static List<ExamAttemptModel> generateAttempts({int count = 3}) {
    final exams = generateExams();
    final submittedExams = exams.where((e) => e.status != ExamStatus.draft).toList();

    // student-001 attempts (one per published exam, for the current student flow)
    final student001Attempts = List.generate(count.clamp(0, submittedExams.length), (i) {
      final exam = submittedExams[i];
      final score = ((exam.totalMarks * (0.5 + i * 0.15)).round()).clamp(0, exam.totalMarks);
      final percentage = (score / exam.totalMarks * 100);
      final answers = exam.questions.map((q) {
        final correct = q.correctOption;
        final gotCorrect = i > 0;
        return AttemptAnswerModel(
          id: 'ans-s001-$i-${q.id}',
          attemptId: 'attempt-s001-$i',
          questionId: q.id,
          selectedOptionId: gotCorrect ? correct?.id : q.options.first.id,
          isCorrect: gotCorrect,
          marksObtained: gotCorrect ? q.marks : 0,
        );
      }).toList();
      return ExamAttemptModel(
        id: 'attempt-s001-$i',
        examId: exam.id,
        studentId: 'student-001',
        score: score,
        totalMarks: exam.totalMarks,
        percentage: percentage,
        status: AttemptStatus.graded,
        answers: answers,
        startedAt: DateTime(2024, 7 + i, 10, 9, 0),
        submittedAt: DateTime(2024, 7 + i, 10, 9, exam.durationMinutes - 5),
      );
    });

    // Extra students attempting the first published exam
    final extraStudents = [
      ('student-002', 'Priya Sharma',   0.85, true),
      ('student-003', 'Rahul Verma',    0.40, false),
      ('student-004', 'Ananya Singh',   0.70, true),
      ('student-005', 'Karan Mehta',    0.55, false),
    ];

    final extraAttempts = <ExamAttemptModel>[];
    if (submittedExams.isNotEmpty) {
      final exam = submittedExams[0];
      for (var idx = 0; idx < extraStudents.length; idx++) {
        final (sid, _, ratio, _) = extraStudents[idx];
        final score = (exam.totalMarks * ratio).round().clamp(0, exam.totalMarks);
        final percentage = score / exam.totalMarks * 100;
        final answers = exam.questions.asMap().entries.map((e) {
          final qi = e.key;
          final q = e.value;
          final correct = q.correctOption;
          final gotCorrect = qi < (exam.questions.length * ratio).round();
          return AttemptAnswerModel(
            id: 'ans-$sid-${q.id}',
            attemptId: 'attempt-$sid',
            questionId: q.id,
            selectedOptionId: gotCorrect ? correct?.id : q.options.first.id,
            isCorrect: gotCorrect,
            marksObtained: gotCorrect ? q.marks : 0,
          );
        }).toList();
        extraAttempts.add(ExamAttemptModel(
          id: 'attempt-$sid',
          examId: exam.id,
          studentId: sid,
          score: score,
          totalMarks: exam.totalMarks,
          percentage: percentage,
          status: AttemptStatus.graded,
          answers: answers,
          startedAt: DateTime(2024, 7, 10 + idx, 9, 0),
          submittedAt: DateTime(2024, 7, 10 + idx, 9, exam.durationMinutes - 3),
        ));
      }
    }

    return [...student001Attempts, ...extraAttempts];
  }
}
