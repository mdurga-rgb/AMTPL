import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/banner_model.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class BannerRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _bannersCollection = 'banners';
  Future<List<BannerModel>> getBanners() async {
    try {
      final querySnapshot = await _firestore
          .collection(_bannersCollection)
          .orderBy('order')
          .get();
      return querySnapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('BannerRepository: Error getting banners: $e');
      return [];
    }
  }
  Stream<List<BannerModel>> watchBanners() {
    return _firestore
        .collection(_bannersCollection)
        .orderBy('order')
        .snapshots()
        .map((querySnapshot) {
      return querySnapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      AppLogger.d('BannerRepository: Stream error: $error');
      return <BannerModel>[];
    });
  }
  Future<List<BannerModel>> getActiveBanners({
    BannerPosition? position,
  }) async {
    try {
      Query query = _firestore
          .collection(_bannersCollection)
          .where('isActive', isEqualTo: true);
      if (position != null) {
        query = query.where('position', isEqualTo: position.toString().split('.').last);
      }
      final querySnapshot = await query
          .orderBy('order')
          .get();
      return querySnapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('BannerRepository: Error getting active banners: $e');
      return [];
    }
  }
  Stream<List<BannerModel>> watchActiveBanners({
    BannerPosition? position,
  }) {
    Query query = _firestore
        .collection(_bannersCollection)
        .where('isActive', isEqualTo: true);
    if (position != null) {
      query = query.where('position', isEqualTo: position.toString().split('.').last);
    }
    return query
        .orderBy('order')
        .snapshots()
        .map((querySnapshot) {
      return querySnapshot.docs
          .map((doc) => BannerModel.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      AppLogger.d('BannerRepository: Stream error: $error');
      return <BannerModel>[];
    });
  }
  Future<BannerResult> addBanner({
    required BannerModel banner,
    String? updatedBy,
  }) async {
    try {
      final bannerData = banner.toMap();
      bannerData['id'] = banner.id.isEmpty
          ? _firestore.collection(_bannersCollection).doc().id
          : banner.id;
      bannerData['createdAt'] = FieldValue.serverTimestamp();
      final bannerId = bannerData['id'] as String;
      final finalBanner = banner.copyWith(
        id: bannerId,
        updatedBy: updatedBy ?? banner.updatedBy,
      );
      await _firestore
          .collection(_bannersCollection)
          .doc(bannerId)
          .set(finalBanner.toMap());
      return BannerResult.success(finalBanner);
    } catch (e) {
      return BannerResult.error('Failed to add banner: $e');
    }
  }
  Future<BannerResult> updateBanner({
    required String bannerId,
    BannerModel? banner,
    String? title,
    String? subtitle,
    String? description,
    BannerType? bannerType,
    String? imageUrl,
    String? imagePath,
    String? backgroundColor,
    String? textColor,
    double? overlayOpacity,
    BannerButton? primaryButton,
    BannerButton? secondaryButton,
    BannerPosition? position,
    int? order,
    bool? isActive,
    double? aspectRatio,
    double? imageWidth,
    double? imageHeight,
    int? fileSizeBytes,
    String? imageFormat,
    String? updatedBy,
  }) async {
    try {
      final docRef = _firestore.collection(_bannersCollection).doc(bannerId);
      final doc = await docRef.get();
      if (!doc.exists) {
        return BannerResult.error('Banner not found'.tr());
      }
      final existingBanner = BannerModel.fromFirestore(doc);
      final updatedBanner = banner ?? existingBanner.copyWith(
        title: title,
        subtitle: subtitle,
        description: description,
        bannerType: bannerType,
        imageUrl: imageUrl,
        imagePath: imagePath,
        backgroundColor: backgroundColor,
        textColor: textColor,
        overlayOpacity: overlayOpacity,
        primaryButton: primaryButton,
        secondaryButton: secondaryButton,
        position: position,
        order: order,
        isActive: isActive,
        aspectRatio: aspectRatio,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        fileSizeBytes: fileSizeBytes,
        imageFormat: imageFormat,
        updatedBy: updatedBy ?? existingBanner.updatedBy,
      );
      await docRef.set(updatedBanner.toUpdateMap(), SetOptions(merge: true));
      return BannerResult.success(updatedBanner);
    } catch (e) {
      return BannerResult.error('Failed to update banner: $e');
    }
  }
  Future<BannerResult> deleteBanner(String bannerId) async {
    try {
      await _firestore.collection(_bannersCollection).doc(bannerId).delete();
      return BannerResult.success(null);
    } catch (e) {
      return BannerResult.error('Failed to delete banner: $e');
    }
  }
  Future<BannerResult> reorderBanners(
    List<String> bannerIds, {
    String? updatedBy,
  }) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < bannerIds.length; i++) {
        final bannerId = bannerIds[i];
        final docRef = _firestore.collection(_bannersCollection).doc(bannerId);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
          if (updatedBy != null) 'updatedBy': updatedBy,
        });
      }
      await batch.commit();
      return BannerResult.success(null);
    } catch (e) {
      return BannerResult.error('Failed to reorder banners: $e');
    }
  }
  Future<BannerResult> toggleBannerActive(
    String bannerId,
    bool isActive, {
    String? updatedBy,
  }) async {
    try {
      final docRef = _firestore.collection(_bannersCollection).doc(bannerId);
      await docRef.update({
        'isActive': isActive,
        'lastUpdated': FieldValue.serverTimestamp(),
        if (updatedBy != null) 'updatedBy': updatedBy,
      });
      final doc = await docRef.get();
      if (doc.exists) {
        final updatedBanner = BannerModel.fromFirestore(doc);
        return BannerResult.success(updatedBanner);
      }
      return BannerResult.error('Banner not found'.tr());
    } catch (e) {
      return BannerResult.error('Failed to toggle banner status: $e');
    }
  }
}
class BannerResult {
  final bool success;
  final BannerModel? banner;
  final String? error;
  BannerResult.success(this.banner)
      : success = true,
        error = null;
  BannerResult.error(this.error)
      : success = false,
        banner = null;
}