import 'package:flutter_test/flutter_test.dart';
import 'package:roots_classes/core/network/api_constants.dart';
import 'package:roots_classes/core/utils/security_utils.dart';
import 'package:roots_classes/core/utils/validators.dart';
import 'package:roots_classes/models/test_series_model.dart';
import 'package:roots_classes/models/educational_video_model.dart';
import 'package:roots_classes/models/home_banner_model.dart';
import 'package:roots_classes/models/team_member_model.dart';
import 'package:roots_classes/models/test_attempt_model.dart';
import 'package:roots_classes/models/question_model.dart';
import 'package:roots_classes/models/class_model.dart';
import 'package:roots_classes/models/user_model.dart';

void main() {
  group('Validators Test', () {
    test('Email validation returns null on valid emails and error message on invalid', () {
      expect(Validators.validateEmail(''), isNotNull);
      expect(Validators.validateEmail('invalid-email'), isNotNull);
      expect(Validators.validateEmail('student@rootsclasses.com'), isNull);
    });

    test('Full name validation checks length and allowed characters', () {
      expect(Validators.validateFullName(''), isNotNull);
      expect(Validators.validateFullName('A'), isNotNull);
      expect(Validators.validateFullName('Rahul Sharma'), isNull);
    });

    test('Password strength evaluation calculates score and flags correctly', () {
      final weak = Validators.evaluatePassword('123');
      expect(weak.isAcceptable, isFalse);
      expect(weak.label, equals('Weak'));

      final strong = Validators.evaluatePassword('P@ssw0rd2026!');
      expect(strong.isAcceptable, isTrue);
      expect(strong.hasUppercase, isTrue);
      expect(strong.hasLowercase, isTrue);
      expect(strong.hasDigit, isTrue);
      expect(strong.hasSpecialChar, isTrue);
    });

    test('Confirm password requires exact match', () {
      expect(Validators.validateConfirmPassword('pass1', 'pass2'), isNotNull);
      expect(Validators.validateConfirmPassword('pass1', 'pass1'), isNull);
    });

    test('Phone validation verifies 10 digits starting with 6, 7, 8, 9', () {
      expect(Validators.validatePhone(''), isNotNull);
      expect(Validators.validatePhone('1234567890'), isNotNull); // starts with 1
      expect(Validators.validatePhone('987654321'), isNotNull); // 9 digits
      expect(Validators.validatePhone('9876543210'), isNull); // valid
      expect(Validators.validatePhone('7000000000'), isNull); // valid
    });
  });

  group('Security Cryptography Test', () {
    test('Salted password hashing produces consistent SHA-256 digests', () {
      final salt = SecurityUtils.generateSalt();
      final hash1 = SecurityUtils.hashPassword('MySecurePass1!', salt);
      final hash2 = SecurityUtils.hashPassword('MySecurePass1!', salt);
      final hashDiff = SecurityUtils.hashPassword('DifferentPass!', salt);

      expect(hash1, equals(hash2));
      expect(hash1, isNot(equals(hashDiff)));
    });

    test('Random session token and OTP generators produce valid lengths', () {
      final token = SecurityUtils.generateToken(16);
      expect(token.isNotEmpty, isTrue);

      final otp = SecurityUtils.generateVerificationCode();
      expect(otp.length, equals(6));
      expect(int.tryParse(otp), isNotNull);
    });
  });

  group('Home Models and Feature Tests', () {
    test('HomeBannerModel reads a server slider', () {
      final banner = HomeBannerModel.fromJson({
        '_id': 'b1',
        'title': 'Test Banner',
        'image': 'https://example.com/a.png',
      });

      expect(banner.id, equals('b1'));
      expect(banner.title, equals('Test Banner'));
      expect(banner.imageUrl, equals('https://example.com/a.png'));
    });

    test('TeamMemberModel correctly parses faculty info', () {
      final member = TeamMemberModel.fromJson({
        'id': 't1',
        'name': 'Dr. Sharma',
        'designation': 'HOD Physics',
        'subject': 'Physics',
        'experience': '15+ Years',
        'qualification': 'Ph.D. IIT Delhi',
        'bio': 'Physics specialist.',
        'expertiseTags': ['Mechanics', 'Optics'],
      });

      expect(member.name, equals('Dr. Sharma'));
      expect(member.subject, equals('Physics'));
      expect(member.expertiseTags, contains('Mechanics'));

      // The payload carries no rating, so the model must not supply one. This
      // used to assert 4.9 - the test was locking in a fabricated figure, and
      // 4.9 stars then appeared beside a real faculty member nobody had rated.
      expect(member.rating, equals(0));
      expect(member.studentsMentored, equals(0));
    });

    test('a sparse faculty payload invents nothing', () {
      final member = TeamMemberModel.fromJson({'id': 't2'});

      expect(member.name, isEmpty);
      expect(member.designation, isEmpty);
      expect(member.subject, isEmpty);
      expect(member.experience, isEmpty);
      expect(member.qualification, isEmpty);
      expect(member.rating, equals(0));
      expect(member.studentsMentored, equals(0));
    });

    test('a sparse course payload invents no educator, rating or counts', () {
      final course = ClassModel.fromJson({'_id': 'c1', 'title': 'Physics'});

      expect(course.educator.isKnown, isFalse);
      expect(course.educator.name, isEmpty);
      expect(course.rating, equals(0));
      expect(course.totalStudents, equals(0));
      expect(course.liveClassesCount, equals(0));
      expect(course.recordedLecturesCount, equals(0));
      expect(course.studyMaterialsCount, equals(0));
      expect(course.testSeriesCount, equals(0));
    });

    test('a question with no stated answer is marked unscorable, not option A', () {
      final question = QuestionModel.fromJson({
        '_id': 'q1',
        'questionText': 'What is the SI unit of force?',
        'options': [
          {'text': 'Newton'},
          {'text': 'Joule'},
        ],
      });

      // -1, not 0. Defaulting to 0 silently made option A the right answer.
      expect(question.correctOptionIndex, equals(-1));
      expect(question.id, equals('q1'));
    });

    test('a question from the backend parses its text, options and marks', () {
      final question = QuestionModel.fromJson({
        '_id': 'q1',
        'question': 'SI unit of force?',
        'options': ['Joule', 'Newton'],
        'marks': 5,
        'subject': 'Physics',
      });

      expect(question.questionText, equals('SI unit of force?'));
      expect(question.options.map((o) => o.text), equals(['Joule', 'Newton']));
      expect(question.options.last.label, equals('B'));
      expect(question.section, equals('Physics'));
      expect(question.marksPositive, equals(5));
      expect(question.correctOptionIndex, equals(-1));
    });

    test('a published paper is one test, and a paid one is locked', () {
      final free = TestSeriesModel.fromJson(
          {'_id': 't1', 'title': 'Paper', 'duration': 30, 'totalQuestions': 20, 'price': 0, 'isPaid': false});
      final paid = TestSeriesModel.fromJson(
          {'_id': 't2', 'title': 'Paper', 'totalQuestions': 20, 'price': 149, 'isPaid': true});

      expect(free.tests.single.id, equals('t1'));
      expect(free.canAccess, isTrue);
      expect(free.negativeMarking, equals(0));
      expect(paid.canAccess, isFalse);
      expect(paid.copyWith(isPurchased: true).canAccess, isTrue);
    });

    test('course notes are listed once, with full links, and only real files', () {
      final course = ClassModel.fromJson({
        '_id': 'c1',
        'title': 'Maths',
        'modules': [
          {
            'chapters': [
              {
                'topics': [
                  {'title': 'One', 'notesUrl': '/uploads/notes/one.pdf'},
                  {
                    'title': 'Two',
                    'notesUrl': '/uploads/notes/one.pdf',
                    'resources': [
                      {'title': 'Book', 'fileUrl': 'https://example.com/book.pdf'},
                      {'title': 'Video', 'fileUrl': 'https://youtu.be/abc'},
                    ],
                  },
                  {'title': 'CV', 'notesUrl': 'https://x.com/twxxb0io08o242wlr5tk'},
                ],
              },
            ],
          },
        ],
      });

      expect(
        course.materials.map((m) => m.downloadUrl),
        equals([
          '${ApiConstants.baseUrl}/uploads/notes/one.pdf',
          'https://example.com/book.pdf',
        ]),
      );
    });

    test('a result with no server rank reports no rank', () {
      final result = TestResultModel.fromJson({
        'attemptId': 'a1',
        'testId': 't1',
        'testTitle': 'Mock 1',
      });

      // Every student used to be told they were rank 24 of 420 at the 94.2nd
      // percentile. Only the server can compute a rank.
      expect(result.rank, equals(0));
      expect(result.percentile, equals(0));
      expect(result.totalParticipants, equals(0));
    });

    test('EducationalVideoModel parses video metadata and duration', () {
      final video = EducationalVideoModel.fromJson({
        'id': 'v1',
        'title': 'Rotational Mechanics in 30 Min',
        'subject': 'Physics',
        'instructorName': 'Dr. Sharma',
        'duration': '30:00',
        'durationSeconds': 1800,
        'views': 5000,
        'category': 'JEE',
        'description': 'Master moment of inertia.',
        'topicsCovered': ['Theorem 1', 'Theorem 2'],
      });

      expect(video.duration, equals('30:00'));
      expect(video.durationSeconds, equals(1800));
      expect(video.topicsCovered.length, equals(2));
      expect(video.views, equals(5000));
    });
  });

  group('Student Backend API Integration Schema Tests', () {
    test('UserModel parses student controller response schema (_id and fullName)', () {
      final json = {
        '_id': '64abc123xyz',
        'fullName': 'Rahul Sharma',
        'email': 'rahul@gmail.com',
        'role': 'student',
        'phone': '9876543210',
        'currentClass': '11th',
        'interestedCourse': 'NEET',
        'gender': 'Male',
        'address': 'Delhi, India',
      };

      final student = UserModel.fromJson(json);

      expect(student.id, equals('64abc123xyz'));
      expect(student.name, equals('Rahul Sharma'));
      expect(student.email, equals('rahul@gmail.com'));
      expect(student.role, equals('student'));
      expect(student.phone, equals('9876543210'));
      expect(student.currentClass, equals('11th'));
      expect(student.interestedCourse, equals('NEET'));
    });

    test('ApiConstants defines student authentication endpoints correctly', () {
      expect(ApiConstants.studentRegister, equals('/student/register'));
      expect(ApiConstants.studentLogin, equals('/student/login'));
      expect(ApiConstants.studentSendOtp, equals('/student/send-otp'));
      expect(ApiConstants.studentVerifyOtp, equals('/student/verify-otp'));
      expect(ApiConstants.studentResetPassword, equals('/student/reset-password'));
    });
  });
}
