import 'package:flutter/foundation.dart';
import 'package:vcard_project/db/db_helper.dart';
import '../models/contact_model.dart';

class ContactProvider extends ChangeNotifier {
  List<ContactModel> contactList = [];
  List<ContactModel> filteredList = []; // <-- NEW LIST FOR SEARCH

  final db = DbHelper();

  Future<int> insertContact(ContactModel contactModel) async {
    final rowId = await db.insertContact(contactModel);
    contactModel.id = rowId;
    contactList.add(contactModel);

    // refresh filtered list also
    filteredList = List.from(contactList);

    notifyListeners();
    return rowId;
  }

  Future<void> getAllContacts() async {
    contactList = await db.getAllContacts();

    // on load, filtered list = full list
    filteredList = List.from(contactList);

    notifyListeners();
  }

  Future<ContactModel> getContactById(int id) => db.getContactById(id);

  Future<void> getAllFavoriteContacts() async {
    contactList = await db.getAllFavoriteContacts();

    filteredList = List.from(contactList);

    notifyListeners();
  }

  Future<int> deleteContact(int id) async {
    final result = await db.deleteContact(id);

    contactList.removeWhere((c) => c.id == id);
    filteredList.removeWhere((c) => c.id == id);

    notifyListeners();
    return result;
  }

  Future<void> updateFavorite(ContactModel contactModel) async {
    final value = contactModel.favorite ? 0 : 1;
    await db.updateFavorite(contactModel.id, value);

    final index = contactList.indexOf(contactModel);
    contactList[index].favorite = !contactList[index].favorite;

    // update filtered list too
    final filteredIndex = filteredList.indexOf(contactModel);
    if (filteredIndex != -1) {
      filteredList[filteredIndex].favorite =
          !filteredList[filteredIndex].favorite;
    }

    notifyListeners();
  }

  // --------------------------
  // SEARCH FUNCTION
  // --------------------------

  void filterContacts(String query) {
    if (query.isEmpty) {
      filteredList = List.from(contactList);
    } else {
      filteredList = contactList
          .where((c) =>
              c.name.toLowerCase().contains(query.toLowerCase()) ||
              c.mobile.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    notifyListeners();
  }
}
