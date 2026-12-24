import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../data/models/models.dart';
import '../mounjaro/mounjaro_log_page.dart';
import 'widgets/intake_gauges.dart';
import 'widgets/mounjaro_timer_card.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with WidgetsBindingObserver {
  Future<_HomeData>? _future;
  int _tick = -1;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) _reload();
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      _reload();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final tick = context.dependOnInheritedWidgetOfExactType<AppScope>()!.refreshTick;
    if (_tick != tick) {
      _tick = tick;
      _future = _load();
    }
  }

  Future<_HomeData> _load() async {
    final services = AppScope.of(context);
    return _HomeData(
      intake: await services.intake.today(),
      goals: await services.goals.get(),
      timer: await services.mounjaroTimer.current(),
    );
  }

  Future<void> _reload() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('오늘')),
      body: FutureBuilder<_HomeData>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final data = snapshot.data!;
          return RefreshIndicator(
            onRefresh: _reload,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '오늘 섭취',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 12),
                IntakeGauges(intake: data.intake, goals: data.goals),
                const SizedBox(height: 8),
                MounjaroTimerCard(
                  state: data.timer,
                  onOpenLog: () async {
                    final refresh = AppScope.refreshOf(context);
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MounjaroLogPage(),
                      ),
                    );
                    if (!mounted) return;
                    refresh();
                    await _reload();
                  },
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _HomeData {
  _HomeData({
    required this.intake,
    required this.goals,
    required this.timer,
  });

  final DailyIntake intake;
  final NutritionGoals goals;
  final MounjaroTimerState timer;
}
