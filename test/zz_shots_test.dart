import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:iumec/core/di/injection.dart';
import 'package:iumec/design_system.dart';
import 'package:iumec/domain/entities/news.dart';
import 'package:iumec/domain/entities/news_comment.dart';
import 'package:iumec/domain/entities/news_engagement.dart';
import 'package:iumec/domain/repositories/news_engagement_repository.dart';
import 'package:iumec/domain/usecases/delete_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/get_news_comments_usecase.dart';
import 'package:iumec/domain/usecases/post_news_comment_usecase.dart';
import 'package:iumec/domain/usecases/set_news_comment_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_liked_usecase.dart';
import 'package:iumec/domain/usecases/set_news_saved_usecase.dart';
import 'package:iumec/domain/usecases/share_news_usecase.dart';
import 'package:iumec/presentation/providers/news_comments_provider.dart';
import 'package:iumec/presentation/providers/news_engagement_provider.dart';
import 'package:iumec/presentation/widgets/news/news_comment_composer.dart';
import 'package:iumec/presentation/widgets/news/news_detail_app_bar.dart';
import 'package:iumec/presentation/widgets/news/news_detail_body.dart';
import 'package:iumec/presentation/widgets/news/news_filter_chips.dart';
import 'package:iumec/presentation/widgets/news/news_list_app_bar.dart';
import 'package:iumec/presentation/widgets/news/news_share_sheet.dart';
import 'package:iumec/presentation/widgets/news_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

final now = DateTime.now();

class Repo implements NewsEngagementRepository {
  @override
  Future<NewsCommentPage> getComments(int newsId, {int page = 1}) async => NewsCommentPage(items: [
    NewsComment(id: 1, body: '¿Hay transporte desde Puerto Tejada?', likesCount: 3, createdAt: now.subtract(const Duration(hours: 1)),
      author: const NewsCommentAuthor(name: 'Marta Lucía Mina', initials: 'MM'),
      replies: [NewsComment(id: 2, parentId: 1, body: 'Sí, sale un bus. Te confirmamos la hora.', likesCount: 3, isLiked: true, createdAt: now.subtract(const Duration(minutes: 45)),
        author: const NewsCommentAuthor(name: 'Administración IUMEC', initials: 'AI', isStaff: true))]),
    NewsComment(id: 3, body: 'Increible', isMine: true, createdAt: now.subtract(const Duration(minutes: 8)), author: const NewsCommentAuthor(name: 'Yo', initials: 'YC')),
  ]);
  @override
  dynamic noSuchMethod(Invocation i) => super.noSuchMethod(i);
}

