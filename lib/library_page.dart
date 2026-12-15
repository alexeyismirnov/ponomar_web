import 'package:flutter/material.dart';
import 'package:group_list_view/group_list_view.dart';
import 'package:easy_localization/easy_localization.dart';

import 'book_model.dart';
import 'ebook_model.dart';
import 'custom_list_tile.dart';
import 'book_toc.dart';
import 'extensions.dart';
import 'bible_model.dart';
import 'theme/app_theme.dart';

class LibraryPage extends StatefulWidget {
  @override
  LibraryPageState createState() => LibraryPageState();
}

class LibraryPageState extends State<LibraryPage> {
  final GlobalKey<NavigatorState> _navKey = GlobalKey<NavigatorState>();
  List<List<BookModel>> books = [];
  List<String> sections = [];
  List<IconData> sectionIcons = [];
  bool ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (ready || books.isNotEmpty) return;

    sections.add("Bible");
    sectionIcons.add(Icons.menu_book_outlined);
    books.add([
      OldTestamentModel(context.countryCode),
      NewTestamentModel(context.countryCode),
    ]);

    if (context.languageCode != "zh") {
      sections.add("prayerbook");
      sectionIcons.add(Icons.auto_stories_outlined);
      books.add([
        EbookModel("prayerbook_${context.languageCode}.sqlite"),
      ]);

      sections.add("liturgical_books");
      sectionIcons.add(Icons.church_outlined);
      books.add([
        EbookModel("vigil_${context.languageCode}.sqlite"),
        EbookModel("liturgy_${context.languageCode}.sqlite"),
      ]);
    }

    if (context.languageCode == "ru") {
      sections.add("Разное");
      sectionIcons.add(Icons.folder_outlined);
      books.add([
        EbookModel("taushev.sqlite"),
        EbookModel("zerna.sqlite"),
      ]);
    }

    var futures = <Future>[];
    for (final model in books.expand((e) => e)) {
      futures.add(model.initFuture);
    }

    try {
      Future.wait(futures).then((_) => setState(() => ready = true));
    } catch (e) {
      print(e);
    }
  }

  Widget _bookCover(BuildContext context, String title) {
    final p = context.palette;
    final letter = title.trim().isEmpty ? '?' : title.trim()[0].toUpperCase();

    return Container(
      width: 46,
      height: 60,
      decoration: BoxDecoration(
        color: p.accent.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: p.accent.withValues(alpha: 0.35)),
      ),
      alignment: Alignment.center,
      child: Text(
        letter,
        style: TextStyle(
          fontFamily: displayFont,
          fontWeight: FontWeight.w700,
          fontSize: 26,
          color: p.accent,
        ),
      ),
    );
  }

  Widget getContent() {
    final p = context.palette;

    if (!ready) {
      return const Center(child: CircularProgressIndicator());
    }

    return GroupListView(
      padding: const EdgeInsets.only(top: 4, bottom: 24),
      shrinkWrap: true,
      sectionsCount: sections.length,
      countOfItemInSection: (int section) => books[section].length,
      itemBuilder: (BuildContext context, IndexPath index) {
        final book = books[index.section][index.index];
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 2),
          child: CustomListTile(
            padding: 10,
            reversed: true,
            lang: book.lang,
            leading: _bookCover(context, book.title),
            onTap: () => BookTOC(book).push(context),
            title: book.title,
            subtitle: book.author ?? "",
          ),
        );
      },
      groupHeaderBuilder: (BuildContext context, int section) {
        return Padding(
          padding: const EdgeInsets.only(top: 18, bottom: 6),
          child: Row(
            children: [
              Icon(sectionIcons[section], size: 16, color: p.gold),
              const SizedBox(width: 8),
              Text(
                sections[section].tr().toUpperCase(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: p.muted,
                      letterSpacing: 1.6,
                    ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 1, color: p.border)),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => Divider(height: 1, color: p.border),
      sectionSeparatorBuilder: (context, section) => const SizedBox(height: 4),
    );
  }

  Widget _libraryHome() => SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 860),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: getContent(),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    // Nested navigator keeps book TOC / pages inside the shell's central
    // panel so the sidebar (and bottom nav) stay visible — same as switching
    // to "about us".
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        final nav = _navKey.currentState;
        if (nav != null && nav.canPop()) nav.pop();
      },
      child: Navigator(
        key: _navKey,
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (_) => _libraryHome(),
        ),
      ),
    );
  }
}
