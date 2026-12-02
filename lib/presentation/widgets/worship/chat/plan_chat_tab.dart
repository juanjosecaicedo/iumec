import 'package:material_ui/material_ui.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/l10n/app_strings.dart';
import '../../../../domain/entities/worship_chat_conversation.dart';
import '../../../../domain/usecases/open_worship_chat_subject_usecase.dart';
import '../../../providers/worship_conversation_provider.dart';
import '../../prayer_requests/prayer_empty_error_view.dart';
import 'plan_chat_meta_header.dart';
import 'worship_conversation_view.dart';

/// The chat of one plan, embedded in the plan's detail screen.
class PlanChatTab extends StatefulWidget {
  final int planId;
  final String title;
  final Future<WorshipChatConversation> Function(int planId)? opener;
  final WorshipConversationProvider Function()? providerBuilder;

  const PlanChatTab({
    super.key,
    required this.planId,
    required this.title,
    this.opener,
    this.providerBuilder,
  });

  @override
  State<PlanChatTab> createState() => _PlanChatTabState();
}

class _PlanChatTabState extends State<PlanChatTab> {
  late final _provider = widget.providerBuilder?.call();
  int? _conversationId;
  WorshipChatSubjectMeta? _meta;
  bool _noAccess = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => mounted ? _open() : null);
  }

  Future<void> _open() async {
    _error = null;
    _noAccess = false;
    setState(() {});
    try {
      final open = widget.opener ?? _defaultOpen;
      final chat = await open(widget.planId);
      if (!mounted) return;
      _conversationId = chat.id;
      _meta = chat.subject?.meta;
      setState(() {});
    } on NotFoundFailure {
      if (mounted) setState(() => _noAccess = true);
    } on Failure catch (f) {
      if (mounted) setState(() => _error = f.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo abrir el chat.');
    }
  }

  Future<WorshipChatConversation> _defaultOpen(int id) =>
      sl<OpenWorshipChatSubjectUseCase>()('worship_plan', id);

  @override
  Widget build(BuildContext context) {
    if (_noAccess) {
      return PrayerEmptyOrErrorView(
        icon: Icons.lock_outline,
        title: context.tr('No tienes acceso al chat de este servicio'),
        subtitle: widget.title,
      );
    }
    if (_error != null) {
      return PrayerEmptyOrErrorView(
        icon: Icons.error_outline,
        title: context.tr('No se pudo abrir el chat'),
        subtitle: context.tr(_error!),
        actionLabel: 'Reintentar',
        onAction: _open,
      );
    }
    final id = _conversationId;
    if (id == null) return const Center(child: CircularProgressIndicator());
    return Column(
      children: [
        if (_meta case final meta?) PlanChatMetaHeader(meta),
        Expanded(
          child: WorshipConversationView(conversationId: id, provider: _provider),
        ),
      ],
    );
  }
}
