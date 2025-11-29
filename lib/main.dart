import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:state_beacon/state_beacon.dart';

Timer? autoIncrementTimer;

final countBeacon = Beacon.writable(0);
final doubledBeacon = Beacon.derived(() => countBeacon.value * 2);
final tripledBeacon = Beacon.derived(() => countBeacon.value * 3);

final autoIncrementBeacon = Beacon.writable(false)
  ..subscribe((value) {
    if (value) {
      autoIncrementTimer?.cancel();
      autoIncrementTimer = Timer.periodic(
        Duration(milliseconds: 500),
        (_) => countBeacon.increment(),
      );
    } else {
      autoIncrementTimer?.cancel();
      autoIncrementTimer = null;
    }
  });

void main() => runApp(LiteRefScope(child: App()));

/// The main app.
class App extends StatelessWidget {
  App({super.key});

  static const String title = 'State Beacon Bug Hunt';

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: _router,
      title: App.title,
      debugShowCheckedModeBanner: false,
    );
  }

  late final GoRouter _router = GoRouter(
    routes: <GoRoute>[
      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
      GoRoute(
        path: '/counters',
        builder: (context, state) => const CounterScreen(),
      ),
    ],
  );
}

class CounterScreen extends StatelessWidget {
  const CounterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final (count, doubled, tripled) = (
      countBeacon.watch(context),
      doubledBeacon.watch(context),
      tripledBeacon.watch(context),
    );

    final style = const TextStyle(fontSize: 50);
    return Scaffold(
      appBar: AppBar(title: const Text(App.title)),
      body: Center(
        child: Column(
          children: [
            Text('Count $count', style: style),
            Text('doubled $doubled', style: style),
            Text('tripled $tripled', style: style),
          ],
        ),
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton(
            onPressed: () => context.go('/'),
            child: Icon(Icons.arrow_back, size: 50),
          ),
          SizedBox(width: 20),
          OutlinedButton(
            onPressed: () => countBeacon.increment(),
            child: Icon(Icons.add, size: 50),
          ),
        ],
      ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final style = const TextStyle(fontSize: 35);

    final autoIncrement = autoIncrementBeacon.watch(context);
    return Scaffold(
      appBar: AppBar(title: const Text(App.title)),
      body: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text('autoincrement', style: style),
          SizedBox(width: 20),
          Switch(value: autoIncrement, onChanged: autoIncrementBeacon.set),
        ],
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          OutlinedButton(
            onPressed: () => context.go('/counters'),
            child: Text('Go', style: style),
          ),
          SizedBox(width: 20),
          OutlinedButton(
            onPressed: () => countBeacon.increment(),
            child: Icon(Icons.add, size: 50),
          ),
        ],
      ),
    );
  }
}
