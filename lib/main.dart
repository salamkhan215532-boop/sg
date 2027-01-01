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

// Golden Emerald Crystal Ú‰ÛŒØ²Ø§ÛŒÙ† Ø±Ù†Ú«ÙˆÙ†Ù‡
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
      title: 'Ù…ÙØ¯ÙŽÙ„Ù‘ÙŽÙ„ ØµØ­ÛŒØ­ Ø¹Ù‚ÛŒØ¯Ù‡',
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

// Ø§ØµÙ„ÙŠ Ù¾Ø§Ú¼Ù‡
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
        error = 'Ø¯ Ú©ØªØ§Ø¨ Ù…Ø¹Ù„ÙˆÙ…Ø§Øª Ù†Ù‡ Ø´ÙˆÙ„ Ù¾Ø±Ø§Ù†ÛŒØ³ØªÙ„ Ú©ÛØ¯Ø§ÛŒ.';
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
          'Ù…ÙØ¯ÙŽÙ„Ù‘ÙŽÙ„ ØµØ­ÛŒØ­ Ø¹Ù‚ÛŒØ¯Ù‡',
          style: TextStyle(
            fontFamily: 'BahijTitr',
            fontSize: 23,
            color: lightGold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Ù„Ù¼ÙˆÙ†',
            icon: const Icon(Icons.search, color: goldColor),
            onPressed: openSearch,
          ),
          IconButton(
            tooltip: 'Ø¯ Ú©ØªØ§Ø¨ Ù¾ÛÚ˜Ù†Ø¯Ù†Ù‡',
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
                'Ù…ÙØ¯ÙŽÙ„Ù‘ÙŽÙ„ ØµØ­ÛŒØ­ Ø¹Ù‚ÛŒØ¯Ù‡',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  fontSize: 25,
                  color: lightGold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Ø¯ Ú©ØªØ§Ø¨ Ù„ÙˆØ³ØªÙ„Ùˆ Ù„Ù¾Ø§Ø±Ù‡ ÛŒÙˆÙ‡ Ø¨Ø±Ø®Ù‡ ÙˆÙ¼Ø§Ú©Ø¦',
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
                'Ù„Ù‡ Ø®Ù¾Ù„ ÙˆØ±ÙˆØ³ØªÙŠ ÚØ§ÛŒ Ú…Ø®Ù‡ Ù„ÙˆØ³ØªÙ„',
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
          label: const Text('Ø¯ Ú©ØªØ§Ø¨ Ù…Ù‚Ø¯Ù…Ù‡ Ø§Ùˆ Ù„ÙˆÙ…Ú“Ù†ÙŠ Ù…Ø·Ø§Ù„Ø¨'),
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
          'Ø¯ Ú©ØªØ§Ø¨ Ø¨Ø±Ø®Û',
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

// Ø¯ Ù„ÙˆØ³ØªÙ„Ùˆ Ù¾Ø§Ú¼Ù‡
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
  Timer? saveTimer;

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

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) savePosition();
    });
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
      await prefs.setDouble('lastOffset', controller.offset);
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

  Future<void> copyText(String question, String answer) async {
    await Clipboard.setData(
      ClipboardData(text: '$question\n\n$answer'),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ú©Ø§Ù¾ÙŠ Ø´Ùˆ.'),
        backgroundColor: cardColor,
      ),
    );
  }

  Widget questionAnswerCard(
    String question,
    String answer,
    int itemIndex,
  ) {
    final isExpanded = expandedQuickItems.contains(itemIndex);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 18),
      padding: const EdgeInsets.all(17),
      decoration: crystalDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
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
          if (isExpanded) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Divider(color: goldColor),
            ),
            Text(
              answer,
              textAlign: TextAlign.justify,
              style: const TextStyle(
                fontFamily: 'BahijZar',
                fontSize: 18,
                height: 2,
                color: textColor,
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: lightGold,
                  side: const BorderSide(color: goldColor),
                  visualDensity: VisualDensity.compact,
                ),
                onPressed: () {
                  setState(() {
                    if (isExpanded) {
                      expandedQuickItems.remove(itemIndex);
                    } else {
                      expandedQuickItems.add(itemIndex);
                    }
                  });
                },
                icon: Icon(
                  isExpanded
                      ? Icons.visibility_off_outlined
                      : Icons.flash_on_rounded,
                  size: 18,
                ),
                label: Text(isExpanded ? 'Ø¨Ù†Ø¯ÙˆÙ„' : 'Ú†Ù¼Ú©'),
              ),
              IconButton(
                tooltip: 'Ú©Ø§Ù¾ÙŠ',
                icon: const Icon(
                  Icons.copy_rounded,
                  color: goldColor,
                ),
                onPressed: () => copyText(question, answer),
              ),
            ],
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

    for (int i = 0; i < content.length; i++) {
      final item = content[i];
      final type = item['type']?.toString() ?? '';

      if (type == 'question' &&
          i + 1 < content.length &&
          content[i + 1]['type'] == 'answer') {
        widgets.add(
          questionAnswerCard(
            item['text']?.toString() ?? '',
            content[i + 1]['text']?.toString() ?? '',
            i,
          ),
        );
        i++;
      } else {
        widgets.add(otherContentCard(item));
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
            tooltip: 'Ù„Ù¼ÙˆÙ†',
            icon: const Icon(Icons.search, color: goldColor),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchPage(
                    bookData: {
                      'chapters': [widget.chapter],
                    },
                    initialChapterId: widget.chapter['id'] as int,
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

// Ø¯ Ú©ØªØ§Ø¨ Ù„Ù¼ÙˆÙ†: Ù¼ÙˆÙ„ Ú©ØªØ§Ø¨ ÛŒØ§ ÚØ§Ù†Ú«Ú“ÛŒ Ø¨Ø§Ø¨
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
      appBar: AppBar(title: const Text('Ø¯ Ú©ØªØ§Ø¨ Ù„Ù¼ÙˆÙ†')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                DropdownButtonFormField<String>(
                  value: searchScope,
                  decoration: const InputDecoration(
                    labelText: 'Ø¯ Ù„Ù¼ÙˆÙ† Ø³Ø§Ø­Ù‡',
                    labelStyle: TextStyle(color: lightGold),
                  ),
                  dropdownColor: cardColor,
                  items: const [
                    DropdownMenuItem(
                      value: 'all',
                      child: Text('Ù¼ÙˆÙ„Ù‡ Ú©ØªØ§Ø¨'),
                    ),
                    DropdownMenuItem(
                      value: 'chapter',
                      child: Text('ÚØ§Ù†Ú«Ú“ÛŒ Ø¨Ø§Ø¨'),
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
                      labelText: 'Ø¨Ø§Ø¨ ÙˆÙ¼Ø§Ú©Ø¦',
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
                    hintText: 'Ù¾ÙˆÚšØªÙ†Ù‡ ÛŒØ§ ÚÙˆØ§Ø¨ ÙˆÙ„Ù¼ÙˆØ¦...',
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
                      'Ø¯ Ù„Ù¼ÙˆÙ† Ù¾Ø§ÛŒÙ„Û Ø¯Ù„ØªÙ‡ ÚšÚ©Ø§Ø±ÙŠ.',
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

// Ø¯ Ú©ØªØ§Ø¨ Ø¯ Ù„ÙˆÙ…Ú“Ù†ÛŒÙˆ Ù…Ø·Ø§Ù„Ø¨Ùˆ Ù¾Ø§Ú¼Ù‡
class FrontMatterPage extends StatelessWidget {
  final List items;

  const FrontMatterPage({
    super.key,
    required this.items,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ø¯ Ú©ØªØ§Ø¨ Ù„ÙˆÙ…Ú“Ù†ÙŠ Ù…Ø·Ø§Ù„Ø¨')),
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

// Ø¯ Ø§Ù¾Ù„ÛŒÚ©ÛŒØ´Ù† Ù¾ÛÚ˜Ù†Ø¯Ù†Ù‡
class IntroductionPage extends StatelessWidget {
  const IntroductionPage({super.key});

  Future<void> openLocation(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: cardColor,
          title: const Text(
            'Ø¯ Ø¬Ø§Ù…Ø¹Û Ù…ÙˆÙ‚Ø¹ÛŒØª',
            style: TextStyle(color: lightGold),
          ),
          content: const Text(
            'Ø§ÛŒØ§ ØºÙˆØ§Ú“Ø¦ Ø¯ Ø¬Ø§Ù…Ø¹Û Ù…ÙˆÙ‚Ø¹ÛŒØª Ù¾Ù‡ Google Maps Ú©Û Ù¾Ø±Ø§Ù†ÛŒØ²Ø¦ØŸ',
            style: TextStyle(color: textColor, height: 1.8),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Ù†Ù‡',
                style: TextStyle(color: secondaryColor),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: goldColor,
                foregroundColor: backgroundColor,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Ù‡ÙˆØŒ Ù¾Ø±Ø§Ù†ÛŒØ²Ø¦'),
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
            content: Text('Google Maps Ù¾Ø±Ø§Ù†ÛŒØ³ØªÙ„ Ù†Ù‡ Ø´ÙˆÙ„.'),
            backgroundColor: cardColor,
          ),
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ø¯ Ù†Ù‚Ø´Û Ù¾Ù‡ Ù¾Ø±Ø§Ù†ÛŒØ³ØªÙ„Ùˆ Ú©Û Ø³ØªÙˆÙ†Ø²Ù‡ Ø±Ø§Ù…Ù†ÚØªÙ‡ Ø´ÙˆÙ‡.'),
          backgroundColor: cardColor,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ø¯ Ø§Ù¾Ù„ÛŒÚ©ÛŒØ´Ù† Ù¾ÛÚ˜Ù†Ø¯Ù†Ù‡')),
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
                  'Ù…ÙØ¯ÙŽÙ„Ù‘ÙŽÙ„ ØµØ­ÛŒØ­ Ø¹Ù‚ÛŒØ¯Ù‡',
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
          infoRow('Ù…ØµÙ†Ù', 'Ù…ÙˆÙ„Ø§Ù†Ø§ Ù…Ø­Ù…Ø¯ Ø§Ø³Ø­Ø§Ù‚ Ù…Ù„Ø§Ø®ÛŒÙ„'),
          infoRow('Ù†Ø¸Ø±Ù Ø«Ø§Ù†ÙŠ', 'Ù…ÙØªÙŠ Ø±Ø­ÛŒÙ… Ø§Ù„Ù„Ù‡ Ø§Ø­Ù…Ø¯ÙŠ'),
          infoRow('Ù†Ø§Ø´Ø±', 'Ø¬Ø§Ù…Ø¹Ù‡ ØªØ¹Ù„ÛŒÙ… Ø§Ù„Ø§Ø³Ù„Ø§Ù…ØŒ Ù…Ø§Ø±Ú©ÙˆØŒ Ù†Ù†Ú«Ø±Ù‡Ø§Ø±'),
          infoRow('Ø¯ Ø§Ù¾Ù„ÛŒÚ©ÛŒØ´Ù† Ú‰ÛŒØ²Ø§ÛŒÙ†', 'Ø±Ø­ÛŒÙ… Ø§Ù„Ù„Ù‡ Ø§Ø­Ù…Ø¯ÙŠ'),
          infoRow('Ø¯ Ø§Ú“ÛŒÚ©Û Ø´Ù…ÛØ±Ù‡', '0775256211'),
          const SizedBox(height: 18),
          const Text(
            'Ø¯ Ø¬Ø§Ù…Ø¹Û Ù…ÙˆÙ‚Ø¹ÛŒØª',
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
                    'Ø¬Ø§Ù…Ø¹Ù‡ ØªØ¹Ù„ÛŒÙ… Ø§Ù„Ø§Ø³Ù„Ø§Ù…ØŒ Ù…Ø§Ø±Ú©ÙˆØŒ Ù†Ù†Ú«Ø±Ù‡Ø§Ø±',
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
            label: const Text('Ù¾Ù‡ Google Maps Ú©Û Ù…ÙˆÙ‚Ø¹ÛŒØª ÙˆÚ«ÙˆØ±Ø¦'),
          ),
          const SizedBox(height: 25),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: crystalDecoration(),
            child: const Text(
              'Ù„Ù‡ Ø¯Û Ø§Ù¾Ù„ÛŒÚ©ÛŒØ´Ù† Ú…Ø®Ù‡ Ø¯ Ø§Ø³ØªÙØ§Ø¯Û Ù¾Ø± Ù…Ù‡Ø§Ù„ Ø¯ Ø®Ù¾Ù„Ùˆ ÚšÙˆÙˆÙ†Ú©ÙˆØŒ ÙˆØ§Ù„Ø¯ÛŒÙ†Ùˆ Ø§Ùˆ Ù¼ÙˆÙ„Ùˆ Ø®ÛŒØ± ØºÙˆÚšØªÙˆÙ†Ú©Ùˆ Ù„Ù¾Ø§Ø±Ù‡ Ø¯Ø¹Ø§ ÙˆÚ©Ú“Ø¦. Ø³ØªØ§Ø³Ùˆ Ù†Ø¸Ø±ÙˆÙ†Ù‡ Ø§Ùˆ ÙˆÚ“Ø§Ù†Ø¯ÛŒØ²ÙˆÙ†Ù‡ Ø²Ù…ÙˆÚ– Ù„Ù¾Ø§Ø±Ù‡ Ø§Ø±Ø²ÚšØª Ù„Ø±ÙŠ.',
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
