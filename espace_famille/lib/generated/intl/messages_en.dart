// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(count) =>
      "${Intl.plural(count, one: '1 day', other: '${count} days')}";

  static String m1(profileName) => "Make a quick evaluation of ${profileName}";

  static String m2(profileName) => "Rate ${profileName}";

  static String m3(profileName) => "Evaluations of ${profileName}";

  static String m4(count) =>
      "${Intl.plural(count, one: '1 hour', other: '${count} hours')}";

  static String m5(minutes) => "${minutes} mins ago";

  static String m6(count) =>
      "${Intl.plural(count, zero: 'Just now', one: '1 min', other: '${count} mins')}";

  static String m7(count) =>
      "${Intl.plural(count, one: '1 month', other: '${count} months')}";

  static String m8(count) =>
      "${Intl.plural(count, one: '1 week', other: '${count} weeks')}";

  static String m9(count) =>
      "${Intl.plural(count, one: '1 year', other: '${count} years')}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "AboutUsText": MessageLookupByLibrary.simpleMessage(
      "The Space Family app was designed and developed by Jean Pierre Nduwimana, a computer engineering student passionate about the world of mobile applications. The application was created in 2025 as part of his personal learning and his desire to acquire new skills. \n Jean Pierre put all his know-how and enthusiasm into the creation of this application, with the aim of offering a smooth and intuitive user experience. This application reflects his commitment to learning, experimenting and creating practical solutions that meet the needs of users. \n As a constantly evolving developer, Jean Pierre would be delighted to receive your comments and suggestions which will be essential for the continuous improvement of the application. Thank you for using the Espace Famille application and being part of this growing project!",
    ),
    "appBarGroceriePageTitle": MessageLookupByLibrary.simpleMessage("Grocery"),
    "appBarHomePageTitle": MessageLookupByLibrary.simpleMessage("Family Space"),
    "appBarProfileTitle": MessageLookupByLibrary.simpleMessage("Profile"),
    "appBarTaskPageTitle": MessageLookupByLibrary.simpleMessage(
      "Available Tasks",
    ),
    "appBaraboutUsPageTitle": MessageLookupByLibrary.simpleMessage(
      "About the Space Family app",
    ),
    "appOptionAboutUs": MessageLookupByLibrary.simpleMessage("About Us"),
    "appOptionDeconnexion": MessageLookupByLibrary.simpleMessage("Log Out"),
    "appOptionEditProfile": MessageLookupByLibrary.simpleMessage(
      "Edit My Profile",
    ),
    "appOptionFamily": MessageLookupByLibrary.simpleMessage("My Family"),
    "appOptionNotifications": MessageLookupByLibrary.simpleMessage(
      "Notifications",
    ),
    "appOptionProfile": MessageLookupByLibrary.simpleMessage("My Profile"),
    "bottomNavHome": MessageLookupByLibrary.simpleMessage("Home"),
    "bottomNavSpaceFamily": MessageLookupByLibrary.simpleMessage("Space"),
    "buttonAdd": MessageLookupByLibrary.simpleMessage("Add"),
    "buttonAddFood": MessageLookupByLibrary.simpleMessage("Add Food"),
    "buttonAddSubTask": MessageLookupByLibrary.simpleMessage("Add Sub-tasks"),
    "buttonCancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "buttonConnexion": MessageLookupByLibrary.simpleMessage("Log In"),
    "buttonConnexionWith": MessageLookupByLibrary.simpleMessage("Log In with"),
    "buttonCreateAccont": MessageLookupByLibrary.simpleMessage("Register"),
    "buttonCreateEvent": MessageLookupByLibrary.simpleMessage(
      "Create un event",
    ),
    "buttonDeleteImage": MessageLookupByLibrary.simpleMessage("Delete image"),
    "buttonJoinMyFamily": MessageLookupByLibrary.simpleMessage(
      "Joinde ma famille",
    ),
    "buttonJoinSpace": MessageLookupByLibrary.simpleMessage(
      "Join family space",
    ),
    "buttonOwnAtask": MessageLookupByLibrary.simpleMessage(
      "I\'ll take care of it 😌",
    ),
    "buttonSave": MessageLookupByLibrary.simpleMessage("Save"),
    "buttonSeeMore": MessageLookupByLibrary.simpleMessage("See More"),
    "buttonSend": MessageLookupByLibrary.simpleMessage("Send"),
    "buttonSendCommentOrSuggestions": MessageLookupByLibrary.simpleMessage(
      "Send your comments or suggestions",
    ),
    "buttonShowSchedure": MessageLookupByLibrary.simpleMessage("Show Schedule"),
    "buttonTaskDone": MessageLookupByLibrary.simpleMessage("Task is done! 👍"),
    "buttonTaskTransfer": MessageLookupByLibrary.simpleMessage("Tranfer"),
    "buttonUploadImage": MessageLookupByLibrary.simpleMessage("Upload Image"),
    "connexionPageTitle": MessageLookupByLibrary.simpleMessage("Log In"),
    "days": m0,
    "dialogQuickRatingTitle": m1,
    "dialogRatingTitle": m2,
    "dialogTaskDetailTitle": MessageLookupByLibrary.simpleMessage(
      "My task details",
    ),
    "dialogUserSuggestionsSubTitle": MessageLookupByLibrary.simpleMessage(
      "Please let us know your comments or suggestions",
    ),
    "dialogUserSuggestionsTitle": MessageLookupByLibrary.simpleMessage(
      "We would like to hear from you",
    ),
    "evaluationProfilePageTitle": m3,
    "groceriePageSubTitle": MessageLookupByLibrary.simpleMessage(
      "Add here any missing food items.",
    ),
    "groceriePageTitle": MessageLookupByLibrary.simpleMessage(
      "What\'s missing in the fridge?",
    ),
    "homePageSectionTitle1": MessageLookupByLibrary.simpleMessage(
      "Always connect with your loved ones!",
    ),
    "homePageSectionTitle2": MessageLookupByLibrary.simpleMessage(
      "Easy grocery management, Yum !",
    ),
    "homePageSectionTitle3": MessageLookupByLibrary.simpleMessage(
      "Better when organized as a family!",
    ),
    "homePageSectionTitle4": MessageLookupByLibrary.simpleMessage(
      "Stay updated on family events!",
    ),
    "homePageSectionTitle5": MessageLookupByLibrary.simpleMessage(
      "Overview of your family members!",
    ),
    "homePageTitleEvents": MessageLookupByLibrary.simpleMessage("Events"),
    "homePageTitleGrocerieList": MessageLookupByLibrary.simpleMessage(
      "Grocery list",
    ),
    "homePageTitleRanking": MessageLookupByLibrary.simpleMessage("Ranking"),
    "homePageTitleTask": MessageLookupByLibrary.simpleMessage("Tasks"),
    "hours": m4,
    "labeAutomaticMessage": MessageLookupByLibrary.simpleMessage(
      "Automatic Message",
    ),
    "labelAchat": MessageLookupByLibrary.simpleMessage("Purchased"),
    "labelAddComment": MessageLookupByLibrary.simpleMessage("Add a comment"),
    "labelAnnually": MessageLookupByLibrary.simpleMessage("Annually"),
    "labelBravo": MessageLookupByLibrary.simpleMessage("Well Done"),
    "labelChooseRecurrence": MessageLookupByLibrary.simpleMessage(
      "Choose recurrence:",
    ),
    "labelCommentDescription": MessageLookupByLibrary.simpleMessage(
      "Your comment may be for an opinion, additional information about the event, a reminder or other.",
    ),
    "labelDaily": MessageLookupByLibrary.simpleMessage("Daily"),
    "labelDay": MessageLookupByLibrary.simpleMessage("Day"),
    "labelDelete": MessageLookupByLibrary.simpleMessage("Delete"),
    "labelDeleteMyComment": MessageLookupByLibrary.simpleMessage(
      "Delete my comment",
    ),
    "labelDescription": MessageLookupByLibrary.simpleMessage("Description"),
    "labelDescriptionOptional": MessageLookupByLibrary.simpleMessage(
      "Description (optional)",
    ),
    "labelDone": MessageLookupByLibrary.simpleMessage("Done"),
    "labelError": MessageLookupByLibrary.simpleMessage("Error"),
    "labelErrorFieldEmpty": MessageLookupByLibrary.simpleMessage(
      "One or several fields can\'t be empty 😓",
    ),
    "labelFoodName": MessageLookupByLibrary.simpleMessage("Food Name"),
    "labelHintMessage": MessageLookupByLibrary.simpleMessage("Your message..."),
    "labelHintTaskName": MessageLookupByLibrary.simpleMessage(
      "What\'s your task?",
    ),
    "labelHintWhatsUp": MessageLookupByLibrary.simpleMessage("What\'s new?"),
    "labelMinutesPassed": m5,
    "labelNew": MessageLookupByLibrary.simpleMessage("New"),
    "labelNon": MessageLookupByLibrary.simpleMessage("No"),
    "labelOneTime": MessageLookupByLibrary.simpleMessage("One Time"),
    "labelOptionalComment": MessageLookupByLibrary.simpleMessage(
      "Your comment (Optional)",
    ),
    "labelOptionnal": MessageLookupByLibrary.simpleMessage("(optionnal)"),
    "labelOr": MessageLookupByLibrary.simpleMessage("Or"),
    "labelPassword": MessageLookupByLibrary.simpleMessage("Password"),
    "labelPasswordConfirm": MessageLookupByLibrary.simpleMessage(
      "Confirm your password",
    ),
    "labelPeriodic": MessageLookupByLibrary.simpleMessage("Periodic"),
    "labelPeriodicConfigure": MessageLookupByLibrary.simpleMessage(
      "Set the recurrence of your task",
    ),
    "labelQuantityLong": MessageLookupByLibrary.simpleMessage("Quantity"),
    "labelQuantityShorted": MessageLookupByLibrary.simpleMessage("Qty"),
    "labelRegisterPageBirthDate": MessageLookupByLibrary.simpleMessage(
      "Birth date",
    ),
    "labelRegisterPageTitle": MessageLookupByLibrary.simpleMessage("Register"),
    "labelRegisterWith": MessageLookupByLibrary.simpleMessage("Register with"),
    "labelSort": MessageLookupByLibrary.simpleMessage("Sort   "),
    "labelSortBy": MessageLookupByLibrary.simpleMessage("Sort by"),
    "labelSubTaskAdded": MessageLookupByLibrary.simpleMessage("Subtasks added"),
    "labelSubTaskHint": MessageLookupByLibrary.simpleMessage(
      "What is your subtask ?",
    ),
    "labelTaksLate": MessageLookupByLibrary.simpleMessage("Late"),
    "labelTaskGiveUp": MessageLookupByLibrary.simpleMessage("Give Up"),
    "labelTaskOwned": MessageLookupByLibrary.simpleMessage("Assigned Tasks"),
    "labelToBeDoneBy": MessageLookupByLibrary.simpleMessage("To be done by"),
    "labelUsername": MessageLookupByLibrary.simpleMessage("Username"),
    "labelWeek": MessageLookupByLibrary.simpleMessage("Week"),
    "labelWeekly": MessageLookupByLibrary.simpleMessage("Weekly"),
    "labelYear": MessageLookupByLibrary.simpleMessage("Year"),
    "labelYes": MessageLookupByLibrary.simpleMessage("Yes"),
    "labelYourAnswer": MessageLookupByLibrary.simpleMessage("Your answer..."),
    "labelYourCommentHere": MessageLookupByLibrary.simpleMessage(
      "Write your comment here...",
    ),
    "lebelDeleteMyCommentDescription": MessageLookupByLibrary.simpleMessage(
      "Do you want to delete your comment ?",
    ),
    "messageAddTaskDescription": MessageLookupByLibrary.simpleMessage(
      "Task description cannot be empty",
    ),
    "messageDeletePost": MessageLookupByLibrary.simpleMessage(
      "Do you really want to \n delete this anouncement ?",
    ),
    "messageEditPost": MessageLookupByLibrary.simpleMessage(
      "Do you really want to \n edit this anouncement ?",
    ),
    "messageOwnAtask": MessageLookupByLibrary.simpleMessage(
      "Do you really want to \n take on this task ?",
    ),
    "messageSubTaskError": MessageLookupByLibrary.simpleMessage(
      "Sub-task name cannot be empty",
    ),
    "minutes": m6,
    "months": m7,
    "taskPageTitle": MessageLookupByLibrary.simpleMessage(
      "Select the task that suits your availability",
    ),
    "weeks": m8,
    "years": m9,
  };
}
