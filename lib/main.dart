import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AqeedahApp());
}

// Golden Emerald Crystal ډیزاین رنګونه
const Color backgroundColor = Color(0xFF102A24);
const Color cardColor = Color(0xFF1C3B32);
const Color goldColor = Color(0xFFD6B45A);
const Color lightGold = Color(0xFFF1D58A);
const Color textColor = Color(0xFFF5F3EA);
const Color secondaryColor = Color(0xFFB8C8BE);
const Color borderColor = Color(0xFF587466);

const String logoPath = 'assets/assets/images/app_logo.png';
const String locationUrl =
    'https://maps.app.goo.gl/4NMEpjqqCbhBidrs5';

class AqeedahApp extends StatelessWidget {
  const AqeedahApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مُدَلَّل صحیح عقیده',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: backgroundColor,
        colorScheme: const ColorScheme.dark(
          primary: goldColor,
          surface: cardColor,
        ),
        fontFamily: 'BahijZar',
        appBarTheme: const AppBarTheme(
          backgroundColor: backgroundColor,
          foregroundColor: lightGold,
          centerTitle: true,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: cardColor,
          hintStyle: const TextStyle(color: secondaryColor),
          prefixIconColor: goldColor,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: borderColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: const BorderSide(color: goldColor, width: 1.5),
          ),
        ),
      ),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomePage(),
    );
  }
}

BoxDecoration crystalDecoration() {
  return BoxDecoration(
    gradient: const LinearGradient(
      begin: Alignment.topRight,
      end: Alignment.bottomLeft,
      colors: [
        Color(0xDD285343),
        Color(0xCC1C3B32),
        Color(0xEE142F28),
      ],
    ),
    borderRadius: BorderRadius.circular(20),
    border: Border.all(
      color: goldColor.withValues(alpha: 0.65),
      width: 1.1,
    ),
    boxShadow: [
      BoxShadow(
        color: goldColor.withValues(alpha: 0.08),
        blurRadius: 16,
        spreadRadius: 1,
      ),
    ],
  );
}

