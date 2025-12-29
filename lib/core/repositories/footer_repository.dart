import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/footer_model.dart';
import '../../models/footer_link_model.dart';
import '../utils/app_logger.dart';
class FooterRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _footerCollection = 'footer';
  static const String _footerDoc = 'settings';
  Future<FooterModel?> getFooter() async {
    try {
      final doc =
          await _firestore.collection(_footerCollection).doc(_footerDoc).get();
      if (doc.exists) {
        return FooterModel.fromFirestore(doc);
      }
      return FooterModel.defaultFooter();
    } catch (e) {
      AppLogger.d('FooterRepository: Error getting footer: $e');
      return FooterModel.defaultFooter();
    }
  }
  Stream<FooterModel> watchFooter() {
    return _firestore
        .collection(_footerCollection)
        .doc(_footerDoc)
        .snapshots()
        .map((doc) {
          if (doc.exists) {
            return FooterModel.fromFirestore(doc);
          }
          return FooterModel.defaultFooter();
        })
        .handleError((error) {
          AppLogger.d('FooterRepository: Stream error: $error');
          return FooterModel.defaultFooter();
        });
  }
  Future<FooterResult> updateFooter({
    List<FooterLinkModel>? links,
    bool? showLanguageSelector,
    String? updatedBy,
  }) async {
    try {
      final existing = await getFooter();
      final existingFooter = existing ?? FooterModel.defaultFooter();
      final updatedFooter = existingFooter.copyWith(
        links: links ?? existingFooter.links,
        showLanguageSelector:
            showLanguageSelector ?? existingFooter.showLanguageSelector,
        lastUpdated: DateTime.now(),
      );
      final updateMap = updatedFooter.toUpdateMap();
      if (existing == null) {
        updateMap['id'] = _footerDoc;
        updateMap['createdAt'] = FieldValue.serverTimestamp();
      }
      await _firestore
          .collection(_footerCollection)
          .doc(_footerDoc)
          .set(updateMap, SetOptions(merge: true));
      return FooterResult.success(updatedFooter);
    } catch (e) {
      return FooterResult.error('Failed to update footer: $e');
    }
  }
  Future<FooterResult> addLink({
    required String label,
    required FooterLinkType linkType,
    String? route,
    String? url,
    String? updatedBy,
  }) async {
    try {
      final existing = await getFooter();
      final existingFooter = existing ?? FooterModel.defaultFooter();
      final nextOrder =
          existingFooter.links.isEmpty
              ? 0
              : existingFooter.links
                      .map((l) => l.order)
                      .reduce((a, b) => a > b ? a : b) +
                  1;
      final newLink = FooterLinkModel(
        id: _firestore.collection(_footerCollection).doc().id,
        label: label,
        linkType: linkType,
        route: route,
        url: url,
        order: nextOrder,
        isActive: true,
        createdAt: DateTime.now(),
        lastUpdated: DateTime.now(),
      );
      final updatedLinks = [...existingFooter.links, newLink];
      return await updateFooter(links: updatedLinks, updatedBy: updatedBy);
    } catch (e) {
      return FooterResult.error('Failed to add link: $e');
    }
  }
  Future<FooterResult> updateLink({
    required String linkId,
    String? label,
    FooterLinkType? linkType,
    String? route,
    String? url,
    int? order,
    bool? isActive,
    String? updatedBy,
  }) async {
    try {
      final existing = await getFooter();
      final existingFooter = existing ?? FooterModel.defaultFooter();
      final updatedLinks =
          existingFooter.links.map((link) {
            if (link.id == linkId) {
              return link.copyWith(
                label: label ?? link.label,
                linkType: linkType ?? link.linkType,
                route: route ?? link.route,
                url: url ?? link.url,
                order: order ?? link.order,
                isActive: isActive ?? link.isActive,
                lastUpdated: DateTime.now(),
              );
            }
            return link;
          }).toList();
      return await updateFooter(links: updatedLinks, updatedBy: updatedBy);
    } catch (e) {
      return FooterResult.error('Failed to update link: $e');
    }
  }
  Future<FooterResult> deleteLink(String linkId, {String? updatedBy}) async {
    try {
      final existing = await getFooter();
      final existingFooter = existing ?? FooterModel.defaultFooter();
      final updatedLinks =
          existingFooter.links.where((link) => link.id != linkId).toList();
      return await updateFooter(links: updatedLinks, updatedBy: updatedBy);
    } catch (e) {
      return FooterResult.error('Failed to delete link: $e');
    }
  }
  Future<FooterResult> reorderLinks(
    List<String> linkIds, {
    String? updatedBy,
  }) async {
    try {
      final existing = await getFooter();
      final existingFooter = existing ?? FooterModel.defaultFooter();
      final linkMap = {for (var link in existingFooter.links) link.id: link};
      final updatedLinks = <FooterLinkModel>[];
      for (int i = 0; i < linkIds.length; i++) {
        final linkId = linkIds[i];
        if (linkMap.containsKey(linkId)) {
          updatedLinks.add(
            linkMap[linkId]!.copyWith(order: i, lastUpdated: DateTime.now()),
          );
        }
      }
      for (var link in existingFooter.links) {
        if (!linkIds.contains(link.id)) {
          updatedLinks.add(link);
        }
      }
      return await updateFooter(links: updatedLinks, updatedBy: updatedBy);
    } catch (e) {
      return FooterResult.error('Failed to reorder links: $e');
    }
  }
}
class FooterResult {
  final bool success;
  final FooterModel? footer;
  final String? error;
  FooterResult.success(this.footer) : success = true, error = null;
  FooterResult.error(this.error) : success = false, footer = null;
}