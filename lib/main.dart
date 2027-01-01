import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cross_file/cross_file.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AqeedahApp());
}

// ============================================================
// د اپلېکېشن عمومي معلومات او رنګونه
// ============================================================

const String appTitle = 'مُدَلَّل صحیح عقیده';
const String authorName = 'مولانا محمد اسحاق ملاخیل';

const String logoPath = 'assets/assets/images/app_logo.png';

const String locationUrl =
    'https://maps.app.goo.gl/4NMEpjqqCbhBidrs5';

const Color backgroundColor = Color(0xFF102A24);
const Color cardColor = Color(0xFF1C3B32);
const Color goldColor = Color(0xFFD6B45A);
const Color highlightColor = Color(0xFFF1D58A);
const Color textColor = Color(0xFFF5F3EA);
const Color secondaryColor = Color(0xFFB8C8BE);
const Color borderColor = Color(0xFF587466);

// د محفوظو معلوماتو نومونه
const String lastChapterKey = 'lastChapterId';
const String lastOffsetKey = 'lastOffset';
const String bookmarksKey = 'bookmarkedQuestions';
const String studiedKey = 'studiedQuestions';

// ============================================================
// عمومي مرستندویه دندې
// ============================================================

Map<String, dynamic> toStringMap(dynamic value) {
  if (value is Map<String, dynamic>) {
    return value;
  }

  if (value is Map) {
    return value.map(
      (key, value) => MapEntry(key.toString(), value),
    );
  }

  return <String, dynamic>{};
}

int toInt(dynamic value, [int fallback = 0]) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? fallback;
}

String normalizeSearchText(String text) {
  return text
      // د عربي او پښتو اعراب لرې کول
      .replaceAll(
        RegExp(
          r'[\u0610-\u061A\u064B-\u065F\u0670\u06D6-\u06ED]',
        ),
        '',
      )
      // د الف بېلابېلې بڼې یو شان کول
      .replaceAll('أ', 'ا')
      .replaceAll('إ', 'ا')
      .replaceAll('آ', 'ا')
      .replaceAll('ٱ', 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ئ', 'ي')
      .replaceAll('ؤ', 'و')
      .toLowerCase()
      .trim();
}

String questionStorageKey(int chapterId, int itemIndex) {
  return '${chapterId}_$itemIndex';
}

Future<Set<String>> loadStoredSet(String key) async {
  final prefs = await SharedPreferences.getInstance();
  return (prefs.getStringList(key) ?? <String>[]).toSet();
}

Future<void> saveStoredSet(
  String key,
  Set<String> values,
) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(key, values.toList());
}

// ============================================================
// د اپلېکېشن اصلي بڼه
// ============================================================

class AqeedahApp extends StatelessWidget {
  const AqeedahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: appTitle,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        fontFamily: 'BahijZar',
        colorScheme: const ColorScheme.dark(
          primary: goldColor,
          secondary: highlightColor,
          surface: cardColor,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: textColor,
          centerTitle: true,
          elevation: 0,
          titleTextStyle: TextStyle(
            fontFamily: 'BahijTitr',
            fontSize: 21,
            color: highlightColor,
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

// ============================================================
// د کریسټال کارت ډیزاین
// ============================================================

BoxDecoration crystalDecoration({
  bool highlighted = false,
  bool studied = false,
}) {
  return BoxDecoration(
    color: studied
        ? const Color(0xFF122820)
        : highlighted
            ? const Color(0xFF25483B)
            : cardColor,
    borderRadius: BorderRadius.circular(18),
    border: Border.all(
      color: highlighted ? goldColor : borderColor,
      width: highlighted ? 1.5 : 1,
    ),
    boxShadow: [
      BoxShadow(
        color: Colors.black.withOpacity(0.18),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
      if (highlighted)
        BoxShadow(
          color: goldColor.withOpacity(0.10),
          blurRadius: 12,
          spreadRadius: 1,
        ),
    ],
  );
}

// ============================================================
// د کور پاڼه
// ============================================================

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic> bookData = {};

  List<Map<String, dynamic>> chapters = [];
  List<Map<String, dynamic>> parts = [];
  List<dynamic> frontMatter = [];

  bool isLoading = true;
  String? errorMessage;

  int? lastChapterId;
  double lastOffset = 0;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    try {
      final String jsonText = await rootBundle.loadString(
        'assets/book/book_data.json',
      );

      final decoded = jsonDecode(jsonText);

      if (decoded is! Map) {
        throw Exception('د کتاب د معلوماتو جوړښت ناسم دی.');
      }

      final data = toStringMap(decoded);

      final rawChapters = data['chapters'];
      final rawParts = data['parts'];
      final rawFrontMatter = data['front_matter'];

      final loadedChapters = rawChapters is List
          ? rawChapters
              .map((item) => toStringMap(item))
              .toList()
          : <Map<String, dynamic>>[];

      final loadedParts = rawParts is List
          ? rawParts
              .map((item) => toStringMap(item))
              .toList()
          : <Map<String, dynamic>>[];

      final loadedFrontMatter = rawFrontMatter is List
          ? rawFrontMatter
          : <dynamic>[];

      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;

      setState(() {
        bookData = data;
        chapters = loadedChapters;
        parts = loadedParts;
        frontMatter = loadedFrontMatter;

        lastChapterId = prefs.getInt(lastChapterKey);
        lastOffset = prefs.getDouble(lastOffsetKey) ?? 0;

        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.toString();
        isLoading = false;
      });
    }
  }

  // ==========================================================
  // د باب پرانیستل
  // ==========================================================

  void openChapter(
    Map<String, dynamic> chapter, {
    double initialOffset = 0,
    int? initialContentIndex,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapter: chapter,
          allChapters: chapters,
          frontMatter: frontMatter,
          initialOffset: initialOffset,
          initialContentIndex: initialContentIndex,
        ),
      ),
    );
  }

