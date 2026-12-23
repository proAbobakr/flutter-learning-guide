import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart' as rp;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

/// The same counter four ways. Read the four sections side by side.
class StateLabScreen extends StatelessWidget {
  const StateLabScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('State Lab')),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          const SetStateCounter(),
          ChangeNotifierProvider(
            create: (_) => CounterModel(),
            child: const ProviderCounter(),
          ),
          const RiverpodCounter(),
          BlocProvider(
            create: (_) => CounterBloc(),
            child: const BlocCounter(),
          ),
        ],
      ),
    );
  }
}

class CounterCard extends StatelessWidget {
  const CounterCard({
    super.key,
    required this.name,
    required this.android,
    required this.when,
    required this.count,
    required this.onIncrement,
  });

  final String name;
  final String android;
  final String when;
  final int count;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          spacing: 12,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(name, style: text.titleMedium),
                  Text('Android: $android', style: text.bodySmall),
                  Text('Use when: $when', style: text.bodySmall),
                ],
              ),
            ),
            Text('$count', style: text.headlineMedium),
            IconButton.filled(
              tooltip: 'Increment $name',
              icon: const Icon(Icons.add),
              onPressed: onIncrement,
            ),
          ],
        ),
      ),
    );
  }
}

// 1. setState: state lives in the widget and dies with it.
class SetStateCounter extends StatefulWidget {
  const SetStateCounter({super.key});

  @override
  State<SetStateCounter> createState() => _SetStateCounterState();
}

class _SetStateCounterState extends State<SetStateCounter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => CounterCard(
    name: 'setState',
    android: 'a field in a View',
    when: 'state belongs to one widget',
    count: _count,
    onIncrement: () => setState(() => _count++),
  );
}

// 2. Provider: a ChangeNotifier exposed through the widget tree.
class CounterModel extends ChangeNotifier {
  int count = 0;

  void increment() {
    count++;
    notifyListeners();
  }
}

class ProviderCounter extends StatelessWidget {
  const ProviderCounter({super.key});

  @override
  Widget build(BuildContext context) {
    final model = context.watch<CounterModel>();
    return CounterCard(
      name: 'Provider',
      android: 'ViewModel with LiveData',
      when: 'small apps, gentle start',
      count: model.count,
      onIncrement: model.increment,
    );
  }
}

// 3. Riverpod: a global declaration, state held by ProviderScope.
class CounterNotifier extends rp.Notifier<int> {
  @override
  int build() => 0;

  void increment() => state++;
}

final counterProvider = rp.NotifierProvider<CounterNotifier, int>(
  CounterNotifier.new,
);

class RiverpodCounter extends rp.ConsumerWidget {
  const RiverpodCounter({super.key});

  @override
  Widget build(BuildContext context, rp.WidgetRef ref) => CounterCard(
    name: 'Riverpod',
    android: 'ViewModel with Hilt and StateFlow',
    when: 'you want DI, async state and easy tests',
    count: ref.watch(counterProvider),
    onIncrement: () => ref.read(counterProvider.notifier).increment(),
  );
}

// 4. BLoC: events in, states out.
sealed class CounterEvent {}

final class Incremented extends CounterEvent {}

class CounterBloc extends Bloc<CounterEvent, int> {
  CounterBloc() : super(0) {
    on<Incremented>((event, emit) => emit(state + 1));
  }
}

class BlocCounter extends StatelessWidget {
  const BlocCounter({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<CounterBloc, int>(
    builder: (context, count) => CounterCard(
      name: 'BLoC',
      android: 'MVI with intents and StateFlow',
      when: 'large teams wanting strict, traceable flows',
      count: count,
      onIncrement: () => context.read<CounterBloc>().add(Incremented()),
    ),
  );
}
