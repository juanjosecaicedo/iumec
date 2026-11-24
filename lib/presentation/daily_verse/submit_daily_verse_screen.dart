import 'dart:io';
import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:provider/provider.dart';
import '../../core/utils/summary_markup.dart';
import '../../domain/entities/daily_verse_my_assignment.dart';
import '../providers/daily_verse_provider.dart';
import '../providers/member_session_provider.dart';
import '../widgets/daily_verse/daily_verse_theme_helper.dart';
import '../widgets/daily_verse/submit/summary_editor_section.dart';
import '../../design_system.dart';

const List<BibleBookOption> _fallbackBibleBooks = [
  BibleBookOption(value: 'GEN', label: 'Génesis'),
  BibleBookOption(value: 'EXO', label: 'Éxodo'),
  BibleBookOption(value: 'LEV', label: 'Levítico'),
  BibleBookOption(value: 'NUM', label: 'Números'),
  BibleBookOption(value: 'DEU', label: 'Deuteronomio'),
  BibleBookOption(value: 'JOS', label: 'Josué'),
  BibleBookOption(value: 'JDG', label: 'Jueces'),
  BibleBookOption(value: 'RUT', label: 'Rut'),
  BibleBookOption(value: '1SA', label: '1 Samuel'),
  BibleBookOption(value: '2SA', label: '2 Samuel'),
  BibleBookOption(value: '1KI', label: '1 Reyes'),
  BibleBookOption(value: '2KI', label: '2 Reyes'),
  BibleBookOption(value: '1CH', label: '1 Crónicas'),
  BibleBookOption(value: '2CH', label: '2 Crónicas'),
  BibleBookOption(value: 'EZR', label: 'Esdras'),
  BibleBookOption(value: 'NEH', label: 'Nehemías'),
  BibleBookOption(value: 'EST', label: 'Ester'),
  BibleBookOption(value: 'JOB', label: 'Job'),
  BibleBookOption(value: 'PSA', label: 'Salmos'),
  BibleBookOption(value: 'PRO', label: 'Proverbios'),
  BibleBookOption(value: 'ECC', label: 'Eclesiastés'),
  BibleBookOption(value: 'SNG', label: 'Cantares'),
  BibleBookOption(value: 'ISA', label: 'Isaías'),
  BibleBookOption(value: 'JER', label: 'Jeremías'),
  BibleBookOption(value: 'LAM', label: 'Lamentaciones'),
  BibleBookOption(value: 'EZK', label: 'Ezequiel'),
  BibleBookOption(value: 'DAN', label: 'Daniel'),
  BibleBookOption(value: 'HOS', label: 'Oseas'),
  BibleBookOption(value: 'JOL', label: 'Joel'),
  BibleBookOption(value: 'AMO', label: 'Amós'),
  BibleBookOption(value: 'OBA', label: 'Abdías'),
  BibleBookOption(value: 'JON', label: 'Jonás'),
  BibleBookOption(value: 'MIC', label: 'Miqueas'),
  BibleBookOption(value: 'NAM', label: 'Nahúm'),
  BibleBookOption(value: 'HAB', label: 'Habacuc'),
  BibleBookOption(value: 'ZEP', label: 'Sofonías'),
  BibleBookOption(value: 'HAG', label: 'Hageo'),
  BibleBookOption(value: 'ZEC', label: 'Zacarías'),
  BibleBookOption(value: 'MAL', label: 'Malaquías'),
  BibleBookOption(value: 'MAT', label: 'Mateo'),
  BibleBookOption(value: 'MRK', label: 'Marcos'),
  BibleBookOption(value: 'LUK', label: 'Lucas'),
  BibleBookOption(value: 'JHN', label: 'Juan'),
  BibleBookOption(value: 'ACT', label: 'Hechos'),
  BibleBookOption(value: 'ROM', label: 'Romanos'),
  BibleBookOption(value: '1CO', label: '1 Corintios'),
  BibleBookOption(value: '2CO', label: '2 Corintios'),
  BibleBookOption(value: 'GAL', label: 'Gálatas'),
  BibleBookOption(value: 'EPH', label: 'Efesios'),
  BibleBookOption(value: 'PHP', label: 'Filipenses'),
  BibleBookOption(value: 'COL', label: 'Colosenses'),
  BibleBookOption(value: '1TH', label: '1 Tesalonicenses'),
  BibleBookOption(value: '2TH', label: '2 Tesalonicenses'),
  BibleBookOption(value: '1TI', label: '1 Timoteo'),
  BibleBookOption(value: '2TI', label: '2 Timoteo'),
  BibleBookOption(value: 'TIT', label: 'Tito'),
  BibleBookOption(value: 'PHM', label: 'Filemón'),
  BibleBookOption(value: 'HEB', label: 'Hebreos'),
  BibleBookOption(value: 'JAS', label: 'Santiago'),
  BibleBookOption(value: '1PE', label: '1 Pedro'),
  BibleBookOption(value: '2PE', label: '2 Pedro'),
  BibleBookOption(value: '1JN', label: '1 Juan'),
  BibleBookOption(value: '2JN', label: '2 Juan'),
  BibleBookOption(value: '3JN', label: '3 Juan'),
  BibleBookOption(value: 'JUD', label: 'Judas'),
  BibleBookOption(value: 'REV', label: 'Apocalipsis'),
];

