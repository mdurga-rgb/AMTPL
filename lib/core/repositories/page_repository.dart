import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/page_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class PageRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _pagesCollection = 'pages';
  Future<List<PageModel>> getAllPages() async {
    try {
      final querySnapshot = await _firestore
          .collection(_pagesCollection)
          .orderBy('lastUpdated', descending: true)
          .get();
      return querySnapshot.docs
          .map((doc) => PageModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('PageRepository: Error getting all pages: $e');
      return [];
    }
  }
  Future<List<PageModel>> getActivePages() async {
    try {
      final querySnapshot = await _firestore
          .collection(_pagesCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('title')
          .get();
      return querySnapshot.docs
          .map((doc) => PageModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('PageRepository: Error getting active pages: $e');
      if (e.toString().contains('index')) {
        try {
          final querySnapshot = await _firestore
              .collection(_pagesCollection)
              .where('isActive', isEqualTo: true)
              .get();
          final pages = querySnapshot.docs
              .map((doc) => PageModel.fromFirestore(doc))
              .toList();
          pages.sort((a, b) => a.title.compareTo(b.title));
          return pages;
        } catch (fallbackError) {
          AppLogger.d('PageRepository: Fallback query also failed: $fallbackError');
          return [];
        }
      }
      return [];
    }
  }
  Stream<List<PageModel>> watchAllPages() {
    return _firestore
        .collection(_pagesCollection)
        .orderBy('lastUpdated', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs
            .map((doc) => PageModel.fromFirestore(doc))
            .toList());
  }
  Future<PageModel?> getPageBySlug(String slug) async {
    try {
      final querySnapshot = await _firestore
          .collection(_pagesCollection)
          .where('slug', isEqualTo: slug)
          .where('isActive', isEqualTo: true)
          .limit(1)
          .get();
      if (querySnapshot.docs.isNotEmpty) {
        return PageModel.fromFirestore(querySnapshot.docs.first);
      }
      return null;
    } catch (e) {
      AppLogger.d('PageRepository: Error getting page by slug: $e');
      return null;
    }
  }
  Future<PageModel?> getPageById(String id) async {
    try {
      final doc = await _firestore
          .collection(_pagesCollection)
          .doc(id)
          .get();
      if (doc.exists) {
        return PageModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.d('PageRepository: Error getting page by ID: $e');
      return null;
    }
  }
  Future<bool> slugExists(String slug, {String? excludeId}) async {
    try {
      Query query = _firestore
          .collection(_pagesCollection)
          .where('slug', isEqualTo: slug);
      final querySnapshot = await query.get();
      if (excludeId != null) {
        return querySnapshot.docs.any((doc) => doc.id != excludeId);
      }
      return querySnapshot.docs.isNotEmpty;
    } catch (e) {
      AppLogger.d('PageRepository: Error checking slug: $e');
      return false;
    }
  }
  Future<PageResult> createPage({
    required String title,
    required String slug,
    required String content,
    bool isActive = true,
    String? updatedBy,
  }) async {
    try {
      final normalizedSlug = PageModel.normalizeSlug(slug);
      if (!PageModel.isValidSlug(normalizedSlug)) {
        return PageResult.error('Invalid slug format. Use only lowercase letters, numbers, and hyphens.');
      }
      if (await slugExists(normalizedSlug)) {
        return PageResult.error('A page with this slug already exists.');
      }
      final now = DateTime.now();
      final pageId = _firestore.collection(_pagesCollection).doc().id;
      final page = PageModel(
        id: pageId,
        title: title.trim(),
        slug: normalizedSlug,
        content: content.trim(),
        isActive: isActive,
        createdAt: now,
        lastUpdated: now,
        updatedBy: updatedBy,
      );
      await _firestore
          .collection(_pagesCollection)
          .doc(pageId)
          .set(page.toMap());
      return PageResult.success(page);
    } catch (e) {
      return PageResult.error('Failed to create page: $e');
    }
  }
  Future<PageResult> updatePage({
    required String id,
    String? title,
    String? slug,
    String? content,
    bool? isActive,
    String? updatedBy,
  }) async {
    try {
      final existing = await getPageById(id);
      if (existing == null) {
        return PageResult.error('Page not found.'.tr());
      }
      String? normalizedSlug;
      if (slug != null) {
        normalizedSlug = PageModel.normalizeSlug(slug);
        if (!PageModel.isValidSlug(normalizedSlug)) {
          return PageResult.error('Invalid slug format. Use only lowercase letters, numbers, and hyphens.');
        }
        if (await slugExists(normalizedSlug, excludeId: id)) {
          return PageResult.error('A page with this slug already exists.');
        }
      }
      final updatedPage = existing.copyWith(
        title: title?.trim() ?? existing.title,
        slug: normalizedSlug ?? existing.slug,
        content: content?.trim() ?? existing.content,
        isActive: isActive ?? existing.isActive,
        lastUpdated: DateTime.now(),
        updatedBy: updatedBy ?? existing.updatedBy,
      );
      await _firestore
          .collection(_pagesCollection)
          .doc(id)
          .update(updatedPage.toUpdateMap());
      return PageResult.success(updatedPage);
    } catch (e) {
      return PageResult.error('Failed to update page: $e');
    }
  }
  Future<bool> deletePage(String id) async {
    try {
      await _firestore.collection(_pagesCollection).doc(id).delete();
      return true;
    } catch (e) {
      AppLogger.d('PageRepository: Error deleting page: $e');
      return false;
    }
  }
}
class PageResult {
  final bool success;
  final PageModel? page;
  final String? error;
  PageResult.success(this.page)
      : success = true,
        error = null;
  PageResult.error(this.error)
      : success = false,
        page = null;
}