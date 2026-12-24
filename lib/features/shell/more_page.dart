import 'package:material_ui/material_ui.dart';

import '../condition/condition_page.dart';
import '../condition/supplement_check_page.dart';
import '../mounjaro/mounjaro_log_page.dart';
import '../settings/settings_page.dart';

class MorePage extends StatelessWidget {
  const MorePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('더보기')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.medication_outlined),
            title: const Text('마운자로 기록'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const MounjaroLogPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('컨디션'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const ConditionPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.check_box_outlined),
            title: const Text('영양제 체크'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SupplementCheckPage()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.settings_outlined),
            title: const Text('설정'),
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SettingsPage()),
              );
            },
          ),
        ],
      ),
    );
  }
}
