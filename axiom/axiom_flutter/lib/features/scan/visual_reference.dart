import 'package:axiom_client/axiom_client.dart' show VisualMatch;

/// Search order is a suggestion, never proof of identity. Prefer a product
/// listing over an accessory listing when both are returned.
VisualMatch? suggestVisualReference(List<VisualMatch> matches) {
  final usable = matches.where((match) {
    final uri = Uri.tryParse(match.url);
    return match.title.trim().isNotEmpty &&
        match.title.length <= 500 &&
        match.url.length <= 1000 &&
        uri != null &&
        (uri.scheme == 'https' || uri.scheme == 'http') &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty;
  }).toList();
  final accessory = RegExp(
    r'\b(case|cover|protector|replacement|compatible with|for vivo|for oppo|for iphone)\b',
    caseSensitive: false,
  );
  int score(VisualMatch match) {
    final host = Uri.parse(match.url).host.toLowerCase();
    final social = RegExp(
      r'(^|\.)(instagram\.com|facebook\.com|tiktok\.com|youtube\.com|youtu\.be|pinterest\.com)$',
    ).hasMatch(host);
    return (accessory.hasMatch(match.title) ? -100 : 0) +
        (social ? -30 : 0) +
        (RegExp(
              r'\b(review|just launched|unboxing)\b',
              caseSensitive: false,
            ).hasMatch(match.title)
            ? -10
            : 0);
  }

  VisualMatch? best;
  for (final match in usable) {
    if (best == null || score(match) > score(best)) best = match;
  }
  return best;
}
