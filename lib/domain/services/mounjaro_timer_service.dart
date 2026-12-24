import '../../core/constants/mounjaro_display.dart';
import '../../data/models/models.dart';
import '../../data/repositories/mounjaro_repository.dart';

class MounjaroTimerService {
  MounjaroTimerService(this._doses);

  final MounjaroRepository _doses;

  Future<MounjaroTimerState> current([DateTime? now]) async {
    final at = now ?? DateTime.now();
    final latest = await _doses.latest(at);
    return fromDose(latest, at);
  }

  MounjaroTimerState fromDose(MounjaroDose? dose, DateTime now) {
    if (dose == null) {
      return MounjaroTimerState(hasRecord: false);
    }
    final elapsed = now.difference(dose.dosedAt);
    final hours = elapsed.inMinutes / 60.0;
    final inPeak = hours >= MounjaroDisplay.peakStartHours &&
        hours <= MounjaroDisplay.peakEndHours;
    return MounjaroTimerState(
      hasRecord: true,
      dose: dose,
      elapsed: elapsed.isNegative ? Duration.zero : elapsed,
      inPeakWindow: inPeak,
    );
  }
}
