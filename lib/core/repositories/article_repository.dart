import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/article_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class ArticleRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _articlesCollection = 'articles';
  Future<List<ArticleModel>> getArticles() async {
    try {
      final querySnapshot = await _firestore
          .collection(_articlesCollection)
          .orderBy('order')
          .get();
      return querySnapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('ArticleRepository: Error getting articles: $e');
      return [];
    }
  }
  Stream<List<ArticleModel>> watchArticles() {
    return _firestore
        .collection(_articlesCollection)
        .orderBy('order')
        .snapshots()
        .map((querySnapshot) {
      return querySnapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      AppLogger.d('ArticleRepository: Stream error: $error');
      return <ArticleModel>[];
    });
  }
  Future<ArticleModel?> getArticleById(String articleId) async {
    try {
      final doc = await _firestore
          .collection(_articlesCollection)
          .doc(articleId)
          .get();
      if (doc.exists) {
        return ArticleModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.d('ArticleRepository: Error getting article by ID: $e');
      return null;
    }
  }
  Future<List<ArticleModel>> getActiveArticles() async {
    try {
      AppLogger.d('DEBUG: ArticleRepository.getActiveArticles - Starting query');
      QuerySnapshot querySnapshot;
      try {
        querySnapshot = await _firestore
            .collection(_articlesCollection)
            .where('isActive', isEqualTo: true)
            .orderBy('order')
            .get();
      } catch (indexError) {
        AppLogger.d('DEBUG: ArticleRepository - Index not ready, using fallback query: $indexError');
        querySnapshot = await _firestore
            .collection(_articlesCollection)
            .where('isActive', isEqualTo: true)
            .get();
      }
      AppLogger.d('DEBUG: ArticleRepository.getActiveArticles - Query returned ${querySnapshot.docs.length} documents');
      final articles = querySnapshot.docs
          .map((doc) {
            final article = ArticleModel.fromFirestore(doc);
            AppLogger.d('DEBUG: ArticleRepository - Loaded article: ${article.id}, title: ${article.title}, isActive: ${article.isActive}, order: ${article.order}');
            return article;
          })
          .toList();
      articles.sort((a, b) => a.order.compareTo(b.order));
      return articles;
    } catch (e) {
      AppLogger.d('DEBUG: ArticleRepository: Error getting active articles: $e');
      AppLogger.d('ArticleRepository: Error getting active articles: $e');
      return [];
    }
  }
  Stream<List<ArticleModel>> watchActiveArticles() {
    AppLogger.d('DEBUG: ArticleRepository.watchActiveArticles - Setting up stream');
    Stream<QuerySnapshot> stream;
    try {
      stream = _firestore
          .collection(_articlesCollection)
          .where('isActive', isEqualTo: true)
          .orderBy('order')
          .snapshots();
    } catch (indexError) {
      AppLogger.d('DEBUG: ArticleRepository.watchActiveArticles - Index not ready, using fallback: $indexError');
      stream = _firestore
          .collection(_articlesCollection)
          .where('isActive', isEqualTo: true)
          .snapshots();
    }
    return stream.map((querySnapshot) {
      AppLogger.d('DEBUG: ArticleRepository.watchActiveArticles - Stream update: ${querySnapshot.docs.length} documents');
      final articles = querySnapshot.docs
          .map((doc) => ArticleModel.fromFirestore(doc))
          .toList();
      articles.sort((a, b) => a.order.compareTo(b.order));
      for (var article in articles) {
        AppLogger.d('DEBUG: ArticleRepository.watchActiveArticles - Article: ${article.id}, title: ${article.title}, isActive: ${article.isActive}');
      }
      return articles;
    }).handleError((error) {
      AppLogger.d('DEBUG: ArticleRepository: Stream error: $error');
      AppLogger.d('ArticleRepository: Stream error: $error');
      return <ArticleModel>[];
    });
  }
  Future<ArticleResult> addArticle({
    required ArticleModel article,
    String? updatedBy,
  }) async {
    try {
      final articleData = article.toMap();
      articleData['id'] = article.id.isEmpty
          ? _firestore.collection(_articlesCollection).doc().id
          : article.id;
      articleData['createdAt'] = FieldValue.serverTimestamp();
      final articleId = articleData['id'] as String;
      final finalArticle = article.copyWith(
        id: articleId,
        updatedBy: updatedBy ?? article.updatedBy,
      );
      await _firestore
          .collection(_articlesCollection)
          .doc(articleId)
          .set(finalArticle.toMap());
      return ArticleResult.success(finalArticle);
    } catch (e) {
      return ArticleResult.error('Failed to add article: $e');
    }
  }
  Future<ArticleResult> updateArticle({
    required String articleId,
    ArticleModel? article,
    String? title,
    String? titleAr,
    String? content,
    String? contentAr,
    String? imageUrl,
    String? imagePath,
    String? externalUrl,
    int? order,
    bool? isActive,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    String? updatedBy,
  }) async {
    try {
      final docRef = _firestore.collection(_articlesCollection).doc(articleId);
      final doc = await docRef.get();
      if (!doc.exists) {
        return ArticleResult.error('Article not found'.tr());
      }
      final existingArticle = ArticleModel.fromFirestore(doc);
      final updatedArticle = article ?? existingArticle.copyWith(
        title: title,
        titleAr: titleAr,
        content: content,
        contentAr: contentAr,
        imageUrl: imageUrl,
        imagePath: imagePath,
        externalUrl: externalUrl,
        order: order,
        isActive: isActive,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        updatedBy: updatedBy ?? existingArticle.updatedBy,
      );
      await docRef.set(updatedArticle.toUpdateMap(), SetOptions(merge: true));
      return ArticleResult.success(updatedArticle);
    } catch (e) {
      return ArticleResult.error('Failed to update article: $e');
    }
  }
  Future<ArticleResult> deleteArticle(String articleId) async {
    try {
      await _firestore.collection(_articlesCollection).doc(articleId).delete();
      return ArticleResult.success(null);
    } catch (e) {
      return ArticleResult.error('Failed to delete article: $e');
    }
  }
  Future<ArticleResult> reorderArticles(
    List<String> articleIds, {
    String? updatedBy,
  }) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < articleIds.length; i++) {
        final articleId = articleIds[i];
        final docRef = _firestore.collection(_articlesCollection).doc(articleId);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
          if (updatedBy != null) 'updatedBy': updatedBy,
        });
      }
      await batch.commit();
      return ArticleResult.success(null);
    } catch (e) {
      return ArticleResult.error('Failed to reorder articles: $e');
    }
  }
  Future<ArticleResult> toggleArticleActive(
    String articleId,
    bool isActive, {
    String? updatedBy,
  }) async {
    try {
      final docRef = _firestore.collection(_articlesCollection).doc(articleId);
      await docRef.update({
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
        if (updatedBy != null) 'updatedBy': updatedBy,
      });
      final doc = await docRef.get();
      if (doc.exists) {
        final updatedArticle = ArticleModel.fromFirestore(doc);
        return ArticleResult.success(updatedArticle);
      }
      return ArticleResult.error('Article not found'.tr());
    } catch (e) {
      return ArticleResult.error('Failed to toggle article status: $e');
    }
  }
}
class ArticleResult {
  final bool success;
  final ArticleModel? article;
  final String? error;
  ArticleResult.success(this.article)
      : success = true,
        error = null;
  ArticleResult.error(this.error)
      : success = false,
        article = null;
}