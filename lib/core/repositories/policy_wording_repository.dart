import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import 'package:flutter/foundation.dart';
import '../../models/policy_wording_item_model.dart';
import '../services/firebase_storage_service.dart';
import 'package:easy_localization/easy_localization.dart';
import '../utils/app_logger.dart';
class PolicyWordingRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  FirebaseStorage get _storage {
    try {
      return FirebaseStorage.instance;
    } catch (e) {
      throw Exception(
        'Firebase Storage is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _itemsCollection = 'policy_wording_items';
  Future<List<PolicyWordingItemModel>> getAllItems() async {
    try {
      final querySnapshot =
          await _firestore.collection(_itemsCollection).orderBy('order').get();
      return querySnapshot.docs
          .map((doc) => PolicyWordingItemModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      return [];
    }
  }
  Stream<List<PolicyWordingItemModel>> watchAllItems() {
    return _firestore
        .collection(_itemsCollection)
        .orderBy('order')
        .snapshots()
        .map(
          (snapshot) =>
              snapshot.docs
                  .map((doc) => PolicyWordingItemModel.fromFirestore(doc))
                  .toList(),
        );
  }
  Future<PolicyWordingItemModel?> getItemById(String id) async {
    try {
      final doc = await _firestore.collection(_itemsCollection).doc(id).get();
      if (doc.exists) {
        return PolicyWordingItemModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  Future<PolicyWordingItemResult> createItem({
    required String title,
    required String buttonLabel,
    required String url,
    dynamic imageFile,
  }) async {
    try {
      if (title.trim().isEmpty) {
        return PolicyWordingItemResult.error('Title is required.'.tr());
      }
      if (buttonLabel.trim().isEmpty) {
        return PolicyWordingItemResult.error('Button label is required.'.tr());
      }
      if (url.trim().isEmpty) {
        return PolicyWordingItemResult.error('URL is required.'.tr());
      }
      final allItems = await getAllItems();
      final nextOrder = allItems.isEmpty ? 0 : allItems.length;
      String? imageUrl;
      String? imagePath;
      if (imageFile != null) {
        final imageResult = await _uploadItemImage(imageFile);
        if (!imageResult.success) {
          return PolicyWordingItemResult.error(
            imageResult.error ?? 'Failed to upload image.',
          );
        }
        imageUrl = imageResult.imageUrl;
        imagePath = imageResult.imagePath;
      }
      final now = DateTime.now();
      final itemId = _firestore.collection(_itemsCollection).doc().id;
      final item = PolicyWordingItemModel(
        id: itemId,
        imageUrl: imageUrl,
        imagePath: imagePath,
        title: title,
        buttonLabel: buttonLabel,
        url: url,
        order: nextOrder,
        createdAt: now,
        lastUpdated: now,
      );
      final itemMap = item.toMap();
      await _firestore.collection(_itemsCollection).doc(itemId).set(itemMap);
      return PolicyWordingItemResult.success(item);
    } catch (e) {
      return PolicyWordingItemResult.error('Failed to create item: $e');
    }
  }
  Future<PolicyWordingItemResult> updateItem({
    required String id,
    String? title,
    String? buttonLabel,
    String? url,
    dynamic imageFile,
  }) async {
    try {
      final existingItem = await getItemById(id);
      if (existingItem == null) {
        return PolicyWordingItemResult.error('Item not found.'.tr());
      }
      String? newImageUrl = existingItem.imageUrl;
      String? newImagePath = existingItem.imagePath;
      if (imageFile != null) {
        if (existingItem.imagePath != null) {
          await _deleteImageFromStorage(existingItem.imagePath!);
        }
        final imageResult = await _uploadItemImage(imageFile);
        if (!imageResult.success) {
          return PolicyWordingItemResult.error(
            imageResult.error ?? 'Failed to upload image.',
          );
        }
        newImageUrl = imageResult.imageUrl;
        newImagePath = imageResult.imagePath;
      }
      final updatedItem = existingItem.copyWith(
        imageUrl: newImageUrl,
        imagePath: newImagePath,
        title: title ?? existingItem.title,
        buttonLabel: buttonLabel ?? existingItem.buttonLabel,
        url: url ?? existingItem.url,
        lastUpdated: DateTime.now(),
      );
      final updateMap = updatedItem.toUpdateMap();
      await _firestore.collection(_itemsCollection).doc(id).update(updateMap);
      return PolicyWordingItemResult.success(updatedItem);
    } catch (e) {
      return PolicyWordingItemResult.error('Failed to update item: $e');
    }
  }
  Future<bool> deleteItem(String id) async {
    try {
      final item = await getItemById(id);
      if (item == null) return false;
      if (item.imagePath != null) {
        await _deleteImageFromStorage(item.imagePath!);
      }
      await _firestore.collection(_itemsCollection).doc(id).delete();
      await _reorderItemsAfterDeletion();
      return true;
    } catch (e) {
      AppLogger.d('Error deleting item: $e');
      return false;
    }
  }
  Future<bool> reorderItems(List<String> itemIds) async {
    try {
      final batch = _firestore.batch();
      for (int i = 0; i < itemIds.length; i++) {
        final docRef = _firestore.collection(_itemsCollection).doc(itemIds[i]);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
      return true;
    } catch (e) {
      AppLogger.d('Error reordering items: $e');
      return false;
    }
  }
  Future<_ImageUploadResult> _uploadItemImage(dynamic imageFile) async {
    try {
      String? imageUrl;
      String? imagePath;
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      imagePath = 'policy_wording_items/$timestamp';
      if (kIsWeb) {
        Uint8List bytes;
        if (imageFile is Uint8List) {
          bytes = imageFile;
        } else {
          bytes = await imageFile.readAsBytes();
        }
        try {
          imageUrl = await FirebaseStorageService.uploadImageBytes(
            bytes,
            imagePath,
          );
          if (imageUrl == null || imageUrl.isEmpty) {
            return _ImageUploadResult.error(
              'Failed to upload image: No download URL returned from Firebase Storage.',
            );
          }
        } catch (uploadError) {
          return _ImageUploadResult.error(
            'Failed to upload image: $uploadError',
          );
        }
      } else {
        File file;
        if (imageFile is File) {
          file = imageFile;
        } else {
          file = File(imageFile.path);
        }
        try {
          imageUrl = await FirebaseStorageService.uploadImage(file, imagePath);
          if (imageUrl == null || imageUrl.isEmpty) {
            return _ImageUploadResult.error(
              'Failed to upload image: No download URL returned from Firebase Storage.',
            );
          }
        } catch (uploadError) {
          return _ImageUploadResult.error(
            'Failed to upload image: $uploadError',
          );
        }
      }
      return _ImageUploadResult.success(
        imageUrl: imageUrl,
        imagePath: imagePath,
      );
    } catch (e) {
      return _ImageUploadResult.error('Error uploading image: $e');
    }
  }
  Future<void> _deleteImageFromStorage(String imagePath) async {
    try {
      await FirebaseStorageService.deleteImage(imagePath);
    } catch (e) {
      AppLogger.d('Error deleting image from storage: $e');
    }
  }
  Future<void> _reorderItemsAfterDeletion() async {
    try {
      final items = await getAllItems();
      final batch = _firestore.batch();
      for (int i = 0; i < items.length; i++) {
        final docRef = _firestore.collection(_itemsCollection).doc(items[i].id);
        batch.update(docRef, {
          'order': i,
          'lastUpdated': FieldValue.serverTimestamp(),
        });
      }
      await batch.commit();
    } catch (e) {
      AppLogger.d('Error reordering items after deletion: $e');
    }
  }
}
class PolicyWordingItemResult {
  final bool success;
  final PolicyWordingItemModel? item;
  final String? error;
  PolicyWordingItemResult.success(this.item) : success = true, error = null;
  PolicyWordingItemResult.error(this.error) : success = false, item = null;
}
class _ImageUploadResult {
  final bool success;
  final String? imageUrl;
  final String? imagePath;
  final String? error;
  _ImageUploadResult.success({required this.imageUrl, required this.imagePath})
    : success = true,
      error = null;
  _ImageUploadResult.error(this.error)
    : success = false,
      imageUrl = null,
      imagePath = null;
}