  // ==========================================================
  // د وروستي مطالعې باب
  // ==========================================================

  void continueReading() {
    if (lastChapterId == null) return;

    final index = chapters.indexWhere(
      (chapter) => toInt(chapter['id']) == lastChapterId,
    );

    if (index == -1) return;

    openChapter(
      chapters[index],
      initialOffset: lastOffset,
    );
  }

  // ==========================================================
  // د لټون پاڼه
  // ==========================================================

  void openSearch() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchPage(
          chapters: chapters,
          bookData: bookData,
        ),
      ),
    );
  }

  // ==========================================================
  // د نښو پاڼه
  // ==========================================================

  void openBookmarks() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookmarksPage(
          chapters: chapters,
        ),
      ),
    );
  }

  // ==========================================================
  // د مقدمې پاڼه
  // ==========================================================

  void openIntroduction() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const IntroductionPage(),
      ),
    );
  }

  // ==========================================================
  // د مخکینیو معلوماتو پاڼه
  // ==========================================================

  void openFrontMatter() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => FrontMatterPage(
          frontMatter: frontMatter,
        ),
      ),
    );
  }

  // ==========================================================
  // د کتاب د برخو له مخې د بابونو ترلاسه کول
  // ==========================================================

  List<Map<String, dynamic>> chaptersForPart(
    Map<String, dynamic> part,
  ) {
    final ids = part['chapter_ids'];

    if (ids is! List) {
      return [];
    }

    return chapters.where((chapter) {
      final chapterId = toInt(chapter['id']);
      return ids.any((id) => toInt(id) == chapterId);
    }).toList();
  }

  // ==========================================================
  // د لوستلو د تڼۍ ډیزاین
  // ==========================================================

  Widget buildActionButton({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 15,
        ),
        decoration: crystalDecoration(),
        child: Row(
          children: [
            Icon(icon, color: goldColor, size: 23),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_new,
              color: secondaryColor,
              size: 15,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // د باب کارت
  // ==========================================================

  Widget buildChapterCard(
    Map<String, dynamic> chapter,
  ) {
    final title = chapter['title']?.toString() ?? '';
    final chapterId = toInt(chapter['id']);

    return InkWell(
      onTap: () => openChapter(chapter),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 9),
        padding: const EdgeInsets.all(14),
        decoration: crystalDecoration(),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: goldColor.withOpacity(0.13),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: goldColor.withOpacity(0.5),
                ),
              ),
              child: Text(
                '$chapterId',
                style: const TextStyle(
                  color: highlightColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                title,
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 15,
                ),
              ),
            ),
            const Icon(
              Icons.arrow_back_ios_new,
              size: 15,
              color: goldColor,
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // د کور پاڼې اصلي منځپانګه
  // ==========================================================

  Widget buildBookHome() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const SizedBox(height: 12),

        // د کتاب نښه
        Center(
          child: Container(
            width: 112,
            height: 112,
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: cardColor,
              border: Border.all(
                color: goldColor,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: goldColor.withOpacity(0.15),
                  blurRadius: 20,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: ClipOval(
              child: Image.asset(
                logoPath,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return const Icon(
                    Icons.menu_book_rounded,
                    color: goldColor,
                    size: 55,
                  );
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 18),

        const Center(
          child: Text(
            appTitle,
            textDirection: TextDirection.rtl,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: 'BahijTitr',
              color: highlightColor,
              fontSize: 25,
            ),
          ),
        ),

        const SizedBox(height: 7),

        const Center(
          child: Text(
            authorName,
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: secondaryColor,
              fontSize: 15,
            ),
          ),
        ),

        const SizedBox(height: 25),

        // د مطالعې دوام
        if (lastChapterId != null)
          buildActionButton(
            icon: Icons.history_rounded,
            title: 'مطالعه له خپل وروستي ځای څخه جاري کړئ',
            onTap: continueReading,
          ),

        if (lastChapterId != null)
          const SizedBox(height: 10),

        buildActionButton(
          icon: Icons.search_rounded,
          title: 'د کتاب لټون',
          onTap: openSearch,
        ),

        const SizedBox(height: 10),

        buildActionButton(
          icon: Icons.bookmark_rounded,
          title: 'نشانِ مطالعه',
          onTap: openBookmarks,
        ),

        const SizedBox(height: 10),

        buildActionButton(
          icon: Icons.info_outline_rounded,
          title: 'د کتاب پېژندنه',
          onTap: openIntroduction,
        ),

        const SizedBox(height: 10),

        buildActionButton(
          icon: Icons.menu_book_rounded,
          title: 'د کتاب لومړني معلومات',
          onTap: openFrontMatter,
        ),

        const SizedBox(height: 25),

        const Text(
          'د کتاب برخې او بابونه',
          textDirection: TextDirection.rtl,
          style: TextStyle(
            fontFamily: 'BahijTitr',
            color: highlightColor,
            fontSize: 20,
          ),
        ),

        const SizedBox(height: 13),

        // د کتاب ټولې برخې
        ...parts.map((part) {
          final partTitle =
              part['title']?.toString() ?? '';

          final partChapters = chaptersForPart(part);

          return Container(
            margin: const EdgeInsets.only(bottom: 15),
            padding: const EdgeInsets.all(13),
            decoration: crystalDecoration(
              highlighted: true,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  partTitle,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: 'BahijTitr',
                    color: highlightColor,
                    fontSize: 17,
                  ),
                ),

                const SizedBox(height: 12),

                ...partChapters.map(buildChapterCard),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ==========================================================
  // د پاڼې جوړول
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(appTitle),
          actions: [
            IconButton(
              tooltip: 'لټون',
              onPressed: openSearch,
              icon: const Icon(Icons.search),
            ),
          ],
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: goldColor,
                ),
              )
            : errorMessage != null
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Text(
                        'د کتاب په پرانیستلو کې ستونزه رامنځته شوه:\n$errorMessage',
                        textDirection: TextDirection.rtl,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: textColor,
                        ),
                      ),
                    ),
                  )
                : buildBookHome(),
      ),
    );
  }
}
// ============================================================
// د مطالعې پاڼه
// ============================================================

