import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../../core/di/injection.dart';
import '../../../../domain/entities/member_contact_field.dart';
import '../../../providers/member_settings_provider.dart';
import '../../daily_challenge/adaptive/challenge_breakpoints.dart';
import 'member_contact_change_sheet.dart';

/// Opens the sheet that changes the member's email or phone with a code.
Future<void> openMemberContactChange(
  BuildContext context,
  MemberContactField field,
) {
  final provider = sl<MemberSettingsProvider>()..clearActionError();
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: ChallengeBreakpoints.readable),
    builder: (_) => ChangeNotifierProvider.value(
      value: provider,
      child: MemberContactChangeSheet(field: field),
    ),
  );
}
