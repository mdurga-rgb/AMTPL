import 'dart:async';
import 'package:easy_localization/easy_localization.dart';
class Window extends WindowBase {
  Window();
  dynamic sessionStorage = SessionStorage();
  @override
  LocationBase? location = Location();
  @override
  bool? closed;
  @override
  void close() {}
  @override
  WindowBase? open(String url, String name, String features) => Window();
  Stream<MessageEvent> get onMessage => const Stream<MessageEvent>.empty();
  Window? get parent => null;
  WindowBase? get opener => null;
  @override
  void postMessage(dynamic message, String targetOrigin) {}
  Document get document => Document();
}
class SessionStorage {
  dynamic operator [](String key) => null;
  void operator []=(String key, dynamic value) {}
  void remove(String key) {}
}
class Document {
  String get readyState => 'complete';
  Stream<Event>? onReadyStateChange;
  BodyElement? body;
  NodeList<Element> querySelectorAll(String selector) => NodeList<Element>();
  Element? querySelector(String selector) => null;
}
class FormElement extends Element {
  FormElement();
  String method = 'POST'.tr();
  String? action;
  String? id;
  String? acceptCharset;
  String? target;
  dynamic style = FormStyleElement();
  void append(InputElement input) {}
  void submit() {}
  void remove() {}
}
class FormStyleElement {
  String display = '';
}
class InputElement extends Element {
  InputElement();
  String type = '';
  String name = '';
  String? value;
  @override
  String? getAttribute(String name) => null;
}
class BodyElement extends Element {
  void append(FormElement form) {}
}
class Element {
  String? get text => null;
  NodeList<Element> querySelectorAll(String selector) => NodeList<Element>();
  Element? querySelector(String selector) => null;
  String? getAttribute(String name) => null;
}
class NodeList<T> implements List<T> {
  final List<T> _list = [];
  NodeList();
  @override
  T operator [](int index) => _list[index];
  @override
  void operator []=(int index, T value) => _list[index] = value;
  @override
  void add(T value) => _list.add(value);
  @override
  void addAll(Iterable<T> iterable) => _list.addAll(iterable);
  @override
  bool any(bool Function(T element) test) => _list.any(test);
  @override
  Map<int, T> asMap() => _list.asMap();
  @override
  List<R> cast<R>() => _list.cast<R>();
  @override
  void clear() => _list.clear();
  @override
  bool contains(Object? element) => _list.contains(element);
  @override
  T elementAt(int index) => _list.elementAt(index);
  @override
  bool every(bool Function(T element) test) => _list.every(test);
  @override
  Iterable<E> expand<E>(Iterable<E> Function(T element) toElements) =>
      _list.expand(toElements);
  @override
  void fillRange(int start, int end, [T? fillValue]) =>
      _list.fillRange(start, end, fillValue);
  @override
  T get first => _list.first;
  @override
  set first(T value) => _list.first = value;
  @override
  T firstWhere(bool Function(T element) test, {T Function()? orElse}) =>
      _list.firstWhere(test, orElse: orElse);
  @override
  T0 fold<T0>(
    T0 initialValue,
    T0 Function(T0 previousValue, T element) combine,
  ) => _list.fold(initialValue, combine);
  @override
  Iterable<T> followedBy(Iterable<T> other) => _list.followedBy(other);
  @override
  void forEach(void Function(T element) action) => _list.forEach(action);
  @override
  Iterable<T> getRange(int start, int end) => _list.getRange(start, end);
  @override
  int indexOf(T element, [int start = 0]) => _list.indexOf(element, start);
  @override
  int indexWhere(bool Function(T element) test, [int start = 0]) =>
      _list.indexWhere(test, start);
  @override
  void insert(int index, T element) => _list.insert(index, element);
  @override
  void insertAll(int index, Iterable<T> iterable) =>
      _list.insertAll(index, iterable);
  @override
  bool get isEmpty => _list.isEmpty;
  @override
  bool get isNotEmpty => _list.isNotEmpty;
  @override
  Iterator<T> get iterator => _list.iterator;
  @override
  String join([String separator = ""]) => _list.join(separator);
  @override
  T get last => _list.last;
  @override
  set last(T value) => _list.last = value;
  @override
  int lastIndexOf(T element, [int? start]) => _list.lastIndexOf(element, start);
  @override
  int lastIndexWhere(bool Function(T element) test, [int? start]) =>
      _list.lastIndexWhere(test, start);
  @override
  T lastWhere(bool Function(T element) test, {T Function()? orElse}) =>
      _list.lastWhere(test, orElse: orElse);
  @override
  int get length => _list.length;
  @override
  set length(int newLength) => _list.length = newLength;
  @override
  Iterable<E> map<E>(E Function(T e) toElement) => _list.map(toElement);
  @override
  T reduce(T Function(T value, T element) combine) => _list.reduce(combine);
  @override
  bool remove(Object? value) => _list.remove(value);
  @override
  T removeAt(int index) => _list.removeAt(index);
  @override
  T removeLast() => _list.removeLast();
  @override
  void removeRange(int start, int end) => _list.removeRange(start, end);
  @override
  void removeWhere(bool Function(T element) test) => _list.removeWhere(test);
  @override
  void replaceRange(int start, int end, Iterable<T> replacements) =>
      _list.replaceRange(start, end, replacements);
  @override
  void retainWhere(bool Function(T element) test) => _list.retainWhere(test);
  @override
  Iterable<T> get reversed => _list.reversed;
  @override
  void setAll(int index, Iterable<T> iterable) => _list.setAll(index, iterable);
  @override
  void setRange(
    int start,
    int end,
    Iterable<T> iterable, [
    int skipCount = 0,
  ]) => _list.setRange(start, end, iterable, skipCount);
  @override
  void shuffle([dynamic random]) => _list.shuffle(random);
  @override
  T get single => _list.single;
  @override
  T singleWhere(bool Function(T element) test, {T Function()? orElse}) =>
      _list.singleWhere(test, orElse: orElse);
  @override
  void sort([int Function(T a, T b)? compare]) => _list.sort(compare);
  @override
  List<T> sublist(int start, [int? end]) => _list.sublist(start, end);
  @override
  Iterable<T> skip(int count) => _list.skip(count);
  @override
  Iterable<T> skipWhile(bool Function(T value) test) => _list.skipWhile(test);
  @override
  Iterable<T> take(int count) => _list.take(count);
  @override
  Iterable<T> takeWhile(bool Function(T value) test) => _list.takeWhile(test);
  @override
  List<T> toList({bool growable = true}) => _list.toList(growable: growable);
  @override
  Set<T> toSet() => _list.toSet();
  @override
  Iterable<T> where(bool Function(T element) test) => _list.where(test);
  @override
  Iterable<E> whereType<E>() => _list.whereType<E>();
  @override
  List<T> operator +(List<T> other) => _list + other;
}
class MessageEvent {
  dynamic data;
  String? origin;
}
class LocationBase {
  String href = '';
  String get origin => '';
}
class Location extends LocationBase {
  Location();
}
class WindowBase {
  bool? closed;
  LocationBase? location;
  void close() {}
  WindowBase? open(String url, String name, String features) => Window();
  void postMessage(dynamic message, String targetOrigin) {}
}
class IFrameElement {
  IFrameElement();
  String srcdoc = '';
  String? src;
  dynamic style = StyleElement();
  String allow = '';
  bool allowFullscreen = false;
  Stream<Event>? onLoad = const Stream<Event>.empty();
  Stream<Event>? onError = const Stream<Event>.empty();
  dynamic contentWindow;
  void setAttribute(String name, String value) {}
}
class Blob {
  Blob(List<dynamic> data, [String? type]);
}
class Url {
  static String createObjectUrlFromBlob(Blob blob) => '';
  static void revokeObjectUrl(String url) {}
}
class AnchorElement {
  AnchorElement();
  String? href;
  void setAttribute(String name, String value) {}
  void click() {}
}
class StyleElement {
  String border = '';
  String width = '';
  String height = '';
}
class Event {}
final document = Document();
final window = Window();