class ReadingPage extends StatefulWidget {
  final Map<String, dynamic> chapter;
  final List<Map<String, dynamic>> allChapters;
  final List<dynamic> frontMatter;
  final double initialOffset;
  final int? initialContentIndex;

  const ReadingPage({
    super.key,
    required this.chapter,
    required this.allChapters,
    this.frontMatter = const [],
    this.initialOffset = 0,
    this.initialContentIndex,
  });

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  final ScrollController scrollController = ScrollController();
  final ScreenshotController screenshotController =
      ScreenshotController();

  final Map<int, GlobalKey> contentKeys = {};

  List<dynamic> content = [];
  List<int> displayIndices = [];

  Set<String> bookmarks = {};
  Set<String> studied = {};

  final Set<int> expandedCards = {};

  Timer? saveTimer;

  bool isSaving = false;
  bool initialPositionRestored = false;

  int get chapterId => toInt(widget.chapter['id']);

  String get chapterTitle =>
      widget.chapter['title']?.toString() ?? '';

  @override
  void initState() {
    super.initState();

    final rawContent = widget.chapter['content'];

    content = rawContent is List ? rawContent : [];

    prepareDisplayIndices();
    loadReadingSettings();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      restoreReadingPosition();
    });

    scrollController.addListener(onScroll);
  }

  // ==========================================================
  // د کتاب د منځپانګې د ښودلو ترتیب
  // ==========================================================

  void prepareDisplayIndices() {
    displayIndices.clear();

    int i = 0;

    while (i < content.length) {
      final item = toStringMap(content[i]);
      final type = item['type']?.toString() ?? '';

      displayIndices.add(i);

      if (type == 'question') {
        i++;

        // د یوې پوښتنې اړوند ټول مواد تر بلې پوښتنې پورې
        while (i < content.length) {
          final next = toStringMap(content[i]);
          final nextType = next['type']?.toString() ?? '';

          if (nextType == 'question') {
            break;
          }

          i++;
        }
      } else {
        i++;
      }
    }
  }

  GlobalKey keyForContent(int index) {
    return contentKeys.putIfAbsent(
      index,
      () => GlobalKey(),
    );
  }

  // ==========================================================
  // محفوظې نښې او د مطالعې حالت
  // ==========================================================

  Future<void> loadReadingSettings() async {
    final loadedBookmarks =
        await loadStoredSet(bookmarksKey);

    final loadedStudied =
        await loadStoredSet(studiedKey);

    if (!mounted) return;

    setState(() {
      bookmarks = loadedBookmarks;
      studied = loadedStudied;
    });
  }

  Future<void> toggleBookmark(int index) async {
    final key = questionStorageKey(chapterId, index);

    setState(() {
      if (bookmarks.contains(key)) {
        bookmarks.remove(key);
      } else {
        bookmarks.add(key);
      }
    });

    await saveStoredSet(bookmarksKey, bookmarks);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          bookmarks.contains(key)
              ? 'د مطالعې نښه خوندي شوه.'
              : 'د مطالعې نښه لرې شوه.',
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  Future<void> toggleStudied(int index) async {
    final key = questionStorageKey(chapterId, index);

    setState(() {
      if (studied.contains(key)) {
        studied.remove(key);
      } else {
        studied.add(key);
      }
    });

    await saveStoredSet(studiedKey, studied);
  }

  // ==========================================================
  // د مطالعې وروستی ځای خوندي کول
  // ==========================================================

  void onScroll() {
    if (isSaving) return;

    saveTimer?.cancel();

    saveTimer = Timer(
      const Duration(milliseconds: 500),
      saveReadingPosition,
    );
  }

  Future<void> saveReadingPosition() async {
    if (!scrollController.hasClients) return;

    isSaving = true;

    try {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setInt(lastChapterKey, chapterId);

      await prefs.setDouble(
        lastOffsetKey,
        scrollController.offset,
      );
    } catch (_) {
      // د خوندي کولو تېروتنه په خاموشۍ سره پرېږدو
    }

    isSaving = false;
  }

  void restoreReadingPosition() {
    if (!mounted || !scrollController.hasClients) return;

    if (initialPositionRestored) return;

    initialPositionRestored = true;

    // که د سرچ له لارې راغلی وي، مستقیم اړوند کارت ته ځي.
    if (widget.initialContentIndex != null) {
      final targetKey = keyForContent(
        widget.initialContentIndex!,
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final targetContext = targetKey.currentContext;

        if (targetContext != null) {
          Scrollable.ensureVisible(
            targetContext,
            duration: const Duration(milliseconds: 450),
            curve: Curves.easeInOut,
            alignment: 0.08,
          );
        }
      });

      return;
    }

    // که د وروستي مطالعې له لارې راغلی وي.
    final maxExtent =
        scrollController.position.maxScrollExtent;

    final targetOffset = widget.initialOffset
        .clamp(0.0, maxExtent)
        .toDouble();

    scrollController.jumpTo(targetOffset);
  }

  // ==========================================================
  // د متن ترلاسه کول
  // ==========================================================

  String itemText(dynamic rawItem) {
    final item = toStringMap(rawItem);

    return item['text']?.toString() ??
        item['content']?.toString() ??
        item['title']?.toString() ??
        '';
  }

  // ==========================================================
  // د متن کاپي کول
  // ==========================================================

  Future<void> copyQuestionAnswer(
    String question,
    String answer,
  ) async {
    final text = '$question\n\n$answer';

    await Clipboard.setData(
      ClipboardData(text: text),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'پوښتنه او ځواب کاپي شول.',
          textDirection: TextDirection.rtl,
        ),
      ),
    );
  }

  // ==========================================================
  // د پوښتنې او ځواب انځور جوړول
  // ==========================================================

  Widget buildShareImage(
    String question,
    String answer,
  ) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Material(
        color: const Color(0xFF102A24),
        child: Container(
          width: 900,
          padding: const EdgeInsets.all(38),
          decoration: BoxDecoration(
            color: const Color(0xFF102A24),
            border: Border.all(
              color: goldColor,
              width: 4,
            ),
            borderRadius: BorderRadius.circular(25),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                appTitle,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  color: highlightColor,
                  fontSize: 36,
                ),
              ),

              const SizedBox(height: 12),

              const Text(
                authorName,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 23,
                ),
              ),

              const SizedBox(height: 25),

              Container(
                height: 2,
                color: goldColor,
              ),

              const SizedBox(height: 28),

              const Text(
                'پوښتنه',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  color: highlightColor,
                  fontSize: 27,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                question,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 25,
                  height: 1.9,
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'ځواب',
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  color: highlightColor,
                  fontSize: 27,
                ),
              ),

              const SizedBox(height: 12),

              Text(
                answer,
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  color: textColor,
                  fontSize: 24,
                  height: 1.9,
                ),
              ),

              const SizedBox(height: 28),

              Container(
                height: 2,
                color: goldColor,
              ),

              const SizedBox(height: 15),

              const Text(
                appTitle,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 19,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ==========================================================
  // انځور جوړول، شریکول او ګالري ته خوندي کول
  // ==========================================================

  Future<String?> createQuestionImage(
    String question,
    String answer,
  ) async {
    final bytes = await screenshotController.captureFromWidget(
      buildShareImage(question, answer),
      pixelRatio: 2.0,
    );

    final directory = await getTemporaryDirectory();

    final file = File(
      '${directory.path}/aqeedah_${DateTime.now().millisecondsSinceEpoch}.png',
    );

    await file.writeAsBytes(bytes);

    return file.path;
  }

  Future<void> shareQuestionImage(
    String question,
    String answer,
  ) async {
    try {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'انځور جوړېږي...',
            textDirection: TextDirection.rtl,
          ),
        ),
      );

      final path = await createQuestionImage(
        question,
        answer,
      );

      if (path == null) return;

      await Share.shareXFiles(
        [XFile(path)],
        text: appTitle,
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'د انځور په شریکولو کې ستونزه: $e',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  Future<void> saveQuestionImage(
    String question,
    String answer,
  ) async {
    try {
      final path = await createQuestionImage(
        question,
        answer,
      );

      if (path == null) return;

      await Gal.putImage(path);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'انځور ګالري ته خوندي شو.',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'انځور خوندي نه شو: $e',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  // ==========================================================
  // د متن ډولونه
  // ==========================================================

  Widget buildExplanationItem(dynamic rawItem) {
    final item = toStringMap(rawItem);

    final type = item['type']?.toString() ?? '';
    final text = itemText(item);

    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    final isNumbered = type == 'numbered_item';
    final isHeading = type == 'heading' ||
        type == 'subheading';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: const Color(0xFF142F28),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isHeading
              ? goldColor.withOpacity(0.7)
              : borderColor.withOpacity(0.6),
        ),
      ),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontFamily: isHeading ? 'BahijTitr' : 'BahijZar',
          fontSize: isHeading ? 16 : 15,
          height: 1.8,
          color: isHeading ? highlightColor : secondaryColor,
        ),
      ),
    );
  }

  // ==========================================================
  // د پوښتنې کارت
  // ==========================================================

  Widget buildQuestionCard(int index) {
    final questionItem = toStringMap(content[index]);

    final question = itemText(questionItem);

    String answer = '';
    final List<dynamic> explanations = [];

    int nextIndex = index + 1;

    while (nextIndex < content.length) {
      final item = toStringMap(content[nextIndex]);

      final type = item['type']?.toString() ?? '';

      if (type == 'question') {
        break;
      }

      if (type == 'answer') {
        if (answer.isEmpty) {
          answer = itemText(item);
        } else {
          explanations.add(item);
        }
      } else {
        explanations.add(item);
      }

      nextIndex++;
    }

    final key = questionStorageKey(chapterId, index);

    final isBookmarked = bookmarks.contains(key);
    final isStudied = studied.contains(key);
    final isExpanded = expandedCards.contains(index);

    return Container(
      key: keyForContent(index),
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(14),
      decoration: crystalDecoration(
        highlighted: isExpanded,
        studied: isStudied,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // پوښتنه
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.help_outline_rounded,
                color: goldColor,
                size: 23,
              ),

              const SizedBox(width: 9),

              Expanded(
                child: Text(
                  question,
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    fontFamily: 'BahijTitr',
                    color: highlightColor,
                    fontSize: 17,
                    height: 1.9,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // د کنټرول تڼۍ
          Row(
            children: [
              IconButton(
                tooltip: 'کاپي',
                onPressed: () {
                  copyQuestionAnswer(
                    question,
                    answer,
                  );
                },
                icon: const Icon(
                  Icons.copy_rounded,
                  color: secondaryColor,
                ),
              ),

              IconButton(
                tooltip: 'د انځور شریکول',
                onPressed: () {
                  shareQuestionImage(
                    question,
                    answer,
                  );
                },
                icon: const Icon(
                  Icons.share_rounded,
                  color: goldColor,
                ),
              ),

              IconButton(
                tooltip: 'ګالري ته خوندي کول',
                onPressed: () {
                  saveQuestionImage(
                    question,
                    answer,
                  );
                },
                icon: const Icon(
                  Icons.save_alt_rounded,
                  color: goldColor,
                ),
              ),

              IconButton(
                tooltip: 'نشانِ مطالعه',
                onPressed: () => toggleBookmark(index),
                icon: Icon(
                  isBookmarked
                      ? Icons.bookmark
                      : Icons.bookmark_border,
                  color: isBookmarked
                      ? highlightColor
                      : secondaryColor,
                ),
              ),

              const Spacer(),

              IconButton(
                tooltip: 'مطالعه شوې',
                onPressed: () => toggleStudied(index),
                icon: Icon(
                  isStudied
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  color: isStudied
                      ? goldColor
                      : secondaryColor,
                ),
              ),
            ],
          ),

          // ځواب او تشریحات
          if (isExpanded) ...[
            const Divider(
              color: borderColor,
              height: 22,
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                color: const Color(0xFF203F34),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: goldColor.withOpacity(0.45),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'ځواب',
                    textDirection: TextDirection.rtl,
                    style: TextStyle(
                      fontFamily: 'BahijTitr',
                      color: highlightColor,
                      fontSize: 17,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    answer,
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.justify,
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 15,
                      height: 2,
                    ),
                  ),
                ],
              ),
            ),

            // تشریح له ځواب څخه جلا بڼه لري
            ...explanations.map(buildExplanationItem),
          ],

          const SizedBox(height: 5),

          // یوازې د غشی تڼۍ
          Center(
            child: IconButton(
              tooltip: 'ځواب او تشریح ښکاره کړئ',
              onPressed: () {
                setState(() {
                  if (isExpanded) {
                    expandedCards.remove(index);
                  } else {
                    expandedCards.add(index);
                  }
                });
              },
              icon: AnimatedRotation(
                turns: isExpanded ? 0.5 : 0,
                duration: const Duration(milliseconds: 250),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: goldColor,
                  size: 30,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // هغه عبارتونه چې له پوښتنې مخکې وي
  // ==========================================================

  Widget buildNormalContent(int index) {
    final item = toStringMap(content[index]);

    final text = itemText(item);

    if (text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      key: keyForContent(index),
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: crystalDecoration(),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
        style: const TextStyle(
          color: textColor,
          fontSize: 15,
          height: 2,
        ),
      ),
    );
  }

  // ==========================================================
  // د مطالعې د پاڼې مینو
  // ==========================================================

  Widget buildReadingDrawer() {
    return Drawer(
      backgroundColor: backgroundColor,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 20),
              child: Text(
                appTitle,
                textAlign: TextAlign.center,
                textDirection: TextDirection.rtl,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  color: highlightColor,
                  fontSize: 22,
                ),
              ),
            ),

            const Divider(color: borderColor),

            ListTile(
              leading: const Icon(
                Icons.home,
                color: goldColor,
              ),
              title: const Text('کور پاڼه'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pop(context);
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.search,
                color: goldColor,
              ),
              title: const Text('د کتاب لټون'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchPage(
                      chapters: widget.allChapters,
                      bookData: {
                        'chapters': widget.allChapters,
                      },
                      selectedChapterId: chapterId,
                    ),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.bookmark,
                color: goldColor,
              ),
              title: const Text('نشانِ مطالعه'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => BookmarksPage(
                      chapters: widget.allChapters,
                    ),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.menu_book,
                color: goldColor,
              ),
              title: const Text('د کتاب لومړني معلومات'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => FrontMatterPage(
                      frontMatter: widget.frontMatter,
                    ),
                  ),
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.info_outline,
                color: goldColor,
              ),
              title: const Text('د کتاب پېژندنه'),
              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const IntroductionPage(),
                  ),
                );
              },
            ),

            const Divider(color: borderColor),

            ListTile(
              leading: const Icon(
                Icons.share,
                color: goldColor,
              ),
              title: const Text('د اپلېکېشن شریکول'),
              onTap: () {
                Navigator.pop(context);

                Share.share(
                  '$appTitle\n$authorName',
                );
              },
            ),

            ListTile(
              leading: const Icon(
                Icons.exit_to_app,
                color: goldColor,
              ),
              title: const Text('له اپلېکېشن څخه وتل'),
              onTap: () {
                SystemNavigator.pop();
              },
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // د مطالعې اصلي پاڼه
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        drawer: buildReadingDrawer(),

        appBar: AppBar(
          title: Text(
            chapterTitle,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          actions: [
            IconButton(
              tooltip: 'لټون',
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => SearchPage(
                      chapters: widget.allChapters,
                      bookData: {
                        'chapters': widget.allChapters,
                      },
                      selectedChapterId: chapterId,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.search),
            ),
          ],
        ),

        body: ListView.builder(
          controller: scrollController,
          padding: const EdgeInsets.all(14),
          itemCount: displayIndices.length,
          itemBuilder: (context, position) {
            final index = displayIndices[position];

            final item = toStringMap(content[index]);

            if (item['type'] == 'question') {
              return buildQuestionCard(index);
            }

            return buildNormalContent(index);
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    saveTimer?.cancel();

    if (scrollController.hasClients) {
      saveReadingPosition();
    }

    scrollController.removeListener(onScroll);
    scrollController.dispose();

    super.dispose();
  }
}

// ============================================================
// د کتاب د لټون پاڼه
// ============================================================

class SearchPage extends StatefulWidget {
  final List<Map<String, dynamic>> chapters;
  final Map<String, dynamic> bookData;
  final int? selectedChapterId;

  const SearchPage({
    super.key,
    required this.chapters,
    required this.bookData,
    this.selectedChapterId,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController =
      TextEditingController();

  String searchScope = 'all';

  int? selectedChapterId;

  List<Map<String, dynamic>> results = [];

  bool hasSearched = false;

  @override
  void initState() {
    super.initState();

    selectedChapterId = widget.selectedChapterId;

    if (widget.selectedChapterId != null) {
      searchScope = 'chapter';
    }
  }

  String getItemText(dynamic rawItem) {
    final item = toStringMap(rawItem);

    return item['text']?.toString() ??
        item['content']?.toString() ??
        item['title']?.toString() ??
        '';
  }

  // ==========================================================
  // د نتیجې لپاره د اړوندې پوښتنې موندل
  // ==========================================================

  int findQuestionIndex(
    List<dynamic> content,
    int contentIndex,
  ) {
    for (int i = contentIndex; i >= 0; i--) {
      final item = toStringMap(content[i]);

      if (item['type'] == 'question') {
        return i;
      }
    }

    return contentIndex;
  }

  // ==========================================================
  // د کتاب په منځپانګه کې لټون
  // ==========================================================

  void performSearch() {
    final query = normalizeSearchText(
      searchController.text,
    );

    if (query.isEmpty) {
      setState(() {
        results = [];
        hasSearched = false;
      });
      return;
    }

    final List<Map<String, dynamic>> found = [];

    for (final chapter in widget.chapters) {
      final chapterId = toInt(chapter['id']);

      if (searchScope == 'chapter' &&
          chapterId != selectedChapterId) {
        continue;
      }

      final rawContent = chapter['content'];

      if (rawContent is! List) continue;

      for (int i = 0; i < rawContent.length; i++) {
        final item = toStringMap(rawContent[i]);

        final text = getItemText(item);

        if (text.isEmpty) continue;

        final normalizedText = normalizeSearchText(text);

        if (!normalizedText.contains(query)) {
          continue;
        }

        final questionIndex = findQuestionIndex(
          rawContent,
          i,
        );

        found.add({
          'chapter': chapter,
          'chapterId': chapterId,
          'chapterTitle': chapter['title']?.toString() ?? '',
          'text': text,
          'contentIndex': i,
          'questionIndex': questionIndex,
          'type': item['type']?.toString() ?? '',
        });
      }
    }

    setState(() {
      results = found;
      hasSearched = true;
    });
  }

  // ==========================================================
  // د لټون د نتیجې پرانیستل
  // ==========================================================

  void openResult(Map<String, dynamic> result) {
    final chapter = toStringMap(result['chapter']);

    final questionIndex = toInt(
      result['questionIndex'],
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapter: chapter,
          allChapters: widget.chapters,
          initialContentIndex: questionIndex,
        ),
      ),
    );
  }

  // ==========================================================
  // د نتیجې کارت
  // ==========================================================

  Widget buildResultCard(
    Map<String, dynamic> result,
  ) {
    return InkWell(
      onTap: () => openResult(result),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: crystalDecoration(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.menu_book_rounded,
                  color: goldColor,
                  size: 19,
                ),

                const SizedBox(width: 8),

                Expanded(
                  child: Text(
                    result['chapterTitle']?.toString() ?? '',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      color: highlightColor,
                      fontFamily: 'BahijTitr',
                      fontSize: 15,
                    ),
                  ),
                ),

                const Icon(
                  Icons.arrow_back_ios_new,
                  color: goldColor,
                  size: 14,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              result['text']?.toString() ?? '',
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.justify,
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: textColor,
                fontSize: 15,
                height: 1.9,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'د خلاصولو لپاره دلته کلیک وکړئ',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: secondaryColor.withOpacity(0.8),
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // د لټون پاڼه
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('د کتاب لټون'),
        ),

        body: ListView(
          padding: const EdgeInsets.all(15),
          children: [
            TextField(
              controller: searchController,
              textDirection: TextDirection.rtl,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => performSearch(),
              decoration: InputDecoration(
                hintText: 'پوښتنه یا عبارت ولټوئ...',
                hintTextDirection: TextDirection.rtl,
                prefixIcon: const Icon(
                  Icons.search,
                  color: goldColor,
                ),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: borderColor,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: const BorderSide(
                    color: borderColor,
                  ),
                ),
              ),
              onChanged: (_) => performSearch(),
            ),

            const SizedBox(height: 15),

            const Text(
              'د لټون ساحه',
              textDirection: TextDirection.rtl,
              style: TextStyle(
                color: highlightColor,
                fontFamily: 'BahijTitr',
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: searchScope,
              dropdownColor: cardColor,
              decoration: InputDecoration(
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'all',
                  child: Text('ټول کتاب'),
                ),
                DropdownMenuItem(
                  value: 'chapter',
                  child: Text('ځانګړی باب'),
                ),
              ],
              onChanged: (value) {
                setState(() {
                  searchScope = value ?? 'all';
                });

                performSearch();
              },
            ),

            if (searchScope == 'chapter') ...[
              const SizedBox(height: 12),

              DropdownButtonFormField<int>(
                value: selectedChapterId,
                isExpanded: true,
                dropdownColor: cardColor,
                decoration: InputDecoration(
                  labelText: 'باب وټاکئ',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                items: widget.chapters.map((chapter) {
                  return DropdownMenuItem<int>(
                    value: toInt(chapter['id']),
                    child: Text(
                      chapter['title']?.toString() ?? '',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedChapterId = value;
                  });

                  performSearch();
                },
              ),
            ],

            const SizedBox(height: 20),

            if (hasSearched) ...[
              Text(
                'د لټون پایلې: ${results.length}',
                textDirection: TextDirection.rtl,
                style: const TextStyle(
                  color: highlightColor,
                  fontFamily: 'BahijTitr',
                  fontSize: 17,
                ),
              ),

              const SizedBox(height: 12),

              if (results.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'ستاسې د لټون مطابق څه ونه موندل شول.',
                    textDirection: TextDirection.rtl,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: secondaryColor,
                    ),
                  ),
                ),

              ...results.map(buildResultCard),
            ] else
              const Padding(
                padding: EdgeInsets.all(20),
                child: Text(
                  'د لټون پایلې دلته ښکاري.',
                  textDirection: TextDirection.rtl,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: secondaryColor,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }
}
// ============================================================
// د نشانِ مطالعې پاڼه
// ============================================================

class BookmarksPage extends StatefulWidget {
  final List<Map<String, dynamic>> chapters;

  const BookmarksPage({
    super.key,
    required this.chapters,
  });

  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  Set<String> bookmarks = {};
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadBookmarks();
  }

  Future<void> loadBookmarks() async {
    final saved = await loadStoredSet(bookmarksKey);

    if (!mounted) return;

    setState(() {
      bookmarks = saved;
      isLoading = false;
    });
  }

  // ==========================================================
  // د نښې اړوند باب او پوښتنه پیدا کول
  // ==========================================================

  Map<String, dynamic>? findBookmark(String savedKey) {
    final parts = savedKey.split('_');

    if (parts.length != 2) return null;

    final chapterId = int.tryParse(parts[0]);
    final itemIndex = int.tryParse(parts[1]);

    if (chapterId == null || itemIndex == null) {
      return null;
    }

    for (final chapter in widget.chapters) {
      if (toInt(chapter['id']) != chapterId) {
        continue;
      }

      final rawContent = chapter['content'];

      if (rawContent is! List ||
          itemIndex < 0 ||
          itemIndex >= rawContent.length) {
        return null;
      }

      final item = toStringMap(rawContent[itemIndex]);

      return {
        'chapter': chapter,
        'chapterId': chapterId,
        'itemIndex': itemIndex,
        'text': item['text']?.toString() ??
            item['content']?.toString() ??
            '',
      };
    }

    return null;
  }

  // ==========================================================
  // د نښې لرې کول
  // ==========================================================

  Future<void> removeBookmark(String key) async {
    setState(() {
      bookmarks.remove(key);
    });

    await saveStoredSet(bookmarksKey, bookmarks);
  }

  // ==========================================================
  // د نښې اړوند ځای ته تلل
  // ==========================================================

  void openBookmark(Map<String, dynamic> bookmark) {
    final chapter = toStringMap(bookmark['chapter']);

    final index = toInt(bookmark['itemIndex']);

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapter: chapter,
          allChapters: widget.chapters,
          initialContentIndex: index,
        ),
      ),
    );
  }

  // ==========================================================
  // د نښې کارت
  // ==========================================================

  Widget buildBookmarkCard(String key) {
    final bookmark = findBookmark(key);

    if (bookmark == null) {
      return const SizedBox.shrink();
    }

    return InkWell(
      onTap: () => openBookmark(bookmark),
      borderRadius: BorderRadius.circular(15),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: crystalDecoration(),
        child: Row(
          children: [
            const Icon(
              Icons.bookmark,
              color: goldColor,
              size: 25,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    toStringMap(bookmark['chapter'])['title']
                            ?.toString() ??
                        '',
                    textDirection: TextDirection.rtl,
                    style: const TextStyle(
                      fontFamily: 'BahijTitr',
                      color: highlightColor,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 7),

                  Text(
                    bookmark['text']?.toString() ?? '',
                    textDirection: TextDirection.rtl,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 14,
                      height: 1.8,
                    ),
                  ),
                ],
              ),
            ),

            IconButton(
              tooltip: 'نښه لرې کړئ',
              onPressed: () => removeBookmark(key),
              icon: const Icon(
                Icons.bookmark_remove_outlined,
                color: secondaryColor,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('نشانِ مطالعه'),
        ),
        body: isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: goldColor,
                ),
              )
            : bookmarks.isEmpty
                ? const Center(
                    child: Text(
                      'تر اوسه مو د مطالعې کومه نښه نه ده ساتلې.',
                      textDirection: TextDirection.rtl,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: secondaryColor,
                        fontSize: 15,
                      ),
                    ),
                  )
                : ListView(
                    padding: const EdgeInsets.all(15),
                    children: [
                      Text(
                        'ستاسې خوندي شوې نښې: ${bookmarks.length}',
                        textDirection: TextDirection.rtl,
                        style: const TextStyle(
                          fontFamily: 'BahijTitr',
                          color: highlightColor,
                          fontSize: 17,
                        ),
                      ),

                      const SizedBox(height: 15),

                      ...bookmarks.map(buildBookmarkCard),
                    ],
                  ),
      ),
    );
  }
}

