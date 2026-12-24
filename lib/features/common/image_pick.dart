import 'package:material_ui/material_ui.dart';
import 'package:image_picker/image_picker.dart';

Future<String?> pickImagePath(BuildContext context) async {
  final source = await showModalBottomSheet<ImageSource>(
    context: context,
    builder: (context) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('촬영'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('갤러리에서 선택'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      );
    },
  );
  if (source == null) return null;
  final picker = ImagePicker();
  final file = await picker.pickImage(source: source, imageQuality: 85);
  return file?.path;
}

Future<DateTime?> pickDateTime(BuildContext context, DateTime initial) async {
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final firstDate = DateTime(2020);
  var initialDate = DateTime(initial.year, initial.month, initial.day);
  if (initialDate.isBefore(firstDate)) initialDate = firstDate;
  // 새로 고르는 날짜는 오늘까지, 이미 저장된 미래 날짜는 그대로 둔다.
  final lastDate = initialDate.isAfter(today) ? initialDate : today;
  final date = await showDatePicker(
    context: context,
    initialDate: initialDate,
    firstDate: firstDate,
    lastDate: lastDate,
  );
  if (date == null || !context.mounted) return null;
  final time = await showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(initial),
  );
  if (time == null) {
    return DateTime(date.year, date.month, date.day, initial.hour, initial.minute);
  }
  return DateTime(date.year, date.month, date.day, time.hour, time.minute);
}
