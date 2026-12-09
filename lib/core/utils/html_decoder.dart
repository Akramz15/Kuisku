class HtmlDecoder {
  HtmlDecoder._();

  static const Map<String, String> _namedEntities = {
    '&quot;': '"',
    '&apos;': "'",
    '&#039;': "'",
    '&#39;': "'",
    '&amp;': '&',
    '&lt;': '<',
    '&gt;': '>',
    '&nbsp;': ' ',
    '&ldquo;': '"',
    '&rdquo;': '"',
    '&lsquo;': "'",
    '&rsquo;': "'",
    '&hellip;': '...',
    '&ndash;': '-',
    '&mdash;': '—',
    '&eacute;': 'é',
    '&egrave;': 'è',
    '&aacute;': 'á',
    '&ntilde;': 'ñ',
    '&uuml;': 'ü',
    '&ouml;': 'ö',
    '&deg;': '°',
    '&pi;': 'π',
    '&times;': '×',
    '&divide;': '÷',
  };

  static String decodeApiText(String raw) {
    var result = raw;
    try {
      result = Uri.decodeComponent(result);
    } catch (_) {}

    _namedEntities.forEach((entity, char) {
      result = result.replaceAll(entity, char);
    });

    result = result.replaceAllMapped(RegExp(r'&#(\d+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '');
      return code != null ? String.fromCharCode(code) : match.group(0)!;
    });

    result = result.replaceAllMapped(RegExp(r'&#x([0-9a-fA-F]+);'), (match) {
      final code = int.tryParse(match.group(1) ?? '', radix: 16);
      return code != null ? String.fromCharCode(code) : match.group(0)!;
    });

    return result.trim();
  }
}