// ============================================================
// د کتاب د لومړنیو معلوماتو پاڼه
// ============================================================

class FrontMatterPage extends StatelessWidget {
  final List<dynamic> frontMatter;

  const FrontMatterPage({
    super.key,
    required this.frontMatter,
  });

  // ==========================================================
  // د معلوماتو متن ترلاسه کول
  // ==========================================================

  String getText(dynamic value) {
    if (value is String) {
      return value;
    }

    if (value is Map) {
      final item = toStringMap(value);

      return item['text']?.toString() ??
          item['content']?.toString() ??
          item['title']?.toString() ??
          '';
    }

    return value?.toString() ?? '';
  }

  // ==========================================================
  // د معلوماتو کارت
  // ==========================================================

  Widget buildFrontMatterItem(dynamic item) {
    final text = getText(item);

    if (text.trim().isEmpty) {
      return const SizedBox.shrink();
    }

    final map = toStringMap(item);

    final type = map['type']?.toString() ?? '';

    final isHeading = type == 'heading' ||
        type == 'title' ||
        type == 'subheading';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: crystalDecoration(
        highlighted: isHeading,
      ),
      child: Text(
        text,
        textDirection: TextDirection.rtl,
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontFamily: isHeading ? 'BahijTitr' : 'BahijZar',
          color: isHeading ? highlightColor : textColor,
          fontSize: isHeading ? 18 : 15,
          height: 2,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('د کتاب لومړني معلومات'),
        ),
        body: frontMatter.isEmpty
            ? const Center(
                child: Text(
                  'د کتاب لومړني معلومات نشته.',
                  textDirection: TextDirection.rtl,
                  style: TextStyle(
                    color: secondaryColor,
                  ),
                ),
              )
            : ListView(
                padding: const EdgeInsets.all(15),
                children: [
                  ...frontMatter.map(buildFrontMatterItem),
                ],
              ),
      ),
    );
  }
}

