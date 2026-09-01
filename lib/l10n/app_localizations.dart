import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Scrúdú'**
  String get appName;

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Scrúdú - Online Exam Platform'**
  String get appTitle;

  /// No description provided for @navigationHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navigationHome;

  /// No description provided for @navigationExams.
  ///
  /// In en, this message translates to:
  /// **'Exams'**
  String get navigationExams;

  /// No description provided for @navigationDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navigationDashboard;

  /// No description provided for @navigationProfile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get navigationProfile;

  /// No description provided for @navigationResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get navigationResults;

  /// No description provided for @navigationSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navigationSettings;

  /// No description provided for @buttonCreate.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get buttonCreate;

  /// No description provided for @buttonStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get buttonStart;

  /// No description provided for @buttonSubmit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get buttonSubmit;

  /// No description provided for @buttonNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get buttonNext;

  /// No description provided for @buttonPrevious.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get buttonPrevious;

  /// No description provided for @buttonLogin.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get buttonLogin;

  /// No description provided for @buttonSignUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get buttonSignUp;

  /// No description provided for @buttonLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get buttonLogout;

  /// No description provided for @buttonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get buttonSave;

  /// No description provided for @buttonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get buttonCancel;

  /// No description provided for @buttonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get buttonRetry;

  /// No description provided for @buttonViewResults.
  ///
  /// In en, this message translates to:
  /// **'View Results'**
  String get buttonViewResults;

  /// No description provided for @buttonReviewAnswers.
  ///
  /// In en, this message translates to:
  /// **'Review Answers'**
  String get buttonReviewAnswers;

  /// No description provided for @buttonTakeAnotherExam.
  ///
  /// In en, this message translates to:
  /// **'Take Another Exam'**
  String get buttonTakeAnotherExam;

  /// No description provided for @buttonBackToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to Dashboard'**
  String get buttonBackToDashboard;

  /// No description provided for @buttonEditExam.
  ///
  /// In en, this message translates to:
  /// **'Edit Exam'**
  String get buttonEditExam;

  /// No description provided for @buttonDeleteExam.
  ///
  /// In en, this message translates to:
  /// **'Delete Exam'**
  String get buttonDeleteExam;

  /// No description provided for @buttonPublishExam.
  ///
  /// In en, this message translates to:
  /// **'Publish Exam'**
  String get buttonPublishExam;

  /// No description provided for @buttonCloseExam.
  ///
  /// In en, this message translates to:
  /// **'Close Exam'**
  String get buttonCloseExam;

  /// No description provided for @buttonSaveAsDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as Draft'**
  String get buttonSaveAsDraft;

  /// No description provided for @screenTitleDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get screenTitleDashboard;

  /// No description provided for @screenTitleAvailableExams.
  ///
  /// In en, this message translates to:
  /// **'Available Exams'**
  String get screenTitleAvailableExams;

  /// No description provided for @screenTitleCreateExam.
  ///
  /// In en, this message translates to:
  /// **'Create Exam'**
  String get screenTitleCreateExam;

  /// No description provided for @screenTitleTakeExam.
  ///
  /// In en, this message translates to:
  /// **'Take Exam'**
  String get screenTitleTakeExam;

  /// No description provided for @screenTitleResults.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get screenTitleResults;

  /// No description provided for @screenTitleEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get screenTitleEditProfile;

  /// No description provided for @screenTitleExamResults.
  ///
  /// In en, this message translates to:
  /// **'Exam Results'**
  String get screenTitleExamResults;

  /// No description provided for @screenTitleStudentResults.
  ///
  /// In en, this message translates to:
  /// **'Student Results'**
  String get screenTitleStudentResults;

  /// No description provided for @screenTitleProgressHistory.
  ///
  /// In en, this message translates to:
  /// **'Progress & History'**
  String get screenTitleProgressHistory;

  /// No description provided for @screenTitleExamDetails.
  ///
  /// In en, this message translates to:
  /// **'Exam Details'**
  String get screenTitleExamDetails;

  /// No description provided for @formLabelEmail.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get formLabelEmail;

  /// No description provided for @formLabelPassword.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get formLabelPassword;

  /// No description provided for @formLabelConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get formLabelConfirmPassword;

  /// No description provided for @formLabelName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get formLabelName;

  /// No description provided for @formLabelDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get formLabelDuration;

  /// No description provided for @formLabelDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get formLabelDescription;

  /// No description provided for @formLabelRole.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get formLabelRole;

  /// No description provided for @formLabelExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam Title'**
  String get formLabelExamTitle;

  /// No description provided for @formLabelQuestionText.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get formLabelQuestionText;

  /// No description provided for @formLabelMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get formLabelMarks;

  /// No description provided for @formLabelOption.
  ///
  /// In en, this message translates to:
  /// **'Option'**
  String get formLabelOption;

  /// No description provided for @formLabelCorrectAnswer.
  ///
  /// In en, this message translates to:
  /// **'Correct Answer'**
  String get formLabelCorrectAnswer;

  /// No description provided for @formHintEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Enter your email address'**
  String get formHintEnterEmail;

  /// No description provided for @formHintEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Enter a strong password'**
  String get formHintEnterPassword;

  /// No description provided for @formHintEnterName.
  ///
  /// In en, this message translates to:
  /// **'Enter your full name'**
  String get formHintEnterName;

  /// No description provided for @formHintEnterExamTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter exam title'**
  String get formHintEnterExamTitle;

  /// No description provided for @formHintEnterDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter description (optional)'**
  String get formHintEnterDescription;

  /// No description provided for @formHintEnterQuestionText.
  ///
  /// In en, this message translates to:
  /// **'Enter question text'**
  String get formHintEnterQuestionText;

  /// No description provided for @formHintEnterOptionText.
  ///
  /// In en, this message translates to:
  /// **'Enter option text'**
  String get formHintEnterOptionText;

  /// No description provided for @formHintSelectRole.
  ///
  /// In en, this message translates to:
  /// **'Select your role'**
  String get formHintSelectRole;

  /// No description provided for @statusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get statusDraft;

  /// No description provided for @statusPublished.
  ///
  /// In en, this message translates to:
  /// **'Published'**
  String get statusPublished;

  /// No description provided for @statusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get statusClosed;

  /// No description provided for @statusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In Progress'**
  String get statusInProgress;

  /// No description provided for @statusSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get statusSubmitted;

  /// No description provided for @messageLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get messageLoading;

  /// No description provided for @messageSuccess.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get messageSuccess;

  /// No description provided for @messageError.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get messageError;

  /// No description provided for @messageNoDataFound.
  ///
  /// In en, this message translates to:
  /// **'No data found'**
  String get messageNoDataFound;

  /// No description provided for @messageTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get messageTryAgain;

  /// No description provided for @messagePleaseTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Please try again'**
  String get messagePleaseTryAgain;

  /// No description provided for @messageSomethingWentWrong.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get messageSomethingWentWrong;

  /// No description provided for @messageExamStarted.
  ///
  /// In en, this message translates to:
  /// **'Exam started'**
  String get messageExamStarted;

  /// No description provided for @messageExamSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Exam submitted successfully'**
  String get messageExamSubmitted;

  /// No description provided for @messageExamPublished.
  ///
  /// In en, this message translates to:
  /// **'Exam published successfully'**
  String get messageExamPublished;

  /// No description provided for @messageProfileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully'**
  String get messageProfileUpdated;

  /// No description provided for @examInfoQuestions.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get examInfoQuestions;

  /// No description provided for @examInfoMarks.
  ///
  /// In en, this message translates to:
  /// **'Marks'**
  String get examInfoMarks;

  /// No description provided for @examInfoDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get examInfoDuration;

  /// No description provided for @examInfoAttempts.
  ///
  /// In en, this message translates to:
  /// **'Attempts'**
  String get examInfoAttempts;

  /// No description provided for @examInfoTotalMarks.
  ///
  /// In en, this message translates to:
  /// **'Total Marks'**
  String get examInfoTotalMarks;

  /// No description provided for @examInfoDurationMinutes.
  ///
  /// In en, this message translates to:
  /// **'Duration (minutes)'**
  String get examInfoDurationMinutes;

  /// No description provided for @examInfoQuestionCount.
  ///
  /// In en, this message translates to:
  /// **'Number of Questions'**
  String get examInfoQuestionCount;

  /// No description provided for @examInfoAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average Score'**
  String get examInfoAverageScore;

  /// No description provided for @examInfoTotalAttempts.
  ///
  /// In en, this message translates to:
  /// **'Total Attempts'**
  String get examInfoTotalAttempts;

  /// No description provided for @examInfoNoQuestionsAdded.
  ///
  /// In en, this message translates to:
  /// **'No questions added yet'**
  String get examInfoNoQuestionsAdded;

  /// No description provided for @resultScore.
  ///
  /// In en, this message translates to:
  /// **'Score'**
  String get resultScore;

  /// No description provided for @resultPercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get resultPercentage;

  /// No description provided for @resultPassed.
  ///
  /// In en, this message translates to:
  /// **'Passed'**
  String get resultPassed;

  /// No description provided for @resultFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get resultFailed;

  /// No description provided for @resultCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct'**
  String get resultCorrect;

  /// No description provided for @resultIncorrect.
  ///
  /// In en, this message translates to:
  /// **'Incorrect'**
  String get resultIncorrect;

  /// No description provided for @resultSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get resultSkipped;

  /// No description provided for @resultTimeTaken.
  ///
  /// In en, this message translates to:
  /// **'Time Taken'**
  String get resultTimeTaken;

  /// No description provided for @resultYourScore.
  ///
  /// In en, this message translates to:
  /// **'Your Score'**
  String get resultYourScore;

  /// No description provided for @resultCorrectAnswers.
  ///
  /// In en, this message translates to:
  /// **'Correct Answers'**
  String get resultCorrectAnswers;

  /// No description provided for @resultIncorrectAnswers.
  ///
  /// In en, this message translates to:
  /// **'Incorrect Answers'**
  String get resultIncorrectAnswers;

  /// No description provided for @resultSkippedQuestions.
  ///
  /// In en, this message translates to:
  /// **'Skipped Questions'**
  String get resultSkippedQuestions;

  /// No description provided for @resultAccuracy.
  ///
  /// In en, this message translates to:
  /// **'Accuracy'**
  String get resultAccuracy;

  /// No description provided for @resultBestScore.
  ///
  /// In en, this message translates to:
  /// **'Best Score'**
  String get resultBestScore;

  /// No description provided for @resultWorstScore.
  ///
  /// In en, this message translates to:
  /// **'Worst Score'**
  String get resultWorstScore;

  /// No description provided for @resultAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average Score in Exams'**
  String get resultAverageScore;

  /// No description provided for @roleStudent.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get roleStudent;

  /// No description provided for @roleTeacher.
  ///
  /// In en, this message translates to:
  /// **'Teacher'**
  String get roleTeacher;

  /// No description provided for @errorInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email address'**
  String get errorInvalidEmail;

  /// No description provided for @errorWeakPassword.
  ///
  /// In en, this message translates to:
  /// **'Password is too weak'**
  String get errorWeakPassword;

  /// No description provided for @errorPasswordMismatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get errorPasswordMismatch;

  /// No description provided for @errorFieldRequired.
  ///
  /// In en, this message translates to:
  /// **'This field is required'**
  String get errorFieldRequired;

  /// No description provided for @errorNetworkError.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection'**
  String get errorNetworkError;

  /// No description provided for @errorServerError.
  ///
  /// In en, this message translates to:
  /// **'Server error. Please try again'**
  String get errorServerError;

  /// No description provided for @errorEmailAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'Email already exists'**
  String get errorEmailAlreadyExists;

  /// No description provided for @errorInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Invalid email or password'**
  String get errorInvalidCredentials;

  /// No description provided for @errorExamNotFound.
  ///
  /// In en, this message translates to:
  /// **'Exam not found'**
  String get errorExamNotFound;

  /// No description provided for @errorAttemptNotFound.
  ///
  /// In en, this message translates to:
  /// **'Attempt not found'**
  String get errorAttemptNotFound;

  /// No description provided for @errorCannotEditPublishedExam.
  ///
  /// In en, this message translates to:
  /// **'Cannot edit a published exam'**
  String get errorCannotEditPublishedExam;

  /// No description provided for @errorAtLeastOneQuestionRequired.
  ///
  /// In en, this message translates to:
  /// **'At least one question is required'**
  String get errorAtLeastOneQuestionRequired;

  /// No description provided for @greetingHello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get greetingHello;

  /// No description provided for @greetingWelcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Scrúdú'**
  String get greetingWelcome;

  /// No description provided for @greetingWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back'**
  String get greetingWelcomeBack;

  /// No description provided for @greetingGoodMorning.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get greetingGoodMorning;

  /// No description provided for @greetingGoodAfternoon.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get greetingGoodAfternoon;

  /// No description provided for @greetingGoodEvening.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get greetingGoodEvening;

  /// No description provided for @validationEmailRequired.
  ///
  /// In en, this message translates to:
  /// **'Email is required'**
  String get validationEmailRequired;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Password is required'**
  String get validationPasswordRequired;

  /// No description provided for @validationNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Name is required'**
  String get validationNameRequired;

  /// No description provided for @validationDurationRequired.
  ///
  /// In en, this message translates to:
  /// **'Duration is required'**
  String get validationDurationRequired;

  /// No description provided for @validationInvalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get validationInvalidEmail;

  /// No description provided for @validationPasswordTooShort.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 6 characters'**
  String get validationPasswordTooShort;

  /// No description provided for @validationPasswordMustContainNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get validationPasswordMustContainNumber;

  /// No description provided for @validationPasswordMustContainSpecialChar.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one special character'**
  String get validationPasswordMustContainSpecialChar;

  /// No description provided for @examTakingQuestionNumber.
  ///
  /// In en, this message translates to:
  /// **'Question {number}'**
  String examTakingQuestionNumber(Object number);

  /// No description provided for @examTakingQuestionNumberOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String examTakingQuestionNumberOf(Object current, Object total);

  /// No description provided for @examTakingProgress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get examTakingProgress;

  /// No description provided for @examTakingAnswered.
  ///
  /// In en, this message translates to:
  /// **'Answered'**
  String get examTakingAnswered;

  /// No description provided for @examTakingSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get examTakingSkipped;

  /// No description provided for @examTakingRemainingTime.
  ///
  /// In en, this message translates to:
  /// **'Remaining Time'**
  String get examTakingRemainingTime;

  /// No description provided for @examTakingTimeExpired.
  ///
  /// In en, this message translates to:
  /// **'Time Expired'**
  String get examTakingTimeExpired;

  /// No description provided for @examTakingSubmitConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to submit the exam?'**
  String get examTakingSubmitConfirmation;

  /// No description provided for @examTakingUnansweredQuestions.
  ///
  /// In en, this message translates to:
  /// **'You have unanswered questions'**
  String get examTakingUnansweredQuestions;

  /// No description provided for @examTakingAllAnswers.
  ///
  /// In en, this message translates to:
  /// **'All Answers'**
  String get examTakingAllAnswers;

  /// No description provided for @examTakingJumpToQuestion.
  ///
  /// In en, this message translates to:
  /// **'Jump to Question'**
  String get examTakingJumpToQuestion;

  /// No description provided for @profileMyProfile.
  ///
  /// In en, this message translates to:
  /// **'My Profile'**
  String get profileMyProfile;

  /// No description provided for @profileEditProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit Profile'**
  String get profileEditProfile;

  /// No description provided for @profileChangePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get profileChangePassword;

  /// No description provided for @profileSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// No description provided for @profileTheme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get profileTheme;

  /// No description provided for @profileLanguage.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profileLanguage;

  /// No description provided for @profileAbout.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get profileAbout;

  /// No description provided for @profileLogout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get profileLogout;

  /// No description provided for @profileJoinDate.
  ///
  /// In en, this message translates to:
  /// **'Join Date'**
  String get profileJoinDate;

  /// No description provided for @profileExamsCreated.
  ///
  /// In en, this message translates to:
  /// **'Exams Created'**
  String get profileExamsCreated;

  /// No description provided for @profileExamsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Exams Completed'**
  String get profileExamsCompleted;

  /// No description provided for @dashboardTotalExams.
  ///
  /// In en, this message translates to:
  /// **'Total Exams'**
  String get dashboardTotalExams;

  /// No description provided for @dashboardExamsCompleted.
  ///
  /// In en, this message translates to:
  /// **'Exams Completed'**
  String get dashboardExamsCompleted;

  /// No description provided for @dashboardAverageScore.
  ///
  /// In en, this message translates to:
  /// **'Average Score'**
  String get dashboardAverageScore;

  /// No description provided for @dashboardTotalAttempts.
  ///
  /// In en, this message translates to:
  /// **'Total Attempts'**
  String get dashboardTotalAttempts;

  /// No description provided for @dashboardExamsTaken.
  ///
  /// In en, this message translates to:
  /// **'Exams Taken'**
  String get dashboardExamsTaken;

  /// No description provided for @dashboardActiveExams.
  ///
  /// In en, this message translates to:
  /// **'Active Exams'**
  String get dashboardActiveExams;

  /// No description provided for @dashboardRecentResults.
  ///
  /// In en, this message translates to:
  /// **'Recent Results'**
  String get dashboardRecentResults;

  /// No description provided for @dashboardStudentPerformance.
  ///
  /// In en, this message translates to:
  /// **'Student Performance'**
  String get dashboardStudentPerformance;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
