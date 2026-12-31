// ignore_for_file: document_ignores

import 'package:log_custom_printer/log_custom_printer.dart';

import 'main.dart';

/// Group 1 Person
class Group1Person with LoggerClassMixin {
  /// Constructor
  new({required this.person});

  /// Person
  final Person person;

  /// Group Name
  @override
  String get groupName => 'Group 1';

  /// Say Hello
  void sayHello() {
    logWarning('Group 1: $person is not a valid person');
  }
}

/// Group 2 Person
class Group2Person with LoggerClassMixin {
  /// Constructor
  new({required this.person});

  /// Person
  final Person person;

  /// Group Name
  @override
  String get groupName => 'Group 2';

  /// Say Hello
  void sayHello() {
    logWarning('Group 2: $person is not a valid person');
  }
}
