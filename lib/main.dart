import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AqeedahApp());
}

const Color backgroundColor = Color(0xFF111318);
const Color cardColor = Color(0xFF202630);
const Color goldColor = Color(0xFFD4AF37);
const Color lightGold = Color(0xFFF5D982);
const Color textColor = Color(0xFFF4F4F4);
const Color secondaryColor = Color(0xFFAEB5C0);
const Color borderColor = Color(0xFF414956);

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

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Map<String, dynamic>? bookData;
  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadBook();
  }

  Future<void> loadBook() async {
    try {
      final String raw =
          await rootBundle.loadString('book_data.json');
      final data = jsonDecode(raw) as Map<String, dynamic>;

      if (!mounted) return;

      setState(() {
        bookData = data;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'مُدَلَّل صحیح عقیده',
          style: TextStyle(
            fontFamily: 'BahijTitr',
            color: lightGold,
            fontSize: 23,
          ),
        ),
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: goldColor, width: 1.2),
          ),
          child: const Column(
            children: [
              Icon(
                Icons.menu_book_rounded,
                color: goldColor,
                size: 48,
              ),
              SizedBox(height: 12),
              Text(
                'مُدَلَّل صحیح عقیده',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: 'BahijTitr',
                  fontSize: 25,
                  color: lightGold,
                ),
              ),
              SizedBox(height: 8),
              Text(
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
        const SizedBox(height: 22),
        const Text(
          'د کتاب برخې',
          style: TextStyle(
            fontFamily: 'BahijTitr',
            color: lightGold,
            fontSize: 21,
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
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: borderColor),
            ),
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
                    Icons.menu_book,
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
                    size: 16,
                  ),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ReadingPage(
                          chapter: chapter,
                        ),
                      ),
                    );
                  },
                );
              }).toList(),
            ),
          );
        }),
      ],
    );
  }
}

class ReadingPage extends StatelessWidget {
  final Map<String, dynamic> chapter;

  const ReadingPage({
    super.key,
    required this.chapter,
  });

  @override
  Widget build(BuildContext context) {
    final content = chapter['content'] as List;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          chapter['title'].toString(),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'BahijTitr',
            fontSize: 18,
          ),
        ),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: content.length,
        itemBuilder: (context, index) {
          final item = content[index] as Map<String, dynamic>;
          final type = item['type']?.toString() ?? '';
          final text = item['text']?.toString() ?? '';

          if (type == 'blank' || text.trim().isEmpty) {
            return const SizedBox(height: 12);
          }

          Color itemColor = textColor;
          Color? boxColor;
          double fontSize = 18;
          FontWeight weight = FontWeight.normal;
          String font = 'BahijZar';

          if (type == 'question') {
            itemColor = lightGold;
            boxColor = cardColor;
            fontSize = 19;
            weight = FontWeight.bold;
          } else if (type == 'answer') {
            itemColor = textColor;
            boxColor = const Color(0xFF252D20);
            fontSize = 18;
          } else if (type == 'evidence_or_explanation') {
            itemColor = secondaryColor;
            fontSize = 17;
          } else if (type == 'numbered_item') {
            itemColor = lightGold;
            fontSize = 18;
          }

          if (type == 'question' || type == 'answer') {
            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: boxColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                text,
                textAlign: TextAlign.justify,
                style: TextStyle(
                  fontFamily: font,
                  fontSize: fontSize,
                  height: 1.9,
                  fontWeight: weight,
                  color: itemColor,
                ),
              ),
            );
          }

          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Text(
              text,
              textAlign: TextAlign.justify,
              style: TextStyle(
                fontFamily: font,
                fontSize: fontSize,
                height: 2,
                color: itemColor,
              ),
            ),
          );
        },
      ),
    );
  }
}
