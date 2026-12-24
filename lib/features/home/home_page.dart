import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/date_time.dart';
import '../../data/models/models.dart';
import '../common/form_utils.dart';
import '../common/ui_kit.dart';
import '../meals/meal_capture_page.dart';
import '../meals/meal_edit_page.dart';
import '../mounjaro/mounjaro_log_page.dart';
import '../settings/settings_page.dart';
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
    final meals = await services.meals.listRecent();
    final todayKey = AppDateTime.todayKey();
    return _HomeData(
      intake: await services.intake.today(),
      goals: await services.goals.get(),
      timer: await services.mounjaroTimer.current(),
      todayMeals: meals
          .where((meal) => AppDateTime.formatDate(meal.eatenAt) == todayKey)
          .toList(),
    );
  }

  Future<void> _reload() async {
    setState(() {
      _future = _load();
    });
    await _future;
  }

  Future<void> _openCapture() async {
    final refresh = AppScope.refreshOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const MealCapturePage()),
    );
    if (!mounted) return;
    refresh();
    await _reload();
  }

  Future<void> _openManual() async {
    final refresh = AppScope.refreshOf(context);
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => const MealEditPage(source: 'manual'),
      ),
    );
    if (!mounted) return;
    refresh();
    await _reload();
  }

  @override
  Widget build(BuildContext context) {
    AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<_HomeData>(
          future: _future,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snapshot.data!;
            return RefreshIndicator(
              color: AppColors.peach,
              onRefresh: _reload,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                children: [
                  PageIntro(
                    title: '마운이',
                    subtitle: AppDateTime.todayKey(),
                    trailing: IconButton(
                      tooltip: '목표 변경',
                      onPressed: () async {
                        final refresh = AppScope.refreshOf(context);
                        await Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const SettingsPage(),
                          ),
                        );
                        if (!mounted) return;
                        refresh();
                        await _reload();
                      },
                      icon: const Icon(Icons.tune_rounded),
                    ),
                  ),
                  IntakeGauges(intake: data.intake, goals: data.goals),
                  const SizedBox(height: 14),
                  const SectionLabel('식단 기록'),
                  Row(
                    children: [
                      Expanded(
                        child: _ActionChip(
                          icon: Icons.photo_camera_outlined,
                          label: '사진·캡처',
                          onTap: _openCapture,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _ActionChip(
                          icon: Icons.edit_outlined,
                          label: '직접 입력',
                          color: AppColors.mintSoft,
                          iconColor: AppColors.mint,
                          onTap: _openManual,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SectionLabel('오늘 먹은 것'),
                  if (data.todayMeals.isEmpty)
                    const SoftCard(
                      child: Text(
                        '아직 식단 기록이 없습니다.',
                        style: TextStyle(
                          color: AppColors.muted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    )
                  else
                    ...data.todayMeals.map((meal) {
                      final names =
                          meal.items.map((item) => item.menuName).join(', ');
                      final kcal = meal.items.fold<double>(
                        0,
                        (sum, item) => sum + (item.kcal ?? 0),
                      );
                      return RecordTile(
                        title: names.isEmpty ? '메뉴 없음' : names,
                        subtitle:
                            '${AppDateTime.formatDateTime(meal.eatenAt)} · ${formatNumber(kcal)} kcal',
                        leading: const IconBlob(icon: Icons.restaurant_outlined),
                        onTap: () async {
                          final refresh = AppScope.refreshOf(context);
                          await Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => MealEditPage(mealId: meal.id),
                            ),
                          );
                          if (!mounted) return;
                          refresh();
                          await _reload();
                        },
                      );
                    }),
                  const SizedBox(height: 8),
                  const SectionLabel('마운자로'),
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
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  const _ActionChip({
    required this.icon,
    required this.label,
    required this.onTap,
    this.color = AppColors.peachSoft,
    this.iconColor = AppColors.peach,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color color;
  final Color iconColor;

  @override
  Widget build(BuildContext context) {
    return SoftCard(
      onTap: onTap,
      color: color,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      child: Column(
        children: [
          Icon(icon, color: iconColor),
          const SizedBox(height: 8),
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _HomeData {
  _HomeData({
    required this.intake,
    required this.goals,
    required this.timer,
    required this.todayMeals,
  });

  final DailyIntake intake;
  final NutritionGoals goals;
  final MounjaroTimerState timer;
  final List<Meal> todayMeals;
}
