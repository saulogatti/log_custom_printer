// ignore_for_file: document_ignores, avoid_print

import 'package:log_custom_printer/log_custom_printer.dart';

import 'group_person.dart';
import 'log_repository.dart';

/// Example of how to use the log_custom_printer package.
void main(List<String> arguments) {
  print(arguments);
  print('Hello world: ${plogger.logStream}!');

  /// Listen to the log stream and print the logs to the console.
  plogger.logStream.listen((log) {
    print('Log stream: ${log.message}');
  });

  /// Create a new person and say hello.
  final person = Person(name: 'John', age: 20);
  person.sayHello();

  final group1Person = Group1Person(person: person);
  group1Person.sayHello();

  final group2Person = Group2Person(person: person);
  group2Person.sayHello();

  /// Create a new person2 and say hello.
  final person2 = Person2(name: 'Jane', age: 21);
  person2.sayHello();

  /// Create a new person3 and say hello.
  final person3 = Person3(name: 'Jim', age: 22);
  person3.sayHello();
  plogger.getAllLogs().then((value) {
    for (final element in value) {
      if (element.tag != null) {
        print('tag: ${element.tag} $element');
      }
    }

    print('All logs: ${value.length}');
  });

  plogger.getGroupTypes().then((value) {
    for (final element in value.values) {
      print('Group type: ${element.name} ${element.mapLogs}');
    }
  });
}

final LoggerPersistenceService plogger = registerLogPrinter(
  LogPrinter(),
  config: const ConfigLog(enableLog: true),
  cacheRepository: LogRepository(),
);

/// Example of how to use the LoggerClassMixin to log messages.
class Person with LoggerClassMixin {
  /// The age of the person.
  new({required this.name, required this.age});

  /// The name of the person.
  final String name;

  final int age;

  /// Say hello to the person.
  void sayHello() {
    logInfo('Hello, my name is $name and I am $age years old');
  }

  @override
  String toString() {
    return 'Person: $name, $age';
  }
}

/// Example of how to use the LoggerClassMixin to log messages.
class Person2 extends Person {
  new({required super.name, required super.age});

  @override
  /// Say hello to the person.
  @override
  void sayHello() {
    logWarning('Hello, my name is $name and I am $age years old');
  }

  @override
  String toString() {
    return 'Person2: $name, $age';
  }
}

class Person3 extends Person {
  new({required super.name, required super.age});
  @override
  String get groupName => 'Group 1';
  @override
  void sayHello() {
    logDebug('Hello, my name is $name and I am $age years old');

    /// Try to throw an error and log it.
    try {
      throw Exception('Error');
    } catch (e, stackTrace) {
      logError('Error', stackTrace, object: this);
    }
  }

  @override
  String toString() {
    return 'Person3: $name, $age';
  }
}
