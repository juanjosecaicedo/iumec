import 'package:cached_network_image/cached_network_image.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:provider/provider.dart';
import '../../../core/di/injection.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import '../../providers/events_provider.dart';
import '../../widgets/events/floating_date_badge.dart';
import '../../widgets/events/inscription_bottom_sheet.dart';

import '../../../core/l10n/app_strings.dart';
class EventDetailScreen extends StatefulWidget {
  final PublicEvent event;
  final EventsProvider? provider;

  const EventDetailScreen({super.key, required this.event, this.provider});

  @override
  State<EventDetailScreen> createState() => _EventDetailScreenState();
}

class _EventDetailScreenState extends State<EventDetailScreen> {
  bool _isDescriptionExpanded = false;

  @override
  Widget build(BuildContext context) {
    final event = widget.event;
    final margin = LuminaFaithDesignSystem.getPageMargin(context);

    final content = Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 280.0,
            pinned: true,
            backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
            leadingWidth: (event.imageUrl != null && event.imageUrl!.isNotEmpty)
                ? 104.0
                : 56.0,
            leading: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                    child: IconButton(
                      icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).colorScheme.onSurface,
                        size: 20,
                      ),
                      onPressed: () => Navigator.pop(context),
                      tooltip: context.tr('Regresar'),
                    ),
                  ),
                  if (event.imageUrl != null && event.imageUrl!.isNotEmpty) ...[
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                      child: IconButton(
                        icon: Icon(
                          LucideIcons.expand,
                          color: Theme.of(context).colorScheme.onSurface,
                          size: 20,
                        ),
                        onPressed: () => _showFullImageDialog(
                          context,
                          event.imageUrl!,
                          event.title,
                        ),
                        tooltip: context.tr('Ver detalle de la imagen'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  event.imageUrl != null && event.imageUrl!.isNotEmpty
                      ? GestureDetector(
                          onTap: () => _showFullImageDialog(
                            context,
                            event.imageUrl!,
                            event.title,
                          ),
                          child: CachedNetworkImage(
                            imageUrl: event.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Theme.of(context).colorScheme.surfaceContainer,
                              child: const Center(
                                child: CircularProgressIndicator(),
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                                _buildPlaceholderHeader(),
                          ),
                        )
                      : _buildPlaceholderHeader(),

                  // Soft Gradient Overlay
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.black.withValues(alpha: 0.3),
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.5),
                        ],
                      ),
                    ),
                  ),

                  // Floating Date Badge (Top Right)
                  Positioned(
                    top: 48,
                    right: 20,
                    child: FloatingDateBadge(
                      month: event.shortMonth,
                      day: event.dayNumber,
                      size: 52.0,
                    ),
                  ),

                  // Category & Modality Badges (Bottom Left)
                  Positioned(
                    bottom: 20,
                    left: 20,
                    right: 20,
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: LuminaFaithDesignSystem.primary,
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusFull,
                            ),
                          ),
                          child: Text(
                            event.modalityLabel.toUpperCase(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                        if (event.category != null) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.85),
                              borderRadius: BorderRadius.circular(
                                LuminaFaithDesignSystem.radiusFull,
                              ),
                            ),
                            child: Text(
                              event.category!,
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.onSurface,
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Main Detail Body Content
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: margin, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title & Price Row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              event.title,
                              style: Theme.of(context).textTheme.headlineLarge!
                                  .copyWith(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(
                                  Icons.location_on,
                                  size: 16,
                                  color: LuminaFaithDesignSystem.primary,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    event.location ?? event.churchName,
                                    style: Theme.of(context).textTheme.bodySmall!
                                        .copyWith(
                                          color:
                                              Theme.of(context).colorScheme.onSurfaceVariant,
                                          fontWeight: FontWeight.w500,
                                        ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: LuminaFaithDesignSystem.adaptiveTintedBg(
                            context,
                            event.isPaid
                                ? LuminaFaithDesignSystem.primaryContainer
                                : const Color(0xFF2E7D32),
                            lightBg: event.isPaid
                                ? LuminaFaithDesignSystem.primaryContainer
                                      .withValues(alpha: 0.15)
                                : const Color(0xFFE8F5E9),
                          ),
                          borderRadius: BorderRadius.circular(
                            LuminaFaithDesignSystem.radiusFull,
                          ),
                          border: Border.all(
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        child: Text(
                          event.formattedPrice,
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  // Attendees Avatar Row + Capacity Progress Bar
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(
                        LuminaFaithDesignSystem.radiusLg,
                      ),
                      border: Border.all(
                        color: Theme.of(context).colorScheme.outlineVariant,
                      ),
                    ),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            _buildAvatarStack(),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                '${event.registeredCount} personas inscritas',
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.onSurface,
                                ),
                              ),
                            ),
                            if (event.availableSpots != null)
                              Text(
                                '${event.availableSpots} cupos libres',
                                style: Theme.of(context).textTheme.bodySmall!.copyWith(
                                  color: LuminaFaithDesignSystem.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                          ],
                        ),
                        if (event.maxCapacity != null &&
                            event.maxCapacity! > 0) ...[
                          const SizedBox(height: 12),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: event.capacityPercentage,
                              minHeight: 8,
                              backgroundColor:
                                  Theme.of(context).colorScheme.surfaceContainerHigh,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                event.isFull
                                    ? LuminaFaithDesignSystem.error
                                    : LuminaFaithDesignSystem.primary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Information Grid Cards (Fecha, Hora, Audiencia, Meeting Link)
                  _buildInfoCards(event),

                  const SizedBox(height: 24),

                  // Description Section
                  if (event.description != null &&
                      event.description!.isNotEmpty) ...[
                    Text(
                      context.tr('Descripción'),
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildDescription(event.description!),
                    const SizedBox(height: 32),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),

      // Fixed Bottom Navigation Bar (Matching Reference Screen 1)
      bottomNavigationBar: _buildBottomActionBar(context, event),
    );

    if (widget.provider != null) {
      return ChangeNotifierProvider.value(
        value: widget.provider!,
        child: content,
      );
    }

    return ChangeNotifierProvider(
      create: (_) => sl<EventsProvider>(),
      child: content,
    );
  }

  Widget _buildPlaceholderHeader() {
    return Container(
      color: LuminaFaithDesignSystem.primary.withValues(alpha: 0.2),
      alignment: Alignment.center,
      child: const Icon(
        Icons.event_available_outlined,
        size: 72,
        color: LuminaFaithDesignSystem.primary,
      ),
    );
  }

  Widget _buildAvatarStack() {
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFFFF6584),
      const Color(0xFF38EF7D),
      const Color(0xFFFFB900),
    ];
    return SizedBox(
      width: 72,
      height: 28,
      child: Stack(
        children: List.generate(4, (i) {
          return Positioned(
            left: i * 16.0,
            child: Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors[i % colors.length],
                border: Border.all(color: Colors.white, width: 2),
              ),
              child: const Icon(Icons.person, size: 14, color: Colors.white),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildInfoCards(PublicEvent event) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _infoTile(
                icon: Icons.calendar_today_outlined,
                title: context.tr('Fecha'),
                subtitle: event.formattedStartDate,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _infoTile(
                icon: Icons.access_time_outlined,
                title: context.tr('Hora'),
                subtitle: event.formattedTime,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _infoTile(
                icon: Icons.groups_outlined,
                title: context.tr('Audiencia'),
                subtitle: event.targetAudience.toUpperCase(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _infoTile(
                icon: Icons.church_outlined,
                title: context.tr('Organizador'),
                subtitle: event.churchName,
              ),
            ),
          ],
        ),

        // Virtual Meeting Link Button if applicable
        if (event.meetingLink != null && event.meetingLink!.isNotEmpty) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => openExternalUrl(event.meetingLink!),
              icon: const Icon(Icons.videocam_outlined),
              label: Text(context.tr('Abrir Enlace de Reunión (Zoom / Teams)')),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusDefault,
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _infoTile({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(
          LuminaFaithDesignSystem.radiusDefault,
        ),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: LuminaFaithDesignSystem.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDescription(String descriptionText) {
    final containsHtml =
        descriptionText.contains('<') && descriptionText.contains('>');

    final plainText = containsHtml
        ? descriptionText
              .replaceAll(RegExp(r'<[^>]*>'), ' ')
              .replaceAll(RegExp(r'\s+'), ' ')
              .trim()
        : descriptionText.trim();

    return LayoutBuilder(
      builder: (context, constraints) {
        final span = TextSpan(
          text: plainText,
          style: Theme.of(context).textTheme.bodyMedium!,
        );
        final tp = TextPainter(
          text: span,
          maxLines: 4,
          textDirection: TextDirection.ltr,
        );
        tp.layout(maxWidth: constraints.maxWidth);
        final exceedsMaxLines = tp.didExceedMaxLines;

        Widget body;
        if (containsHtml) {
          body = Html(
            data: descriptionText,
            style: {
              "body": Style(
                fontSize: FontSize(14.0),
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontFamily: 'Inter',
                maxLines: _isDescriptionExpanded ? null : 4,
                textOverflow: _isDescriptionExpanded
                    ? null
                    : TextOverflow.ellipsis,
              ),
            },
          );
        } else {
          body = Text(
            descriptionText,
            style: Theme.of(context).textTheme.bodyMedium!,
            maxLines: _isDescriptionExpanded ? null : 4,
            overflow: _isDescriptionExpanded
                ? TextOverflow.visible
                : TextOverflow.ellipsis,
          );
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            body,
            if (exceedsMaxLines)
              GestureDetector(
                onTap: () => setState(
                  () => _isDescriptionExpanded = !_isDescriptionExpanded,
                ),
                child: Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Text(
                    _isDescriptionExpanded ? 'Mostrar menos' : 'Leer más...',
                    style: const TextStyle(
                      color: LuminaFaithDesignSystem.primary,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildBottomActionBar(BuildContext context, PublicEvent event) {
    if (!event.requiresRegistration) {
      return Container(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        padding: const EdgeInsets.all(16),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: LuminaFaithDesignSystem.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusDefault,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, color: LuminaFaithDesignSystem.primary),
              SizedBox(width: 8),
              Text(
                context.tr('Este evento no requiere inscripción previa.'),
                style: TextStyle(
                  color: LuminaFaithDesignSystem.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        14,
        20,
        14 + MediaQuery.of(context).padding.bottom,
      ),
      child: Row(
        children: [
          // Price Display on Left
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.tr('Precio Total'),
                  style: Theme.of(context).textTheme.bodySmall!.copyWith(
                    fontSize: 11,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  event.isPaid ? '${event.formattedPrice} / Persona' : 'Gratis',
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          // Primary Dynamic Action Button (Right Side Pill)
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: !event.isRegistrationOpen
                  ? null
                  : () => InscriptionBottomSheet.show(
                      context,
                      event,
                      provider: widget.provider,
                    ),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 50),
                backgroundColor: event.isFull
                    ? LuminaFaithDesignSystem.warning
                    : (event.isPaid
                          ? LuminaFaithDesignSystem.primaryContainer
                          : const Color(0xFF2E7D32)),
                foregroundColor: event.isFull || !event.isPaid
                    ? Colors.white
                    : const Color(0xFF082100),
                padding: const EdgeInsets.symmetric(horizontal: 28),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(
                    LuminaFaithDesignSystem.radiusFull,
                  ),
                ),
                elevation: 4,
              ),
              child: Text(
                !event.isRegistrationOpen
                    ? 'Inscripciones cerradas'
                    : (event.isFull
                          ? 'Unirme a Lista de Espera'
                          : (event.isPaid
                                ? 'Inscribirme'
                                : 'Inscribirme Gratis')),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullImageDialog(
    BuildContext context,
    String imageUrl,
    String title,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog.fullscreen(
        backgroundColor: Colors.black,
        child: Stack(
          children: [
            Center(
              child: InteractiveViewer(
                minScale: 0.5,
                maxScale: 4.0,
                child: CachedNetworkImage(
                  imageUrl: imageUrl,
                  fit: BoxFit.contain,
                  placeholder: (context, url) => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  errorWidget: (context, url, error) => Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.broken_image, color: Colors.white54, size: 64),
                      SizedBox(height: 12),
                      Text(
                        context.tr('No se pudo cargar la imagen'),
                        style: TextStyle(color: Colors.white70),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.of(dialogContext).pop(),
                        tooltip: context.tr('Cerrar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
