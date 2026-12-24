import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AqeedahApp());
}

// د Golden Emerald Crystal ډیزاین رنګونه
const Color backgroundColor = Color(0xFF102A24);
const Color cardColor = Color(0xFF1C3B32);
const Color goldColor = Color(0xFFD6B45A);
const Color lightGold = Color(0xFFF1D58A);
const Color textColor = Color(0xFFF5F3EA);
const Color secondaryColor = Color(0xFFB8C8BE);
const Color borderColor = Color(0xFF587466);

const String logoPath = 'assets/images/app_logo.png';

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
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: HomePage(),
      ),
    );
  }
}

// د کریسټال کارت ډیزاین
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
            onPressed: () {
              if (bookData == null) return;
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => SearchPage(bookData: bookData!),
                ),
              );
            },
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

    final lastChapter = chapters.cast<Map<String, dynamic>>().where(
      (c) => c['id'] == lastChapterId,
    );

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
                style: TextStyle(
                  color: secondaryColor,
                  fontSize: 16,
                ),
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
  List<Map<String, dynamic>> content = [];

  @override
  void initState() {
    super.initState();

    content = (widget.chapter['content'] as List)
        .map((e) => Map<String, dynamic>.from(e))
        .toList();

    controller = ScrollController(
      initialScrollOffset: widget.initialOffset,
    );

    controller.addListener(savePosition);
  }

  Future<void> savePosition() async {
    if (!controller.hasClients) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setInt(
      'lastChapterId',
      widget.chapter['id'] as int,
    );

    await prefs.setDouble(
      'lastOffset',
      controller.offset,
    );
  }

  @override
  void dispose() {
    controller.removeListener(savePosition);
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
        content: Text('کاپي شو.'),
        backgroundColor: cardColor,
      ),
    );
  }

  Widget questionAnswerCard(String question, String answer) {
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
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: IconButton(
              tooltip: 'کاپي',
              icon: const Icon(
                Icons.copy_rounded,
                color: goldColor,
              ),
              onPressed: () => copyText(question, answer),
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
    FontWeight weight = FontWeight.normal;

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
          fontWeight: weight,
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

      // پوښتنه او ورپسې ځواب په یوه کارت کې
      if (type == 'question' &&
          i + 1 < content.length &&
          content[i + 1]['type'] == 'answer') {
        widgets.add(
          questionAnswerCard(
            item['text']?.toString() ?? '',
            content[i + 1]['text']?.toString() ?? '',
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
            tooltip: 'لټون',
            icon: const Icon(Icons.search, color: goldColor),
            onPressed: () {
              final data = content
                  .map((e) => e['text']?.toString() ?? '')
                  .join('\n');

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChapterSearchPage(
                    chapterTitle: widget.chapter['title'].toString(),
                    content: content,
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

// د ټول کتاب لټون
class SearchPage extends StatefulWidget {
  final Map<String, dynamic> bookData;

  const SearchPage({
    super.key,
    required this.bookData,
  });

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController searchController = TextEditingController();

  List<Map<String, dynamic>> results = [];

  void search() {
    final query = searchController.text.trim().toLowerCase();
    final chapters = widget.bookData['chapters'] as List;

    final found = <Map<String, dynamic>>[];

    if (query.isNotEmpty) {
      for (final chapter in chapters) {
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

    setState(() {
      results = found;
    });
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
            child: TextField(
              controller: searchController,
              onChanged: (_) => search(),
              decoration: InputDecoration(
                hintText: 'پوښتنه یا ځواب ولټوئ...',
                prefixIcon: const Icon(
                  Icons.search,
                  color: goldColor,
                ),
                filled: true,
                fillColor: cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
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

// د ځانګړي باب لټون
class ChapterSearchPage extends StatefulWidget {
  final String chapterTitle;
  final List<Map<String, dynamic>> content;

  const ChapterSearchPage({
    super.key,
    required this.chapterTitle,
    required this.content,
  });

  @override
  State<ChapterSearchPage> createState() => _ChapterSearchPageState();
}

class _ChapterSearchPageState extends State<ChapterSearchPage> {
  final TextEditingController controller = TextEditingController();
  List<Map<String, dynamic>> results = [];

  void search() {
    final q = controller.text.trim().toLowerCase();

    setState(() {
      results = widget.content.where((item) {
        return (item['text']?.toString() ?? '')
            .toLowerCase()
            .contains(q);
      }).toList();
    });
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.chapterTitle)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(14),
            child: TextField(
              controller: controller,
              onChanged: (_) => search(),
              decoration: const InputDecoration(
                hintText: 'په دې باب کې لټون...',
                prefixIcon: Icon(Icons.search, color: goldColor),
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: results.length,
              itemBuilder: (_, index) {
                final item = results[index];

                return Card(
                  color: cardColor,
                  child: Padding(
                    padding: const EdgeInsets.all(15),
                    child: Text(
                      item['text'].toString(),
                      style: const TextStyle(
                        color: textColor,
                        height: 2,
                      ),
                    ),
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
                  errorBuilder: (_, __, ___) => const Icon(
                    Icons.menu_book,
                    color: goldColor,
                    size: 80,
                  ),
                ),
                const SizedBox(height: 15),
                const Text(
                  'مُدَلَّل صحیح عقیده',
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
          const SizedBox(height: 8),
          SelectableText(
            'https://maps.app.goo.gl/4NMEpjqqCbhBidrs5',
            style: const TextStyle(color: secondaryColor),
          ),
          const SizedBox(height: 12),
          const Text(
            'د نقشې لینک کاپي کړئ او په Google Maps کې یې پرانیزئ.',
            style: TextStyle(color: secondaryColor),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () async {
              await Clipboard.setData(
                const ClipboardData(
                  text: 'https://maps.app.goo.gl/4NMEpjqqCbhBidrs5',
                ),
              );

              if (!context.mounted) return;

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('د نقشې لینک کاپي شو.')),
              );
            },
            icon: const Icon(Icons.location_on, color: goldColor),
            label: const Text('د نقشې لینک کاپي کړئ'),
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: goldColor,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            value,
            style: const TextStyle(
              color: textColor,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
