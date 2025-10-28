import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:javerage_todos/features/todos_overview/models/models.dart';
import 'package:todos_repository/todos_repository.dart';

part 'todos_overview_event.dart';
part 'todos_overview_state.dart';

class TodosOverviewBloc extends Bloc<TodosOverviewEvent, TodosOverviewState> {
  TodosOverviewBloc({
    required this.todosRepository,
  }) : super(const TodosOverviewState()) {
    on<TodosOverviewSubscriptionRequested>(onSubscriptionRequested);
    on<TodosOverviewTodoCompletionToggled>(onTodoCompletionToggled);
    on<TodosOverviewTodoDeleted>(onTodoDeleted);
    on<TodosOverviewUndoDeletionRequested>(onUndoDeletionRequested);
    on<TodosOverviewFilterChanged>(onFilterChanged);
    on<TodosOverviewToggleAllRequested>(onToggleAllRequested);
    on<TodosOverviewClearCompletedRequested>(onClearCompletedRequested);
  }

  final TodosRepository todosRepository;

  Future<void> onSubscriptionRequested(
    TodosOverviewSubscriptionRequested event,
    Emitter<TodosOverviewState> emit,
  ) async {
    emit(state.copyWith(status: () => TodosOverviewStatus.loading));

    await emit.forEach<List<Todo>>(
      todosRepository.getTodos(),
      onData: (todos) => state.copyWith(
        status: () => TodosOverviewStatus.success,
        todos: () => todos,
      ),
      onError: (error, stackTrace) => state.copyWith(
        status: () => TodosOverviewStatus.failure,
      ),
    );
  }

  Future<void> onTodoCompletionToggled(
    TodosOverviewTodoCompletionToggled event,
    Emitter<TodosOverviewState> emit,
  ) async {
    final newTodo = event.todo.copyWith(isCompleted: event.isCompleted);
    await todosRepository.saveTodo(newTodo);
  }

  Future<void> onTodoDeleted(
    TodosOverviewTodoDeleted event,
    Emitter<TodosOverviewState> emit,
  ) async {
    emit(state.copyWith(lastDeletedTodo: () => event.todo));
    await todosRepository.deleteTodo(event.todo.id);
  }

  Future<void> onUndoDeletionRequested(
    TodosOverviewUndoDeletionRequested event,
    Emitter<TodosOverviewState> emit,
  ) async {
    assert(
      state.lastDeletedTodo != null,
      'Last deleted todo can not be null.',
    );

    final todo = state.lastDeletedTodo!;
    emit(state.copyWith(lastDeletedTodo: () => null));
    await todosRepository.saveTodo(todo);
  }

  void onFilterChanged(
    TodosOverviewFilterChanged event,
    Emitter<TodosOverviewState> emit,
  ) {
    emit(state.copyWith(filter: () => event.filter));
  }

  Future<void> onToggleAllRequested(
    TodosOverviewToggleAllRequested event,
    Emitter<TodosOverviewState> emit,
  ) async {
    final areAllCompleted = state.todos.every((todo) => todo.isCompleted);
    await todosRepository.completeAll(isCompleted: !areAllCompleted);
  }

  Future<void> onClearCompletedRequested(
    TodosOverviewClearCompletedRequested event,
    Emitter<TodosOverviewState> emit,
  ) async {
    await todosRepository.clearCompleted();
  }
}
