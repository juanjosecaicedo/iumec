import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../providers/worship_unavailability_provider.dart';
import '../../../screens/worship/worship_unavailability_screen.dart';

/// Opens "Fechas no disponibles", marking the services I already have.
Future<void> openUnavailability(
  BuildContext context,
  List<DateTime> serviceDates,
) => Navigator.push(
  context,
  MaterialPageRoute(
    builder: (_) => ChangeNotifierProvider.value(
      value: sl<WorshipUnavailabilityProvider>(),
      child: WorshipUnavailabilityScreen(serviceDates: serviceDates),
    ),
  ),
);