// ============================================================
// د کتاب د پېژندنې پاڼه
// ============================================================

class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  // ==========================================================
  // د معلوماتو قطار
  // ==========================================================

  Widget buildInformationRow({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: crystalDecoration(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: goldColor,
            size: 24,
          ),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  title,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: highlightColor,
                    fontFamily: 'BahijTitr',
                    fontSize: 15,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  value,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 15,
                    height: 1.8,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // د موقعیت لینک پرانیستل
  // ==========================================================

  Future<void> openLocation(BuildContext context) async {
    final approved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'د ادارې موقعیت',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: highlightColor,
              fontFamily: 'BahijTitr',
            ),
          ),
          content: const Text(
            'ایا غواړئ د جامعې موقعیت په نقشه کې وګورئ؟',
            textDirection: TextDirection.rtl,
            style: TextStyle(
              color: textColor,
              height: 1.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('نه'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text(
                'هو، پرانیځئ',
                style: TextStyle(
                  color: goldColor,
                ),
              ),
            ),
          ],
        );
      },
    );

    if (approved != true) return;

    final uri = Uri.parse(locationUrl);

    try {
      final launched = await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );

      if (!launched && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'نقشه پرانیستل نشوه.',
              textDirection: TextDirection.rtl,
            ),
          ),
        );
      }
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'د موقعیت په پرانیستلو کې ستونزه رامنځته شوه.',
            textDirection: TextDirection.rtl,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('د کتاب پېژندنه'),
        ),

        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 15),

            Center(
              child: Container(
                width: 105,
                height: 105,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: cardColor,
                  border: Border.all(
                    color: goldColor,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    logoPath,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) {
                      return const Icon(
                        Icons.menu_book_rounded,
                        color: goldColor,
                        size: 50,
                      );
                    },
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              appTitle,
              textDirection: TextDirection.rtl,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'BahijTitr',
                color: highlightColor,
                fontSize: 25,
              ),
            ),

            const SizedBox(height: 25),

            buildInformationRow(
              icon: Icons.person,
              title: 'لیکوال',
              value: 'مولانا محمد اسحاق ملاخیل',
            ),

            buildInformationRow(
              icon: Icons.fact_check_outlined,
              title: 'کتونکی',
              value: 'مفتی رحیم الله احمدي',
            ),

            buildInformationRow(
              icon: Icons.account_balance,
              title: 'خپرندویه اداره',
              value: 'جامعه تعلیم الاسلام، مارکو، ننګرهار',
            ),

            buildInformationRow(
              icon: Icons.design_services,
              title: 'ډیزاینر',
              value: 'رحیم الله احمدي',
            ),

            buildInformationRow(
              icon: Icons.phone,
              title: 'د اړیکې شمېره',
              value: '0775256211',
            ),

            const SizedBox(height: 10),

            InkWell(
              onTap: () => openLocation(context),
              borderRadius: BorderRadius.circular(15),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: goldColor,
                    width: 1.2,
                  ),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.location_on,
                      color: goldColor,
                      size: 26,
                    ),

                    SizedBox(width: 12),

                    Expanded(
                      child: Text(
                        'د جامعې موقعیت په نقشه کې وګورئ',
                        textDirection: TextDirection.rtl,
                        style: TextStyle(
                          color: highlightColor,
                          fontFamily: 'BahijTitr',
                          fontSize: 15,
                        ),
                      ),
                    ),

                    Icon(
                      Icons.open_in_new,
                      color: secondaryColor,
                      size: 19,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            const Center(
              child: Text(
                'الله تعالی دې دا علم د ټولو لپاره ګټور وګرځوي.',
                textDirection: TextDirection.rtl,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 14,
                  height: 2,
                ),
              ),
            ),

            const SizedBox(height: 25),
          ],
        ),
      ),
    );
  }
}