void main() {
  testWidgets('shots', timeout: const Timeout(Duration(minutes: 4)), (tester) async {
    HttpOverrides.global = null;
    tester.view.devicePixelRatio = 1.5;
    final key = GlobalKey();
    late HttpServer server;
    await tester.runAsync(() async {
      final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      for (final family in manifest) {
        final loader = FontLoader(family['family'] as String);
        for (final font in family['fonts'] as List) {
          loader.addFont(rootBundle.load(font['asset'] as String));
        }
        await loader.load();
      }
      final recorder = ui.PictureRecorder();
      final c = Canvas(recorder);
      c.drawRect(const Rect.fromLTWH(0, 0, 300, 420), Paint()..color = const Color(0xFF3A1540));
      c.drawRect(const Rect.fromLTWH(20, 20, 260, 380), Paint()..color = const Color(0xFFF6CF8E)..style = PaintingStyle.stroke..strokeWidth = 4);
      c.drawCircle(const Offset(150, 150), 60, Paint()..color = const Color(0xFFA3566A));
      final png = (await (await recorder.endRecording().toImage(300, 420)).toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
      server = await HttpServer.bind('127.0.0.1', 0);
      server.listen((r) { r.response..headers.contentType = ContentType('image', 'png')..add(png)..close(); });
      LuminaFaithDesignSystem.themeData;
      for (final w in [FontWeight.w400, FontWeight.w500, FontWeight.w600, FontWeight.w700]) { LuminaFaithDesignSystem.interText(14, weight: w); }
      LuminaFaithDesignSystem.titleText(20);
      try { await GoogleFonts.pendingFonts().timeout(const Duration(seconds: 60)); } catch (e) { print('FONTS $e'); }
      final loaded = Completer<void>();
      NetworkImage('http://127.0.0.1:${server.port}/a.png').resolve(ImageConfiguration.empty).addListener(ImageStreamListener((_, _) { if (!loaded.isCompleted) loaded.complete(); }, onError: (e, _) { print('IMG $e'); if (!loaded.isCompleted) loaded.complete(); }));
      await loaded.future.timeout(const Duration(seconds: 20));
    });
    final news = News(id: 1, title: 'Congreso de Mujeres: inscripciones abiertas', content: '<p>Esta es una prueba para ver como se ven en <strong>app movil</strong></p>',
      status: 'published', statusLabel: 'Publicada', category: 'event', authorName: 'Administración IUMEC', churchName: 'Guachené',
      publishedAt: now.subtract(const Duration(hours: 2)), imageUrl: 'http://127.0.0.1:${server.port}/a.png', publicUrl: 'https://x.test/1',
      engagement: const NewsEngagement(likesCount: 25, commentsCount: 3, isLiked: true, likedBy: ['Marta', 'Edinson']));
    final repo = Repo();
    sl.registerSingleton(NewsEngagementProvider(SetNewsLikedUseCase(repo), SetNewsSavedUseCase(repo), ShareNewsUseCase(repo)));

    Future<void> shot(String name, Size size, Widget home, {bool dark = false, Future<void> Function()? act}) async {
      tester.view.physicalSize = size * 1.5;
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(RepaintBoundary(key: key, child: MaterialApp(
        debugShowCheckedModeBanner: false, locale: const Locale('es'), supportedLocales: const [Locale('es'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        theme: LuminaFaithDesignSystem.themeData, darkTheme: LuminaFaithDesignSystem.darkThemeData, themeMode: dark ? ThemeMode.dark : ThemeMode.light, home: home)));
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() async { await Future<void>.delayed(const Duration(milliseconds: 100)); });
        await tester.pump(const Duration(milliseconds: 100));
      }
      await tester.pump();
      if (act != null) { await act(); await tester.pump(); await tester.pump(const Duration(seconds: 1)); }
      print('ERR $name ${tester.takeException()}');
      final boundary = key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
      await tester.runAsync(() async {
        final img = await boundary.toImage(pixelRatio: 1.5);
        final b64 = base64Encode((await img.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List());
        for (var i = 0; i < b64.length; i += 4000) {
          print('SHOT $name ${b64.substring(i, i + 4000 > b64.length ? b64.length : i + 4000)}');
        }
      });
    }

    Widget detail() => ChangeNotifierProvider(
      create: (_) => NewsCommentsProvider(GetNewsCommentsUseCase(repo), PostNewsCommentUseCase(repo), DeleteNewsCommentUseCase(repo), SetNewsCommentLikedUseCase(repo))..open(1),
      child: Scaffold(appBar: const NewsDetailAppBar(), body: Column(children: [
        Expanded(child: NewsDetailBody(news: news, openComments: false, onRefresh: () async {}, onChanged: () {})),
        NewsCommentComposer(onSent: () {}),
      ])));
    Widget feed() => Scaffold(
      appBar: NewsListAppBar(memberName: 'Yaneth Carabalí', onSearch: (_) {}),
      body: Column(children: [
        NewsFilterChips(selected: 'all', onSelected: (_) {}),
        Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(16, 6, 16, 24), children: [NewsCard(news: news, onTap: () {}, onComment: () {})])),
      ]));
    await shot('detail', const Size(390, 1500), detail(), act: () => tester.tap(find.text('Responder').first));
    await shot('detaildark', const Size(390, 1500), detail(), dark: true);
    await shot('tablet', const Size(820, 1180), detail());
    await shot('feed', const Size(390, 844), feed());
    await shot('share', const Size(390, 844), Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => showNewsShareSheet(c, news), child: const Text('abrir'))))), act: () => tester.tap(find.text('abrir')));
    await tester.runAsync(server.close);
  });
}
