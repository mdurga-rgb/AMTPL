import 'dart:html' as html;
void launchUrlWeb(String url) {
  String finalUrl = url;
  if (!url.startsWith('http://') && !url.startsWith('https://')) {
    finalUrl = 'https://$url';
  }
  if (finalUrl.toLowerCase().endsWith('.pdf') ||
      finalUrl.toLowerCase().contains('.pdf') ||
      finalUrl.toLowerCase().contains('pdf')) {
    final anchor =
        html.AnchorElement(href: finalUrl)
          ..target = '_blank'
          ..download =
              '';
    anchor.click();
    anchor.remove();
  } else {
    html.window.open(finalUrl, '_blank');
  }
}