const List<String> _colorPresets = [
  '#1E3A8A', // Azul marino
  '#1E293B', // Pizarra oscuro
  '#064E3B', // Verde esmeralda
  '#4C1D95', // Púrpura profundo
  '#831843', // Borgoña / Vino
  '#78350F', // Ámbar oscuro
  '#0F172A', // Noche
];

class SubmitDailyVerseScreen extends StatefulWidget {
  final DailyVerseMyAssignment assignment;
  final DailyVerseConfig config;

  const SubmitDailyVerseScreen({
    super.key,
    required this.assignment,
    required this.config,
  });

  @override
  State<SubmitDailyVerseScreen> createState() => _SubmitDailyVerseScreenState();
}

class _SubmitDailyVerseScreenState extends State<SubmitDailyVerseScreen> {
  final _formKey = GlobalKey<FormState>();

  late String _selectedBook;
  late String _selectedBookLabel;
  late TextEditingController _chapterController;
  late TextEditingController _versesController;
  late TextEditingController _textController;
  late TextEditingController _summaryController;
  late String _bibleVersion;
  late String _backgroundColor;
  late String _textColor;
  late String _alignment;
  bool _guidelinesConfirmed = false;

  XFile? _pickedVideo;
  bool _submitting = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    final existing = widget.assignment.existingVerse;

    _selectedBook = existing?.referenceBook.isNotEmpty == true
        ? existing!.referenceBook
        : 'PSA';
    _selectedBookLabel = existing?.bookLabel ??
        _resolveBookLabel(_selectedBook);

    _chapterController = TextEditingController(
      text: existing != null ? existing.referenceChapter.toString() : '',
    );
    _versesController = TextEditingController(
      text: existing?.referenceVerses ?? '',
    );
    _textController = TextEditingController(
      text: existing?.verseText ?? '',
    );
    _summaryController = TextEditingController(
      text: summaryHtmlToMarkup(existing?.summaryHtml),
    );

    _bibleVersion = existing?.bibleVersion ??
        (widget.config.bibleVersions.isNotEmpty
            ? widget.config.bibleVersions.first
            : 'RVR1960');

