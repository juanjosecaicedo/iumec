import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../providers/daily_challenge_competition_provider.dart';
import '../../providers/friend_challenge_provider.dart';
import '../../providers/daily_challenge_extras_provider.dart';
import '../../providers/daily_challenge_game_details_provider.dart';
import '../../providers/daily_challenge_game_provider.dart';
import '../../providers/daily_challenge_provider.dart';

/// Gives a daily challenge screen access to the module's providers.
Widget withDailyChallengeProviders(Widget child) => MultiProvider(
      providers: [
        ChangeNotifierProvider<DailyChallengeProvider>.value(
          value: sl<DailyChallengeProvider>(),
        ),
        ChangeNotifierProvider<DailyChallengeExtrasProvider>.value(
          value: sl<DailyChallengeExtrasProvider>(),
        ),
        ChangeNotifierProvider<DailyChallengeGameProvider>.value(
          value: sl<DailyChallengeGameProvider>(),
        ),
        ChangeNotifierProvider<DailyChallengeGameDetailsProvider>.value(
          value: sl<DailyChallengeGameDetailsProvider>(),
        ),
        ChangeNotifierProvider<DailyChallengeCompetitionProvider>.value(
          value: sl<DailyChallengeCompetitionProvider>(),
        ),
        ChangeNotifierProvider<FriendChallengeProvider>.value(
          value: sl<FriendChallengeProvider>(),
        ),
      ],
      child: child,
    );

MaterialPageRoute<T> dailyChallengeRoute<T>(Widget screen) =>
    MaterialPageRoute<T>(builder: (_) => withDailyChallengeProviders(screen));

Future<T?> pushDailyChallenge<T>(BuildContext context, Widget screen) =>
    Navigator.of(context).push<T>(dailyChallengeRoute<T>(screen));

Future<void> replaceDailyChallenge(BuildContext context, Widget screen) =>
    Navigator.of(context).pushReplacement(dailyChallengeRoute(screen));
