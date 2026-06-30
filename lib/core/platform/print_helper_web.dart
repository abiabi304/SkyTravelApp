// ignore_for_file: deprecated_member_use
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;

Future<bool> printCurrentPage() async {
  html.window.print();
  return true;
}