// اصلي پاڼه
class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? bookData;
  bool loading = true;
  String? error;
  int? lastChapterId;
  double lastOffset = 0;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    try {
      final raw = await rootBundle.loadString('book_data.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;
      final prefs = await SharedPreferences.getInstance();

      if (!mounted) return;
      setState(() {
        bookData = data;
        lastChapterId = prefs.getInt('lastChapterId');
        lastOffset = prefs.getDouble('lastOffset') ?? 0;
        loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        error = 'د کتاب معلومات نه شول پرانیستل کېدای.';
        loading = false;
      });
    }
  }

  Future<void> openChapter(
    Map<String, dynamic> chapter, {
    double offset = 0,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ReadingPage(
          chapter: chapter,
          initialOffset: offset,
        ),
      ),
    );

    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    setState(() {
      lastChapterId = prefs.getInt('lastChapterId');
      lastOffset = prefs.getDouble('lastOffset') ?? 0;
    });
  }

  void openSearch() {
    if (bookData == null) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => SearchPage(bookData: bookData!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'مُدَلَّل صحیح عقیده',
          style: TextStyle(
            fontFamily: 'BahijTitr',
            fontSize: 23,
            color: lightGold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'لټون',
            icon: const Icon(Icons.search, color: goldColor),
            onPressed: openSearch,
          ),
          IconButton(
            tooltip: 'د کتاب پېژندنه',
            icon: const Icon(Icons.info_outline, color: goldColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const IntroductionPage(),
                ),
              );
            },
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(color: goldColor),
            )
          : error != null
              ? Center(
                  child: Text(
                    error!,
                    style: const TextStyle(color: textColor),
                  ),
                )
              : buildBookHome(),
    );
  }

  Widget buildBookHome() {
    final parts = bookData!['parts'] as List;
    final chapters = bookData!['chapters'] as List;

    final lastChapter = chapters
        .cast<Map<String, dynamic>>()
        .where((c) => c['id'] == lastChapterId);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: crystalDecoration(),
          child: Column(
            children: [
              Image.asset(
                logoPath,
                height: 125,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => const Icon(
                  Icons.menu_book_rounded,
                  color: goldColor,
                  size: 75,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'مُدَلَّل صحیح عقیده',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  fontSize: 25,
                  color: lightGold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'د کتاب لوستلو لپاره یوه برخه وټاکئ',
                textAlign: TextAlign.center,
                style: TextStyle(color: secondaryColor, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        if (lastChapter.isNotEmpty)
          Card(
            color: cardColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: goldColor),
            ),
            child: ListTile(
              leading: const Icon(
                Icons.history,
                color: goldColor,
                size: 30,
              ),
              title: const Text(
                'له خپل وروستي ځای څخه لوستل',
                style: TextStyle(color: lightGold),
              ),
              subtitle: Text(
                lastChapter.first['title'].toString(),
                style: const TextStyle(color: secondaryColor),
              ),
              trailing: const Icon(
                Icons.arrow_back_ios,
                color: goldColor,
              ),
              onTap: () => openChapter(
                lastChapter.first,
                offset: lastOffset,
              ),
            ),
          ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          style: OutlinedButton.styleFrom(
            foregroundColor: lightGold,
            side: const BorderSide(color: goldColor),
            padding: const EdgeInsets.all(14),
          ),
          icon: const Icon(Icons.article_outlined),
          label: const Text('د کتاب مقدمه او لومړني مطالب'),
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => FrontMatterPage(
                  items: bookData!['front_matter'] as List,
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 22),
        const Text(
          'د کتاب برخې',
          style: TextStyle(
            fontFamily: 'BahijTitr',
            color: lightGold,
            fontSize: 22,
          ),
        ),
        const SizedBox(height: 12),
        ...parts.map((part) {
          final ids = (part['chapter_ids'] as List)
              .map((id) => id as int)
              .toList();

          final partChapters = chapters.where((chapter) {
            return ids.contains(chapter['id']);
          }).toList();

          return Container(
            margin: const EdgeInsets.only(bottom: 13),
            decoration: crystalDecoration(),
            child: ExpansionTile(
              iconColor: goldColor,
              collapsedIconColor: lightGold,
              title: Text(
                part['title'].toString(),
                style: const TextStyle(
                  fontFamily: 'BahijTitr',
                  fontSize: 19,
                  color: lightGold,
                ),
              ),
              children: partChapters.map((chapter) {
                return ListTile(
                  leading: const Icon(
                    Icons.menu_book_rounded,
                    color: goldColor,
                  ),
                  title: Text(
                    chapter['title'].toString(),
                    style: const TextStyle(
                      color: textColor,
                      fontSize: 16,
                    ),
                  ),
                  trailing: const Icon(
                    Icons.arrow_back_ios_new,
                    color: secondaryColor,
                    size: 15,
                  ),
                  onTap: () => openChapter(
                    Map<String, dynamic>.from(chapter),
                  ),
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}

// د لوستلو پاڼه
class ReadingPage extends StatefulWidget {
  final Map<String, dynamic> chapter;
  final double initialOffset;

  const ReadingPage({
    super.key,
    required this.chapter,
    this.initialOffset = 0,
  });

  @override
  State<ReadingPage> createState() => _ReadingPageState();
}

class _ReadingPageState extends State<ReadingPage> {
  late final ScrollController controller;
  late final List<Map<String, dynamic>> content;

  final Set<int> expandedQuickItems = <int>{};
  final Set<String> studiedItems = <String>{};

  Timer? saveTimer;

  String get chapterKey => widget.chapter['id'].toString();

  String studyKey(int index) => '${chapterKey}_$index';

  @override
  void initState() {
    super.initState();

    content = (widget.chapter['content'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    controller = ScrollController(
      initialScrollOffset: widget.initialOffset,
    );

    controller.addListener(scheduleSavePosition);

    loadStudiedItems();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) savePosition();
    });
  }

  Future<void> loadStudiedItems() async {
    final prefs = await SharedPreferences.getInstance();

    final saved = prefs.getStringList('studiedQuestions') ?? [];

    if (!mounted) return;

    setState(() {
      studiedItems
        ..clear()
        ..addAll(saved);
    });
  }

  Future<void> toggleStudied(int index) async {
    final key = studyKey(index);

    setState(() {
      if (studiedItems.contains(key)) {
        studiedItems.remove(key);
      } else {
        studiedItems.add(key);
      }
    });

    final prefs = await SharedPreferences.getInstance();

    await prefs.setStringList(
      'studiedQuestions',
      studiedItems.toList(),
    );
  }

  void scheduleSavePosition() {
    saveTimer?.cancel();

    saveTimer = Timer(
      const Duration(milliseconds: 400),
      savePosition,
    );
  }

  Future<void> savePosition() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      'lastChapterId',
      widget.chapter['id'] as int,
    );

    if (controller.hasClients) {
      await prefs.setDouble(
        'lastOffset',
        controller.offset,
      );
    }
  }

  @override
  void dispose() {
    saveTimer?.cancel();

    if (controller.hasClients) {
      final offset = controller.offset;

      SharedPreferences.getInstance().then((prefs) async {
        await prefs.setInt(
          'lastChapterId',
          widget.chapter['id'] as int,
        );

        await prefs.setDouble('lastOffset', offset);
      });
    }

    controller.removeListener(scheduleSavePosition);
    controller.dispose();

    super.dispose();
  }

  Widget supportingContentCard(Map<String, dynamic> item) {
    final type = item['type']?.toString() ?? '';
    final text = item['text']?.toString() ?? '';

    if (type == 'blank' || text.trim().isEmpty) {
      return const SizedBox(height: 8);
    }

    Color color = textColor;
    double size = 17;

    if (type == 'numbered_item') {
      color = lightGold;
      size = 17;
    } else if (type == 'evidence_or_explanation') {
      color = secondaryColor;
      size = 17;
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: backgroundColor.withValues(alpha: 0.55),
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: borderColor.withValues(alpha: 0.7),
        ),
      ),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontFamily: 'BahijZar',
          fontSize: size,
          height: 2,
          color: color,
        ),
      ),
    );
  }

  Widget questionAnswerCard(
    String question,
    String answer,
    List<Map<String, dynamic>> supportingItems,
    int itemIndex,
  ) {
    final isExpanded = expandedQuickItems.contains(itemIndex);
    final isStudied = studiedItems.contains(studyKey(itemIndex));

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
          colors: isStudied
              ? const [
                  Color(0xFF17352B),
                  Color(0xFF122A23),
                ]
              : const [
                  Color(0xDD285343),
                  Color(0xCC1C3B32),
                  Color(0xEE142F28),
                ],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isStudied
              ? goldColor.withValues(alpha: 0.9)
              : borderColor,
          width: isStudied ? 1.5 : 1,
        ),
        boxShadow: [
          BoxShadow(
            color: goldColor.withValues(
              alpha: isStudied ? 0.12 : 0.06,
            ),
            blurRadius: 14,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // د پوښتنې سر او د مطالعې نښه
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  question,
                  textAlign: TextAlign.justify,
                  style: const TextStyle(
                    fontFamily: 'BahijZar',
                    fontSize: 19,
                    height: 2,
                    fontWeight: FontWeight.bold,
                    color: lightGold,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () => toggleStudied(itemIndex),
                child: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isStudied
                        ? goldColor
                        : backgroundColor.withValues(alpha: 0.7),
                    border: Border.all(
                      color: goldColor,
                      width: 1.2,
                    ),
                  ),
                  child: Icon(
                    Icons.check_rounded,
                    size: 23,
                    color: isStudied
                        ? backgroundColor
                        : secondaryColor,
                  ),
                ),
              ),
            ],
          ),

          // ځواب او اړوند مواد
          if (isExpanded) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 13),
              child: Divider(
                color: goldColor,
                thickness: 0.8,
              ),
            ),

            // د ځواب جلا برخه
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: backgroundColor.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: goldColor.withValues(alpha: 0.4),
                ),
              ),
              child: Text(
                answer,
                textAlign: TextAlign.justify,
                style: const TextStyle(
                  fontFamily: 'BahijZar',
                  fontSize: 18,
                  height: 2,
                  color: textColor,
                ),
              ),
            ),

            // د ځواب وروسته اړوند اصلي مواد
            ...supportingItems.map(supportingContentCard),
          ],

          const SizedBox(height: 8),

          // یوازې د غځولو او راټولولو نښه
          Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(30),
                onTap: () {
                  setState(() {
                    if (isExpanded) {
                      expandedQuickItems.remove(itemIndex);
                    } else {
                      expandedQuickItems.add(itemIndex);
                    }
                  });
                },
                child: Container(
                  width: 42,
                  height: 36,
                  decoration: BoxDecoration(
                    color: backgroundColor.withValues(alpha: 0.65),
                    borderRadius: BorderRadius.circular(25),
                    border: Border.all(
                      color: goldColor.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.keyboard_arrow_down_rounded,
                    color: lightGold,
                    size: 29,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget otherContentCard(Map<String, dynamic> item) {
    final type = item['type']?.toString() ?? '';
    final text = item['text']?.toString() ?? '';

    if (type == 'blank' || text.trim().isEmpty) {
      return const SizedBox(height: 12);
    }

    Color color = textColor;
    double size = 18;

    if (type == 'numbered_item') {
      color = lightGold;
      size = 18;
    } else if (type == 'evidence_or_explanation') {
      color = secondaryColor;
      size = 17;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Text(
        text,
        textAlign: TextAlign.justify,
        style: TextStyle(
          fontFamily: 'BahijZar',
          fontSize: size,
          height: 2,
          color: color,
        ),
      ),
    );
  }

  List<Widget> buildContent() {
    final widgets = <Widget>[];

    int i = 0;

    while (i < content.length) {
      final item = content[i];

      final type = item['type']?.toString() ?? '';

      if (type == 'question' &&
          i + 1 < content.length &&
          content[i + 1]['type'] == 'answer') {
        final question = item['text']?.toString() ?? '';

        final answer =
            content[i + 1]['text']?.toString() ?? '';

        final questionIndex = i;

        final supportingItems = <Map<String, dynamic>>[];

        i += 2;

        // د راتلونکې پوښتنې تر پیل پورې مواد په خپل ترتیب ساتل
        while (i < content.length) {
          final nextType =
              content[i]['type']?.toString() ?? '';

          if (nextType == 'question') {
            break;
          }

          supportingItems.add(content[i]);
          i++;
        }

        widgets.add(
          questionAnswerCard(
            question,
            answer,
            supportingItems,
            questionIndex,
          ),
        );
      } else {
        widgets.add(otherContentCard(item));
        i++;
      }
    }

    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.chapter['title'].toString(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'BahijTitr',
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'لټون',
            icon: const Icon(
              Icons.search,
              color: goldColor,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchPage(
                    bookData: {
                      'chapters': [widget.chapter],
                    },
                    initialChapterId:
                        widget.chapter['id'] as int,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: ListView(
        controller: controller,
        padding: const EdgeInsets.all(16),
        children: buildContent(),
      ),
    );
  }
}
// د کتاب لټون: ټول کتاب یا ځانګړی باب
class SearchPage extends StatefulWidget {
  final Map<String, dynamic> bookData;
  final int? initialChapterId;

  const SearchPage({
    super.key,
    required this.bookData,
    this.initialChapterId,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();
  List<Map<String, dynamic>> results = [];
  String searchScope = 'all';
  int? selectedChapterId;

  List<Map<String, dynamic>> get chapters {
    return (widget.bookData['chapters'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    if (widget.initialChapterId != null) {
      searchScope = 'chapter';
      selectedChapterId = widget.initialChapterId;
    }
  }

  void search() {
    final query = searchController.text.trim().toLowerCase();
    final found = <Map<String, dynamic>>[];

    if (query.isNotEmpty) {
      final selectedChapters = searchScope == 'all'
          ? chapters
          : chapters
              .where((chapter) => chapter['id'] == selectedChapterId)
              .toList();

      for (final chapter in selectedChapters) {
        final items = chapter['content'] as List;
        for (final item in items) {
          final text = item['text']?.toString() ?? '';
          if (text.toLowerCase().contains(query)) {
            found.add({
              'chapter': chapter,
              'text': text,
            });
          }
        }
      }
    }

    setState(() => results = found);
  }

  void changeScope(String? value) {
    if (value == null) return;
    setState(() {
      searchScope = value;
      results = [];
    });
    search();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د کتاب لټون')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: searchScope,
                  decoration: const InputDecoration(
                    labelText: 'د لټون ساحه',
                    labelStyle: TextStyle(color: lightGold),
                  ),
                  dropdownColor: cardColor,
                  items: const [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text('ټوله کتاب'),
                    ),
                    DropdownMenuItem(
                      value: 'chapter',
                      child: Text('ځانګړی باب'),
                    ),
                  ],
                  onChanged: changeScope,
                ),
                if (searchScope == 'chapter') ...[
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: chapters.any(
                      (chapter) =>
                          chapter['id'] == selectedChapterId,
                    )
                        ? selectedChapterId
                        : null,
                    isExpanded: true,
                    decoration: const InputDecoration(
                      labelText: 'باب وټاکئ',
                      labelStyle: TextStyle(color: lightGold),
                    ),
                    dropdownColor: cardColor,
                    items: chapters.map((chapter) {
                      return DropdownMenuItem<int>(
                        value: chapter['id'] as int,
                        child: Text(
                          chapter['title'].toString(),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedChapterId = value;
                        results = [];
                      });
                      search();
                    },
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: searchController,
                  onChanged: (_) => search(),
                  decoration: InputDecoration(
                    hintText: 'پوښتنه یا ځواب ولټوئ...',
                    prefixIcon: const Icon(
                      Icons.search,
                      color: goldColor,
                    ),
                    suffixIcon: IconButton(
                      icon: const Icon(
                        Icons.clear,
                        color: secondaryColor,
                      ),
                      onPressed: () {
                        searchController.clear();
                        search();
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: results.isEmpty
                ? const Center(
                    child: Text(
                      'د لټون پایلې دلته ښکاري.',
                      style: TextStyle(color: secondaryColor),
                    ),
                  )
                : ListView.builder(
                    itemCount: results.length,
                    itemBuilder: (_, index) {
                      final result = results[index];
                      return Card(
                        color: cardColor,
                        margin: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        child: ListTile(
                          title: Text(
                            result['chapter']['title'].toString(),
                            style: const TextStyle(color: lightGold),
                          ),
                          subtitle: Text(
                            result['text'].toString(),
                            maxLines: 4,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: textColor),
                          ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => ReadingPage(
                                  chapter: Map<String, dynamic>.from(
                                    result['chapter'],
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

// د کتاب د لومړنیو مطالبو پاڼه
class FrontMatterPage extends StatelessWidget {
  final List items;

  const FrontMatterPage({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د کتاب لومړني مطالب')),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: items.length,
        itemBuilder: (_, index) {
          final item = items[index] as Map<String, dynamic>;
          final text = item['text']?.toString() ?? '';

          if (item['type'] == 'blank' || text.trim().isEmpty) {
            return const SizedBox(height: 12);
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 14),
            child: Text(
              text,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                color: textColor,
                fontSize: 18,
                height: 2,
              ),
            ),
          );
        },
      ),
    );
  }
}

// د اپلیکیشن پېژندنه
class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  Future<void> openLocation(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'د جامعې موقعیت',
            style: TextStyle(color: lightGold),
          ),
          content: const Text(
            'ایا غواړئ د جامعې موقعیت په Google Maps کې پرانیزئ؟',
            style: TextStyle(color: textColor, height: 1.8),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'نه',
                style: TextStyle(color: secondaryColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: goldColor,
                foregroundColor: backgroundColor,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('هو، پرانیزئ'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      final opened = await launchUrl(
        Uri.parse(locationUrl),
        mode: LaunchMode.externalApplication,
      );

      if (!opened && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Google Maps پرانیستل نه شول.'),
            backgroundColor: cardColor,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('د نقشې په پرانیستلو کې ستونزه رامنځته شوه.'),
          backgroundColor: cardColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('د اپلیکیشن پېژندنه')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: crystalDecoration(),
            child: Column(
              children: [
                Image.asset(
                  logoPath,
                  height: 140,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.menu_book,
                    color: goldColor,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'مُدَلَّل صحیح عقیده',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontFamily: 'BahijTitr',
                    fontSize: 25,
                    color: lightGold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          infoRow('مصنف', 'مولانا محمد اسحاق ملاخیل'),
          infoRow('نظرِ ثاني', 'مفتي رحیم الله احمدي'),
          infoRow('ناشر', 'جامعه تعلیم الاسلام، مارکو، ننګرهار'),
          infoRow('د اپلیکیشن ډیزاین', 'رحیم الله احمدي'),
          infoRow('د اړیکې شمېره', '0775256211'),
          const SizedBox(height: 18),
          const Text(
            'د جامعې موقعیت',
            style: TextStyle(
              fontFamily: 'BahijTitr',
              fontSize: 20,
              color: lightGold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: crystalDecoration(),
            child: const Row(
              children: [
                Icon(Icons.location_on, color: goldColor, size: 30),
                SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'جامعه تعلیم الاسلام، مارکو، ننګرهار',
                    style: TextStyle(color: textColor, fontSize: 17),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              foregroundColor: lightGold,
              side: const BorderSide(color: goldColor),
              padding: const EdgeInsets.all(15),
            ),
            onPressed: () => openLocation(context),
            icon: const Icon(Icons.map_outlined, color: goldColor),
            label: const Text('په Google Maps کې موقعیت وګورئ'),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: crystalDecoration(),
            child: const Text(
              'له دې اپلیکیشن څخه د استفادې پر مهال د خپلو ښوونکو، والدینو او ټولو خیر غوښتونکو لپاره دعا وکړئ. ستاسو نظرونه او وړاندیزونه زموږ لپاره ارزښت لري.',
              textAlign: TextAlign.justify,
              style: TextStyle(
                color: secondaryColor,
                fontSize: 17,
                height: 2,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget infoRow(String title, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(15),
      decoration: crystalDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: const TextStyle(color: goldColor, fontSize: 16),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(color: textColor, fontSize: 18),
          ),
        ],
      ),
    );
  }
}