    _backgroundColor = existing?.themeBackgroundColor ?? '#1E3A8A';
    _textColor = existing?.themeTextColor ?? '#FFFFFF';
    _alignment = existing?.themeAlignment ?? 'center';
    _guidelinesConfirmed = existing != null;
  }

  @override
  void dispose() {
    _chapterController.dispose();
    _versesController.dispose();
    _textController.dispose();
    _summaryController.dispose();
    super.dispose();
  }

  List<BibleBookOption> get _availableBooks {
    return widget.config.bibleBooks.isNotEmpty
        ? widget.config.bibleBooks
        : _fallbackBibleBooks;
  }

  String _resolveBookLabel(String bookKey) {
    final found = _availableBooks.where(
      (b) => b.value.toUpperCase() == bookKey.toUpperCase(),
    );
    if (found.isNotEmpty) return found.first.label;
    return bookKey;
  }

  Future<void> _openBookPicker() async {
    final selected = await showModalBottomSheet<BibleBookOption>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return _BibleBookPickerSheet(
          books: _availableBooks,
          currentValue: _selectedBook,
        );
      },
    );

    if (selected != null) {
      setState(() {
        _selectedBook = selected.value;
        _selectedBookLabel = selected.label;
      });
    }
  }

  Future<void> _pickVideo() async {
    final picker = ImagePicker();
    final video = await picker.pickVideo(
      source: ImageSource.gallery,
      maxDuration: Duration(seconds: widget.config.videoMaxDurationSeconds),
    );

    if (video != null) {
      final file = File(video.path);
      final sizeMb = (await file.length()) / (1024 * 1024);
      if (sizeMb > widget.config.videoMaxSizeMb) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'El video supera el tamaño máximo permitido de ${widget.config.videoMaxSizeMb} MB.',
            ),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
        return;
      }

      setState(() {
        _pickedVideo = video;
      });
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) return;

    if (!_guidelinesConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Por favor confirma que cumples las pautas de publicación.'),
          backgroundColor: LuminaFaithDesignSystem.textPrimary,
        ),
      );
      return;
    }

    if (widget.config.videoRequired &&
        _pickedVideo == null &&
        widget.assignment.existingVerse?.videoUrl == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('El video es obligatorio para esta publicación.'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
      return;
    }

    setState(() {
      _submitting = true;
      _errorMessage = null;
    });

    try {
      final provider = context.read<DailyVerseProvider>();
      final member = context.read<MemberSessionProvider>().profile;

      String? uploadedVideoPath;
      String? videoOriginalName;
      int? videoSizeBytes;

      if (_pickedVideo != null) {
        uploadedVideoPath = await provider.uploadVideoFile(_pickedVideo!.path);
        videoOriginalName = _pickedVideo!.name;
        final file = File(_pickedVideo!.path);
        videoSizeBytes = await file.length();
      }

      final payload = <String, dynamic>{
        'verse_text': _textController.text.trim(),
        'reference_book': _selectedBook,
        'reference_chapter': int.tryParse(_chapterController.text.trim()) ?? 1,
        'reference_verses': _versesController.text.trim(),
        'bible_version': _bibleVersion,
        'theme_background_type': 'solid',
        'theme_background_color': _backgroundColor,
        'theme_text_color': _textColor,
        'theme_font': 'sans',
        'theme_alignment': _alignment,
        'summary_html': summaryMarkupToHtml(_summaryController.text),
      };

      if (uploadedVideoPath != null) {
        payload['video_path'] = uploadedVideoPath;
        payload['video_original_name'] = videoOriginalName;
        payload['video_size_bytes'] = videoSizeBytes;
      }

      await provider.submitMyVerse(
        payload,
        churchId: member?.churchId,
        memberId: member?.id,
        documentNumber: member?.documentNumber,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('¡Versículo diario enviado exitosamente!'),
        ),
      );

      Navigator.of(context).pop(true);
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceAll('Exception:', '').trim();
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Crear Versículo Diario'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
            children: [
              // Header info banner
              _buildHeaderBanner(theme, isDark),
              const SizedBox(height: 20),

              // Live preview card
              _buildLivePreviewCard(theme),
              const SizedBox(height: 24),

              // Reference section
              _buildReferenceSection(theme),
              const SizedBox(height: 20),

              // Verse text section
              _buildVerseTextSection(theme),
              const SizedBox(height: 20),

              // Visual styling section
              _buildStylingSection(theme),
              const SizedBox(height: 20),

              // Video upload section
              _buildVideoSection(theme, isDark),
              const SizedBox(height: 20),

              // Optional summary (third story)
              SummaryEditorSection(
                controller: _summaryController,
                maxLength: widget.config.summaryMaxLength,
              ),
              const SizedBox(height: 20),

              // Guidelines & Confirmation
              _buildGuidelinesSection(theme, isDark),
              const SizedBox(height: 24),

              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error.withAlpha(25),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Theme.of(context).colorScheme.error.withAlpha(80)),
                  ),
                  child: Row(
                    children: [
                      Icon(LucideIcons.alertCircle, color: Theme.of(context).colorScheme.error, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(color: Theme.of(context).colorScheme.error, fontSize: 13),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              // Submit button
              FilledButton(
                onPressed: _submitting ? null : _handleSubmit,
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _submitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(LucideIcons.send, size: 18),
                          const SizedBox(width: 8),
                          Text(
                            widget.assignment.existingVerse != null
                                ? 'Actualizar versículo'
                                : 'Enviar versículo diario',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeaderBanner(ThemeData theme, bool isDark) {
    final changesRequested = widget.assignment.isChangesRequested;
    final reason = widget.assignment.changesRequestedReason;

    if (changesRequested && reason != null && reason.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: LuminaFaithDesignSystem.textPrimary.withAlpha(30),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Theme.of(context).colorScheme.outline.withAlpha(120)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(LucideIcons.alertTriangle, color: Theme.of(context).colorScheme.onSurface, size: 20),
                SizedBox(width: 8),
                Text(
                  'Se solicitaron cambios en tu versículo',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              reason,
              style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurface),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withAlpha(18),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.onSurface.withAlpha(50)),
      ),
      child: Row(
        children: [
          Icon(LucideIcons.calendar, color: theme.colorScheme.onSurface, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Fecha asignada: ${widget.assignment.assignedDate}',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  'Estado: ${widget.assignment.statusLabel}',
                  style: TextStyle(fontSize: 12, color: theme.colorScheme.onSurface.withAlpha(160)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLivePreviewCard(ThemeData theme) {
    final bgColor = DailyVerseThemeHelper.parseHexColor(_backgroundColor);
    final textColor = DailyVerseThemeHelper.parseHexColor(_textColor, fallback: Colors.white);
    final textAlign = DailyVerseThemeHelper.resolveTextAlign(_alignment);

    final referenceText =
        '$_selectedBookLabel ${_chapterController.text.trim().isNotEmpty ? _chapterController.text.trim() : '1'}:${_versesController.text.trim().isNotEmpty ? _versesController.text.trim() : '1'} ($_bibleVersion)';

    final previewVerseText = _textController.text.trim().isNotEmpty
        ? _textController.text.trim()
        : 'Aquí se mostrará el texto de tu versículo diario...';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Vista previa en vivo',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        ),
        const SizedBox(height: 8),
        Container(
          width: double.infinity,
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: bgColor,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(30),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'VERSÍCULO DEL DÍA',
                textAlign: textAlign,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.5,
                  color: textColor.withAlpha(180),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                '"$previewVerseText"',
                textAlign: textAlign,
                style: GoogleFonts.inter(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                  color: textColor,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                referenceText,
                textAlign: textAlign,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: textColor.withAlpha(200),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReferenceSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Referencia bíblica',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 12),

        // Bible Book Selector Button
        InkWell(
          onTap: _openBookPicker,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: 'Libro de la Biblia',
              prefixIcon: const Icon(LucideIcons.bookOpen, size: 20),
              suffixIcon: const Icon(LucideIcons.chevronDown, size: 18),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: Text(
              _selectedBookLabel,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
          ),
        ),
        const SizedBox(height: 12),

        // Chapter and Verses Row
        Row(
          children: [
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: _chapterController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Capítulo',
                  hintText: 'Ej. 23',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (_) => setState(() {}),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Requerido';
                  if (int.tryParse(val.trim()) == null) return 'Inválido';
                  return null;
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 3,
              child: TextFormField(
                controller: _versesController,
                decoration: InputDecoration(
                  labelText: 'Versículo(s)',
                  hintText: 'Ej. 1-3 o 16',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onChanged: (_) => setState(() {}),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) return 'Requerido';
                  return null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Bible Version Dropdown
        DropdownButtonFormField<String>(
          initialValue: _bibleVersion,
          decoration: InputDecoration(
            labelText: 'Versión bíblica',
            prefixIcon: const Icon(LucideIcons.bookmark, size: 20),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          items: widget.config.bibleVersions
              .map((v) => DropdownMenuItem(value: v, child: Text(v)))
              .toList(),
          onChanged: (val) {
            if (val != null) setState(() => _bibleVersion = val);
          },
        ),
      ],
    );
  }

  Widget _buildVerseTextSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Texto del versículo',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _textController,
          maxLines: 4,
          maxLength: widget.config.maxLength,
          decoration: InputDecoration(
            hintText: 'Escribe o pega aquí el versículo de la Biblia...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onChanged: (_) => setState(() {}),
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'El texto es obligatorio';
            if (val.trim().length > widget.config.maxLength) {
              return 'Supera el límite de ${widget.config.maxLength} caracteres';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildStylingSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Diseño y alineación',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
        ),
        const SizedBox(height: 12),
        Text(
          'Color de fondo',
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: _colorPresets.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (ctx, idx) {
              final hex = _colorPresets[idx];
              final isSelected = _backgroundColor == hex;
              final color = DailyVerseThemeHelper.parseHexColor(hex);
              return GestureDetector(
                onTap: () => setState(() => _backgroundColor = hex),
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? Colors.white : Colors.transparent,
                      width: 3,
                    ),
                    boxShadow: isSelected
                        ? [
                            BoxShadow(
                              color: color.withAlpha(120),
                              blurRadius: 6,
                              spreadRadius: 2,
                            ),
                          ]
                        : null,
                  ),
                  child: isSelected
                      ? const Icon(LucideIcons.check, size: 18, color: Colors.white)
                      : null,
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Alineación del texto',
          style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 8),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(
              value: 'left',
              icon: Icon(LucideIcons.alignLeft, size: 18),
              label: Text('Izquierda'),
            ),
            ButtonSegment(
              value: 'center',
              icon: Icon(LucideIcons.alignCenter, size: 18),
              label: Text('Centro'),
            ),
            ButtonSegment(
              value: 'right',
              icon: Icon(LucideIcons.alignRight, size: 18),
              label: Text('Derecha'),
            ),
          ],
          selected: {_alignment},
          onSelectionChanged: (set) {
            setState(() => _alignment = set.first);
          },
        ),
      ],
    );
  }

  Widget _buildVideoSection(ThemeData theme, bool isDark) {
    final existingVideo = widget.assignment.existingVerse?.videoUrl;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text(
              'Video devocional (vertical)',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(width: 6),
            Text(
              widget.config.videoRequired ? '(Obligatorio)' : '(Opcional)',
              style: TextStyle(
                fontSize: 12,
                color: widget.config.videoRequired ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          'Máx. ${widget.config.videoMaxDurationSeconds}s · ${widget.config.videoMaxSizeMb} MB (Grabación en formato vertical)',
          style: TextStyle(fontSize: 12, color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        if (_pickedVideo != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: theme.colorScheme.onSurface.withAlpha(60)),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.video, size: 24),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _pickedVideo!.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                      const Text(
                        'Video seleccionado listo para subir',
                        style: TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(LucideIcons.x, size: 18),
                  onPressed: () => setState(() => _pickedVideo = null),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ] else if (existingVideo != null) ...[
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: LuminaFaithDesignSystem.textPrimary.withAlpha(20),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.outline.withAlpha(60)),
            ),
            child: Row(
              children: [
                Icon(LucideIcons.checkCircle2, color: Theme.of(context).colorScheme.onSurface, size: 24),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'Ya tienes un video subido para este versículo. Puedes seleccionar otro si deseas reemplazarlo.',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
        ],
        OutlinedButton.icon(
          onPressed: _pickVideo,
          icon: const Icon(LucideIcons.uploadCloud, size: 18),
          label: Text(
            _pickedVideo != null || existingVideo != null
                ? 'Cambiar video'
                : 'Seleccionar video de la galería',
          ),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
      ],
    );
  }

  Widget _buildGuidelinesSection(ThemeData theme, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor.withAlpha(40)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(LucideIcons.info, size: 18, color: Theme.of(context).colorScheme.onSurface),
              SizedBox(width: 8),
              Text(
                'Pautas para tu grabación',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.config.guidelines ??
                '• Graba en formato vertical (9:16) con buena iluminación.\n• Lee el versículo con claridad y comparte una breve reflexión.\n• Mantén un fondo ordenado y sin ruidos molestos.',
            style: const TextStyle(fontSize: 12, height: 1.4),
          ),
          const SizedBox(height: 10),
          CheckboxListTile(
            value: _guidelinesConfirmed,
            onChanged: (val) => setState(() => _guidelinesConfirmed = val ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            title: const Text(
              'Confirmo que leí y cumplo todas las pautas de publicación',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _BibleBookPickerSheet extends StatefulWidget {
  final List<BibleBookOption> books;
  final String currentValue;

  const _BibleBookPickerSheet({
    required this.books,
    required this.currentValue,
  });

  @override
  State<_BibleBookPickerSheet> createState() => _BibleBookPickerSheetState();
}

class _BibleBookPickerSheetState extends State<_BibleBookPickerSheet> {
  late TextEditingController _searchController;
  late List<BibleBookOption> _filtered;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _filtered = widget.books;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearch(String query) {
    final clean = query.trim().toLowerCase();
    setState(() {
      if (clean.isEmpty) {
        _filtered = widget.books;
      } else {
        _filtered = widget.books.where((b) {
          return b.label.toLowerCase().contains(clean) ||
              b.value.toLowerCase().contains(clean);
        }).toList();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.9,
      expand: false,
      builder: (ctx, scrollController) {
        return Column(
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 10),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Text(
              'Seleccionar Libro de la Biblia',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: TextField(
                controller: _searchController,
                onChanged: _onSearch,
                decoration: InputDecoration(
                  hintText: 'Buscar libro...',
                  prefixIcon: const Icon(LucideIcons.search, size: 18),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(LucideIcons.x, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            _onSearch('');
                          },
                        )
                      : null,
                  isDense: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: scrollController,
                itemCount: _filtered.length,
                itemBuilder: (ctx, idx) {
                  final book = _filtered[idx];
                  final isSelected = book.value == widget.currentValue;

                  return ListTile(
                    title: Text(
                      book.label,
                      style: TextStyle(
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        color: isSelected ? Theme.of(context).colorScheme.primary : null,
                      ),
                    ),
                    subtitle: Text(
                      book.value,
                      style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    trailing: isSelected
                        ? Icon(LucideIcons.check, color: Theme.of(context).colorScheme.primary)
                        : null,
                    onTap: () => Navigator.of(context).pop(book),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
