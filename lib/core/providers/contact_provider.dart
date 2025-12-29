import 'dart:async';
import 'package:flutter/material.dart';
import '../repositories/contact_repository.dart';
import '../../models/contact_model.dart';
import '../utils/app_logger.dart';
class ContactProvider extends ChangeNotifier {
  final ContactRepository _repository = ContactRepository();
  StreamSubscription<List<ContactModel>>? _contactsSubscription;
  List<ContactModel> _contacts = [];
  bool _isLoading = false;
  String? _error;
  List<ContactModel> get contacts => _contacts;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasContacts => _contacts.isNotEmpty;
  List<ContactModel> getFooterContacts() {
    final footerContacts = _contacts
        .where((contact) => contact.isFooterContact)
        .toList();
    footerContacts.sort((a, b) => a.name.compareTo(b.name));
    return footerContacts;
  }
  ContactProvider() {
    _initializeContacts();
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
  Future<void> _initializeContacts() async {
    _setLoading(true);
    _clearError();
    try {
      _contacts = await _repository.getAllContacts();
    } catch (e) {
      AppLogger.d('ContactProvider: Error loading contacts: $e');
      _setError('Failed to initialize contacts: ${e.toString()}');
      _contacts = [];
    } finally {
      _setLoading(false);
    }
    _contactsSubscription = _repository.watchContacts().listen(
      (contacts) {
        _contacts = contacts;
        notifyListeners();
      },
      onError: (error) {
        AppLogger.d('ContactProvider: Stream error: $error');
        _setError('Failed to receive real-time updates: $error');
      },
    );
  }
  Future<void> refreshContacts() async {
    _setLoading(true);
    _clearError();
    try {
      _contacts = await _repository.getAllContacts();
    } catch (e) {
      _setError('Failed to refresh contacts: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }
  Future<bool> addContact({
    required String name,
    required String fieldValue,
  }) async {
    _clearError();
    try {
      final result = await _repository.addContact(
        name: name,
        fieldValue: fieldValue,
      );
      if (result.success) {
        await refreshContacts();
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
  }) async {
    _clearError();
    try {
      final result = await _repository.updateContact(
        id: id,
        name: name,
        fieldValue: fieldValue,
      );
      if (result.success) {
        await refreshContacts();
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
    _clearError();
    try {
      final result = await _repository.deleteContact(id);
      if (result.success) {
        await refreshContacts();
      }
      return result.success;
    } catch (e) {
      _setError('Failed to delete contact: ${e.toString()}');
      return false;
    }
  }
  void clearError() {
    _clearError();
  }
  @override
  void dispose() {
    _contactsSubscription?.cancel();
    super.dispose();
  }
}