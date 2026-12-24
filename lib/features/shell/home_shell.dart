import 'package:material_ui/material_ui.dart';

import '../../app_services.dart';
import '../eye_body/eye_body_list_page.dart';
import '../home/home_page.dart';
import '../inbody/inbody_list_page.dart';
import '../meals/meal_list_page.dart';
import 'more_page.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = const [
      HomePage(),
      MealListPage(),
      InbodyListPage(),
      EyeBodyListPage(),
      MorePage(),
    ];
    return Scaffold(
      body: IndexedStack(index: _index, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) {
          setState(() => _index = value);
          if (value == 0) {
            AppScope.refreshOf(context)();
          }
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), label: '홈'),
          NavigationDestination(icon: Icon(Icons.restaurant_outlined), label: '식단'),
          NavigationDestination(icon: Icon(Icons.monitor_weight_outlined), label: '인바디'),
          NavigationDestination(icon: Icon(Icons.photo_outlined), label: '눈바디'),
          NavigationDestination(icon: Icon(Icons.more_horiz), label: '더보기'),
        ],
      ),
    );
  }
}
