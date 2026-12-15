import 'package:material_ui/material_ui.dart';
import '../../../core/di/injection.dart';
import '../../../domain/entities/member_profile.dart';
import '../../providers/member_birthday_provider.dart';
import 'birthday_celebration_screen.dart';
import 'home_birthday_card.dart';

/// On the identified member's birthday: the full-screen celebration the first
/// time they open the app that day, then the card at the top of the home.
class HomeBirthdaySection extends StatefulWidget {
  final MemberProfile profile;
  final VoidCallback onOpenCommunity;

  const HomeBirthdaySection({super.key, required this.profile, required this.onOpenCommunity});

  @override
  State<HomeBirthdaySection> createState() => _HomeBirthdaySectionState();
}

class _HomeBirthdaySectionState extends State<HomeBirthdaySection> {
  final _birthday = sl<MemberBirthdayProvider>();

  @override
  void initState() {
    super.initState();
    _check();
  }

  Future<void> _check() async {
    await _birthday.check(widget.profile.id);
    if (!mounted || !_birthday.shouldCelebrate) return;
    await _birthday.markCelebrated();
    if (!mounted) return;
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => BirthdayCelebrationScreen(
        firstName: widget.profile.firstName,
        churchName: widget.profile.churchName,
      ),
    ));
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _birthday,
      builder: (context, _) {
        if (!_birthday.showCard) return const SizedBox.shrink();
        return Padding(
          padding: const EdgeInsets.only(top: 12),
          child: HomeBirthdayCard(
            firstName: widget.profile.firstName,
            churchName: widget.profile.churchName,
            onDismiss: _birthday.dismissCard,
            onOpenCommunity: widget.onOpenCommunity,
          ),
        );
      },
    );
  }
}
