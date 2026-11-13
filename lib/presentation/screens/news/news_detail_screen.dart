import 'package:material_ui/material_ui.dart';
import 'package:flutter_html/flutter_html.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../../core/utils/url_launcher_util.dart';
import '../../../design_system.dart';
import '../../../domain/entities/news.dart';
import '../../providers/news_detail_provider.dart';

import '../../../core/l10n/app_strings.dart';
class NewsDetailScreen extends StatefulWidget {
  final int newsId;
  final News? initialNews;
  final int? memberId;
  final String? documentNumber;

  const NewsDetailScreen({
    super.key,
    required this.newsId,
    this.initialNews,
    this.memberId,
    this.documentNumber,
  });

  @override
  State<NewsDetailScreen> createState() => _NewsDetailScreenState();
}

class _NewsDetailScreenState extends State<NewsDetailScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<NewsDetailProvider>().load(
        id: widget.newsId,
        memberId: widget.memberId,
        documentNumber: widget.documentNumber,
      );
    });
  }

  static String _formatFullDate(DateTime? dt) {
    if (dt == null) return '';
    try {
      return DateFormat(
        "EEEE, d 'de' MMMM 'de' yyyy • h:mm a",
        'es_CO',
      ).format(dt);
    } catch (_) {
      return '${dt.day}/${dt.month}/${dt.year}';
    }
  }

  Color _getCategoryColor(String? cat) {
    if (cat == null) return LuminaFaithDesignSystem.primary;
    final lower = cat.toLowerCase();
    if (lower.contains('anuncio')) return const Color(0xFFE65100);
    if (lower.contains('evento')) return const Color(0xFF1565C0);
    if (lower.contains('ministerio')) return const Color(0xFF6A1B9A);
    if (lower.contains('comunidad')) return const Color(0xFF00838F);
    return LuminaFaithDesignSystem.primary;
  }

  @override
  Widget build(BuildContext context) {
    final detailProvider = context.watch<NewsDetailProvider>();
    final news = detailProvider.news ?? widget.initialNews;
    final loading = detailProvider.loading && news == null;
    final error = detailProvider.error;

    if (loading) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          elevation: 0,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (error != null && news == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          elevation: 0,
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceMd),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.error_outline,
                  size: 48,
                  color: LuminaFaithDesignSystem.error,
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                Text(
                  error,
                  style: Theme.of(context).textTheme.bodyLarge!,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: LuminaFaithDesignSystem.spaceSm),
                ElevatedButton.icon(
                  onPressed: () {
                    context.read<NewsDetailProvider>().load(
                      id: widget.newsId,
                      memberId: widget.memberId,
                      documentNumber: widget.documentNumber,
                    );
                  },
                  icon: const Icon(Icons.refresh),
                  label: Text(context.tr('Reintentar')),
                ),
              ],
            ),
          ),
        ),
      );
    }

    if (news == null) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
          elevation: 0,
        ),
        body: Center(child: Text(context.tr('Noticia no encontrada.'))),
      );
    }

    final catColor = _getCategoryColor(news.category);
    final hasImage = news.imageUrl != null && news.imageUrl!.isNotEmpty;

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLowest,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text(
          context.tr('Detalle de Noticia'),
          style: Theme.of(context).textTheme.headlineSmall!.copyWith(
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hasImage)
              SizedBox(
                width: double.infinity,
                height: 240,
                child: Image.network(
                  news.imageUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildFallbackHeader(catColor),
                ),
              )
            else
              _buildFallbackHeader(catColor),
            Padding(
              padding: const EdgeInsets.all(LuminaFaithDesignSystem.spaceSm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      if (news.category != null &&
                          news.category!.isNotEmpty) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: catColor.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(
                              LuminaFaithDesignSystem.radiusFull,
                            ),
                          ),
                          child: Text(
                            news.category!,
                            style: Theme.of(context).textTheme.labelMedium!.copyWith(
                              color: catColor,
                              fontWeight: FontWeight.w700,
                              fontSize: 12,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      if (news.churchName != null &&
                          news.churchName!.isNotEmpty) ...[
                        Expanded(
                          child: Row(
                            children: [
                              Icon(
                                LucideIcons.church,
                                size: 14,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  news.churchName!,
                                  style: Theme.of(context).textTheme.bodySmall!
                                      .copyWith(
                                        color:
                                            Theme.of(context).colorScheme.onSurfaceVariant,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    news.title,
                    style: Theme.of(context).textTheme.headlineMedium!.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.onSurface,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Icon(
                        Icons.calendar_month_outlined,
                        size: 15,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          _formatFullDate(news.publishedAt ?? news.createdAt),
                          style: Theme.of(context).textTheme.bodySmall!.copyWith(
                            color: Theme.of(context).colorScheme.onSurfaceVariant,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Divider(color: Theme.of(context).colorScheme.outlineVariant),
                  const SizedBox(height: 16),
                  Html(
                    data: _normalizeHtml(news.content),
                    style: {
                      "body": Style(
                        margin: Margins.zero,
                        padding: HtmlPaddings.zero,
                        fontSize: FontSize(15.5),
                        color: Theme.of(context).colorScheme.onSurface,
                        fontFamily: 'Inter',
                        lineHeight: const LineHeight(1.6),
                      ),
                      "p": Style(
                        margin: Margins.only(bottom: 12),
                        lineHeight: const LineHeight(1.6),
                      ),
                      "span": Style(
                        fontSize: FontSize(15.5),
                        lineHeight: const LineHeight(1.6),
                      ),
                      "strong": Style(fontWeight: FontWeight.bold),
                      "b": Style(fontWeight: FontWeight.bold),
                      "em": Style(fontStyle: FontStyle.italic),
                      "i": Style(fontStyle: FontStyle.italic),
                      "h1": Style(
                        fontSize: FontSize(22),
                        fontWeight: FontWeight.bold,
                        margin: Margins.only(bottom: 12, top: 16),
                      ),
                      "h2": Style(
                        fontSize: FontSize(19),
                        fontWeight: FontWeight.bold,
                        margin: Margins.only(bottom: 10, top: 14),
                      ),
                      "h3": Style(
                        fontSize: FontSize(17),
                        fontWeight: FontWeight.bold,
                        margin: Margins.only(bottom: 8, top: 12),
                      ),
                      "ul": Style(margin: Margins.only(bottom: 12, left: 16)),
                      "ol": Style(margin: Margins.only(bottom: 12, left: 16)),
                      "li": Style(margin: Margins.only(bottom: 6)),
                      "blockquote": Style(
                        margin: Margins.symmetric(vertical: 12),
                        padding: HtmlPaddings.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
                        border: const Border(
                          left: BorderSide(
                            color: LuminaFaithDesignSystem.primary,
                            width: 4,
                          ),
                        ),
                      ),
                      "a": Style(
                        color: LuminaFaithDesignSystem.primary,
                        textDecoration: TextDecoration.underline,
                      ),
                    },
                    onLinkTap: (url, attributes, element) {
                      if (url != null) openExternalUrl(url);
                    },
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _normalizeHtml(String raw) {
    if (raw.isEmpty) return '';
    var text = raw;
    if (text.contains('&amp;lt;') || text.contains('&amp;gt;')) {
      text = text.replaceAll('&amp;', '&');
    }
    return text
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&quot;', '"')
        .replaceAll('&#39;', "'")
        .replaceAll('&amp;', '&')
        .replaceAll('&nbsp;', ' ');
  }

  Widget _buildFallbackHeader(Color accentColor) {
    return Container(
      height: 140,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            accentColor.withValues(alpha: 0.18),
            accentColor.withValues(alpha: 0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Center(
        child: Icon(
          LucideIcons.newspaper,
          size: 56,
          color: accentColor.withValues(alpha: 0.6),
        ),
      ),
    );
  }
}
