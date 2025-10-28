import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:todos_repository/todos_repository.dart';

part 'stats_event.dart';
part 'stats_state.dart';

class StatsBloc extends Bloc<StatsEvent, StatsState> {
  StatsBloc({
    required this.todosRepository,
  }) : super(const StatsState()) {
    on<StatsSubscriptionRequested>(onSubscriptionRequested);
  }

  final TodosRepository todosRepository;

  Future<void> onSubscriptionRequested(
    StatsSubscriptionRequested event,
    Emitter<StatsState> emit,
  ) async {
    emit(state.copyWith(status: StatsStatus.loading));

    await emit.forEach<List<Todo>>(
      todosRepository.getTodos(),
      onData: (todos) => state.copyWith(
        status: StatsStatus.success,
        completedTodos: todos.where((todo) => todo.isCompleted).length,
        activeTodos: todos
            .where((todo) => !todo.isCompleted)
            .length,
      ),
      onError: (error, stackTrace) => state.copyWith(
        status: StatsStatus.failure,
      ),
    );
  }
}
