import 'package:flutter/material.dart';

import 'package:flutter_html/flutter_html.dart';
import 'package:flutter_html_svg/flutter_html_svg.dart';

import 'package:html/dom.dart' as dom;
import 'package:html/parser.dart' as html_parser;

import 'book_model.dart';
import 'config_param.dart';
import 'extensions.dart';

class PopupComment extends StatelessWidget {
  final String text;

  const PopupComment(this.text);

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
        contentPadding: const EdgeInsets.all(10.0),
        insetPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        content: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.pop(context),
            child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 340, minWidth: 240, maxHeight: 340),
                child: SelectionArea(
                    child: SingleChildScrollView(child: BookCellText(text))))));
  }
}

class BookCellText extends StatelessWidget {
  final String text;

  const BookCellText(this.text);

  /// Split plain text into paragraphs for virtualized scrolling.
  static List<String> splitParagraphs(String text) {
    final parts = text
        .split(RegExp(r'\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return parts.isEmpty ? [text] : parts;
  }

  @override
  Widget build(BuildContext context) => Text(text,
      style: Theme.of(context)
          .textTheme
          .bodyLarge!
          .copyWith(fontSize: ConfigParam.fontSize.val()));
}

class BookCellHTML extends StatelessWidget {
  final String _text;
  final BookModel model;
  const BookCellHTML(this._text, this.model);

  static const _commentSvg = """
    <svg id="Layer_1"  viewBox="0 0 24 24" >
    <g transform="scale(0.5)">
    <path style="fill: red" clip-rule="evenodd" d="M37,47H11c-2.209,0-4-1.791-4-4V5c0-2.209,1.791-4,4-4h18.973  c0.002,0,0.005,0,0.007,0h0.02H30c0.32,0,0.593,0.161,0.776,0.395l9.829,9.829C40.84,11.407,41,11.68,41,12l0,0v0.021  c0,0.002,0,0.003,0,0.005V43C41,45.209,39.209,47,37,47z M31,4.381V11h6.619L31,4.381z M39,13h-9c-0.553,0-1-0.448-1-1V3H11  C9.896,3,9,3.896,9,5v38c0,1.104,0.896,2,2,2h26c1.104,0,2-0.896,2-2V13z M33,39H15c-0.553,0-1-0.447-1-1c0-0.552,0.447-1,1-1h18  c0.553,0,1,0.448,1,1C34,38.553,33.553,39,33,39z M33,31H15c-0.553,0-1-0.447-1-1c0-0.552,0.447-1,1-1h18c0.553,0,1,0.448,1,1  C34,30.553,33.553,31,33,31z M33,23H15c-0.553,0-1-0.447-1-1c0-0.552,0.447-1,1-1h18c0.553,0,1,0.448,1,1C34,22.553,33.553,23,33,23  z" fill-rule="evenodd"/>
    </g>
    </svg>
    """;

  static const _blockTags = {
    'p',
    'div',
    'h1',
    'h2',
    'h3',
    'h4',
    'h5',
    'h6',
    'ul',
    'ol',
    'li',
    'table',
    'blockquote',
    'hr',
    'pre',
    'section',
    'article',
  };

  /// Expand comment markers, then split into top-level blocks for a SliverList.
  ///
  /// Liturgy HTML often starts a section with inline nodes
  /// (`<span class="author">…</span> spoken text`) before the first `<p>`.
  /// Walking only `Element` children dropped those text nodes and made
  /// subsections look empty/incomplete — keep inline runs together.
  static List<String> prepareBlocks(String raw) {
    final withComments = raw.replaceAllMapped(
        RegExp(r'comment_(\d+)', caseSensitive: false),
        (Match m) => "&nbsp;<a href=\"comment://${m[1]}\">$_commentSvg</a>&nbsp;");

    final document = html_parser.parse(withComments);
    dom.Element? root = document.body;
    if (root == null) return [withComments];

    while (root!.children.length == 1 && root.children.first.localName == 'div') {
      root = root.children.first;
    }

    final blocks = <String>[];
    final buffer = StringBuffer();

    void flushInline() {
      final s = buffer.toString().trim();
      if (s.isNotEmpty) blocks.add(s);
      buffer.clear();
    }

    for (final node in root.nodes) {
      if (node is dom.Text) {
        buffer.write(node.text);
        continue;
      }
      if (node is! dom.Element) continue;

      final name = node.localName?.toLowerCase() ?? '';
      if (_blockTags.contains(name)) {
        flushInline();
        final html = node.outerHtml.trim();
        if (html.isNotEmpty) blocks.add(html);
      } else {
        buffer.write(node.outerHtml);
      }
    }
    flushInline();

    return blocks.isEmpty ? [withComments] : blocks;
  }

  static Map<String, Style> stylesFor(double fontSize) => {
        "body": Style(
          fontSize: FontSize(fontSize),
          margin: Margins.zero,
          padding: HtmlPaddings.zero,
        ),
        "p": Style(margin: Margins.only(bottom: 10)),
        "a": Style(textDecoration: TextDecoration.none),
        ".rubric": Style(color: Colors.red, fontSize: FontSize(fontSize * 0.9)),
        ".title": Style(
          fontSize: FontSize(fontSize * 1.1),
          fontWeight: FontWeight.bold,
          textAlign: TextAlign.center,
        ),
        ".subtitle": Style(fontSize: FontSize(fontSize * 0.85)),
        ".refrain": Style(fontStyle: FontStyle.italic),
        ".author": Style(
          color: Colors.red,
          fontSize: FontSize(fontSize * 1.1),
          fontWeight: FontWeight.bold,
        ),
      };

  static Widget block(String html, BookModel model) =>
      _HtmlBlock(html: html, model: model);

  @override
  Widget build(BuildContext context) {
    // Fallback path (non-virtualized): still used if someone embeds the full doc.
    final blocks = prepareBlocks(_text);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [for (final b in blocks) block(b, model)],
    );
  }
}

class _HtmlBlock extends StatefulWidget {
  final String html;
  final BookModel model;

  const _HtmlBlock({required this.html, required this.model});

  @override
  State<_HtmlBlock> createState() => _HtmlBlockState();
}

class _HtmlBlockState extends State<_HtmlBlock> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final fontSize = ConfigParam.fontSize.val();

    return Html(
      data: widget.html,
      style: BookCellHTML.stylesFor(fontSize),
      extensions: const [
        SvgHtmlExtension(),
      ],
      onLinkTap: (String? url, Map<String, String> attributes, dom.Element? element) async {
        final match = RegExp(r'comment://(\d+)').firstMatch(url!)?.group(1);
        if (match == null) return;
        final commentId = int.parse(match);
        final text = await widget.model.getComment(commentId);
        if (!mounted || text == null) return;
        PopupComment(text).show(context);
      },
    );
  }
}
