import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:flutter/widgets.dart';
import 'package:javerage_todos/core/app/app_bloc_observer.dart';
import 'package:javerage_todos/core/app/view/app.dart';
import 'package:todos_repository/todos_repository.dart';

Future<void> bootstrap({required TodosRepository todosRepository}) async {
  FlutterError.onError = (details) {
    log(details.exceptionAsString(), stackTrace: details.stack);
  };

  Bloc.observer = const AppBlocObserver();

  runApp(App(todosRepository: todosRepository));
}