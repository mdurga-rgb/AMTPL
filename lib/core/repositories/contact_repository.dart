import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/contact_model.dart';
import '../utils/app_logger.dart';
class ContactRepository {
  FirebaseFirestore get _firestore {
    try {
      return FirebaseFirestore.instance;
    } catch (e) {
      throw Exception(
        'Firestore is not initialized. Please ensure Firebase.initializeApp() has been called.',
      );
    }
  }
  static const String _contactsCollection = 'contacts';
  Future<List<ContactModel>> getAllContacts() async {
    try {
      final snapshot = await _firestore
          .collection(_contactsCollection)
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();
    } catch (e) {
      AppLogger.d('ContactRepository: Error getting contacts: $e');
      return [];
    }
  }
  Stream<List<ContactModel>> watchContacts() {
    return _firestore
        .collection(_contactsCollection)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();
    }).handleError((error) {
      AppLogger.d('ContactRepository: Stream error: $error');
      return <ContactModel>[];
    });
  }
  Future<ContactModel?> getContactById(String id) async {
    try {
      final doc = await _firestore.collection(_contactsCollection).doc(id).get();
      if (doc.exists) {
        return ContactModel.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      AppLogger.d('ContactRepository: Error getting contact: $e');
      return null;
    }
  }
  Future<List<ContactModel>> getFooterContacts() async {
    try {
      final snapshot = await _firestore
          .collection(_contactsCollection)
          .where('isFooterContact', isEqualTo: true)
          .get();
      final contacts = snapshot.docs
          .map((doc) => ContactModel.fromFirestore(doc))
          .toList();
      contacts.sort((a, b) => a.name.compareTo(b.name));
      return contacts;
    } catch (e) {
      AppLogger.d('ContactRepository: Error getting footer contacts: $e');
      return [];
    }
  }
  Future<ContactResult> addContact({
    required String name,
    required String fieldValue,
    String? createdBy,
    bool isFooterContact = false,
    String? iconName,
  }) async {
    try {
      final now = DateTime.now();
      final contactId = _firestore.collection(_contactsCollection).doc().id;
      final contact = ContactModel(
        id: contactId,
        name: name.trim(),
        fieldValue: fieldValue.trim(),
        createdAt: now,
        lastUpdated: now,
        createdBy: createdBy,
        isFooterContact: isFooterContact,
        iconName: iconName,
      );
      await _firestore
          .collection(_contactsCollection)
          .doc(contactId)
          .set(contact.toMap());
      return ContactResult.success(contact);
    } catch (e) {
      return ContactResult.error('Failed to add contact: $e');
    }
  }
  Future<ContactResult> updateContact({
    required String id,
    String? name,
    String? fieldValue,
    bool? isFooterContact,
    String? iconName,
  }) async {
    try {
      final existing = await getContactById(id);
      if (existing == null) {
        return ContactResult.error('Contact not found');
      }
      final updatedContact = existing.copyWith(
        name: name?.trim() ?? existing.name,
        fieldValue: fieldValue?.trim() ?? existing.fieldValue,
        lastUpdated: DateTime.now(),
        isFooterContact: isFooterContact ?? existing.isFooterContact,
        iconName: iconName ?? existing.iconName,
      );
      await _firestore
          .collection(_contactsCollection)
          .doc(id)
          .update(updatedContact.toMap());
      return ContactResult.success(updatedContact);
    } catch (e) {
      return ContactResult.error('Failed to update contact: $e');
    }
  }
  Future<ContactResult> deleteContact(String id) async {
    try {
      await _firestore.collection(_contactsCollection).doc(id).delete();
      return ContactResult.success(null);
    } catch (e) {
      return ContactResult.error('Failed to delete contact: $e');
    }
  }
}
class ContactResult {
  final bool success;
  final ContactModel? contact;
  final String? error;
  ContactResult.success(this.contact)
      : success = true,
        error = null;
  ContactResult.error(this.error)
      : success = false,
        contact = null;
}