import 'package:flutter/material.dart';
import '../repositories/contact_repository.dart';
import '../../models/contact_model.dart';
class AdminContactProvider extends ChangeNotifier {
  final ContactRepository _repository = ContactRepository();
  List<ContactModel> _contacts = [];
  bool _isLoading = false;
  String? _error;
  List<ContactModel> get contacts => _contacts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  List<ContactModel> getFooterContacts() {
    final footerContacts = _contacts
        .where((contact) => contact.isFooterContact)
        .toList();
    footerContacts.sort((a, b) => a.name.compareTo(b.name));
    return footerContacts;
  }
  AdminContactProvider() {
    _initialize();
  }
  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
  void _setError(String? error) {
    _error = error;
    notifyListeners();
  }
  void _clearError() {
    _error = null;
    notifyListeners();
  }
  Future<void> _initialize() async {
    await loadContacts();
  }
  Future<void> loadContacts() async {
    _setLoading(true);
    _clearError();
    try {
      _contacts = await _repository.getAllContacts();
      _setLoading(false);
    } catch (e) {
      _setError('Failed to load contacts: $e');
      _setLoading(false);
    }
  }
  Future<bool> addContact({
    required String name,
    required String fieldValue,
    String? createdBy,
    bool isFooterContact = false,
    String? iconName,
  }) async {
    _clearError();
    try {
      final result = await _repository.addContact(
        name: name,
        fieldValue: fieldValue,
        createdBy: createdBy,
        isFooterContact: isFooterContact,
        iconName: iconName,
      );
      if (result.success) {
        await loadContacts();
        return true;
      } else {
        _setError(result.error ?? 'Failed to add contact');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> updateContact({
    required String id,
    String? name,
    String? fieldValue,
    bool? isFooterContact,
    String? iconName,
  }) async {
    _clearError();
    try {
      final result = await _repository.updateContact(
        id: id,
        name: name,
        fieldValue: fieldValue,
        isFooterContact: isFooterContact,
        iconName: iconName,
      );
      if (result.success) {
        await loadContacts();
        return true;
      } else {
        _setError(result.error ?? 'Failed to update contact');
        return false;
      }
    } catch (e) {
      _setError('An unexpected error occurred: ${e.toString()}');
      return false;
    }
  }
  Future<bool> deleteContact(String id) async {
    _setLoading(true);
    _clearError();
    try {
      final result = await _repository.deleteContact(id);
      if (result.success) {
        await loadContacts();
      }
      _setLoading(false);
      return result.success;
    } catch (e) {
      _setError('Failed to delete contact: ${e.toString()}');
      _setLoading(false);
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
}