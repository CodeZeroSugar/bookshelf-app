import 'package:url_launcher/url_launcher.dart';

import '../data/models.dart';

const amazonBaseUrl = 'https://www.amazon.com/s?k=';

/// Builds the Amazon search URL for a book, preferring its ISBN.
Uri amazonSearchUri(Book book, {String? isbn}) {
  final q = isbn ?? '${book.title} ${book.author}'.trim();
  return Uri.parse('$amazonBaseUrl${Uri.encodeQueryComponent(q)}');
}

/// Opens Amazon in the installed app (browser fallback). Returns false when
/// no handler could be launched (e.g. no browser and no Amazon app).
Future<bool> openAmazonSearch(Book book, {String? isbn}) async {
  try {
    return await launchUrl(
      amazonSearchUri(book, isbn: isbn),
      mode: LaunchMode.externalApplication,
    );
  } on Exception {
    return false;
  }
}
