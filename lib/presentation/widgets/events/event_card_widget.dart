import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import '../../../design_system.dart';
import '../../../domain/entities/public_event.dart';
import 'floating_date_badge.dart';

enum EventCardMode { horizontalLarge, verticalList }

class EventCardWidget extends StatelessWidget {
  final PublicEvent event;
  final VoidCallback onTap;
  final EventCardMode mode;

  const EventCardWidget({
    super.key,
    required this.event,
    required this.onTap,
    this.mode = EventCardMode.verticalList,
  });

  @override
  Widget build(BuildContext context) {
    if (mode == EventCardMode.horizontalLarge) {
      return _buildHorizontalLargeCard(context);
    }
    return _buildVerticalListCard(context);
  }

  Widget _buildHorizontalLargeCard(BuildContext context) {
    final double cardWidth = 260.0;
    return Container(
      width: cardWidth,
      margin: const EdgeInsets.only(right: 16),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(
              LuminaFaithDesignSystem.radiusXl,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.07),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
            border: Border.all(
              color: Theme.of(context).colorScheme.outlineVariant.withValues(
                alpha: 0.6,
              ),
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Event Banner Image with Floating Date & Modality Chip
              Stack(
                children: [
                  AspectRatio(
                    aspectRatio: 16 / 10,
                    child: event.imageUrl != null && event.imageUrl!.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: event.imageUrl!,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Theme.of(context).colorScheme.surfaceContainer,
                              child: const Center(
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                            errorWidget: (context, url, error) =>
                                _buildPlaceholderImage(),
                          )
                        : _buildPlaceholderImage(),
                  ),
                  // Gradient Overlay for readability
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.25),
                            Colors.transparent,
                            Colors.black.withValues(alpha: 0.35),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // Floating Date Badge (Top Right)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: FloatingDateBadge(
                      month: event.shortMonth,
                      day: event.dayNumber,
                    ),
                  ),

                  // Price Chip (Top Left)
                  Positioned(
                    top: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: event.isPaid
                            ? LuminaFaithDesignSystem.primaryContainer
                            : const Color(0xFF1B5E20),
                        borderRadius: BorderRadius.circular(
                          LuminaFaithDesignSystem.radiusFull,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            blurRadius: 6,
                          ),
                        ],
                      ),
                      child: Text(
                        event.formattedPrice,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              // Card Bottom Info Area
              Padding(
                padding: const EdgeInsets.all(14.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            event.location ?? event.churchName,
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    // Registered Attendees Avatars + Capacity Status
                    Row(
                      children: [
                        _buildAttendeeAvatarStack(event.registeredCount),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            event.isFull
                                ? '¡Aforo Lleno!'
                                : '${event.registeredCount} inscritos',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: event.isFull
                                  ? LuminaFaithDesignSystem.warning
                                  : LuminaFaithDesignSystem.primary,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVerticalListCard(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant.withValues(alpha: 0.7),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(LuminaFaithDesignSystem.radiusLg),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              // Thumbnail Image
              ClipRRect(
                borderRadius: BorderRadius.circular(
                  LuminaFaithDesignSystem.radiusMd,
                ),
                child: SizedBox(
                  width: 76,
                  height: 76,
                  child: event.imageUrl != null && event.imageUrl!.isNotEmpty
                      ? CachedNetworkImage(
                          imageUrl: event.imageUrl!,
                          fit: BoxFit.cover,
                          placeholder: (context, url) => Container(
                            color: Theme.of(context).colorScheme.surfaceContainer,
                            child: const Center(
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          ),
                          errorWidget: (context, url, error) =>
                              _buildPlaceholderImage(),
                        )
                      : _buildPlaceholderImage(),
                ),
              ),
              const SizedBox(width: 12),

              // Details Column
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: LuminaFaithDesignSystem.primary.withValues(
                              alpha: 0.1,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            event.modalityLabel.toUpperCase(),
                            style: const TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: LuminaFaithDesignSystem.primary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        if (event.category != null)
                          Text(
                            '•  ${event.category}',
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontSize: 11,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.headlineSmall!.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            event.location ?? event.churchName,
                            style: Theme.of(context).textTheme.bodySmall!.copyWith(
                              fontSize: 12,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      event.formattedPrice,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: event.isPaid
                            ? LuminaFaithDesignSystem.primary
                            : const Color(0xFF2E7D32),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 8),

              // Date Badge on the Right
              FloatingDateBadge(
                month: event.shortMonth,
                day: event.dayNumber,
                size: 44.0,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      color: LuminaFaithDesignSystem.primary.withValues(alpha: 0.12),
      alignment: Alignment.center,
      child: const Icon(
        Icons.event_outlined,
        color: LuminaFaithDesignSystem.primary,
        size: 36,
      ),
    );
  }

  Widget _buildAttendeeAvatarStack(int count) {
    final colors = [
      const Color(0xFF6C63FF),
      const Color(0xFFFF6584),
      const Color(0xFF38EF7D),
    ];
    return SizedBox(
      width: 52,
      height: 22,
      child: Stack(
        children: List.generate(3, (index) {
          return Positioned(
            left: index * 14.0,
            child: Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: colors[index % colors.length],
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(
                Icons.person,
                size: 12,
                color: Colors.white.withValues(alpha: 0.9),
              ),
            ),
          );
        }),
      ),
    );
  }
}
