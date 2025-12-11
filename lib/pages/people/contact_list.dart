import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vcard_project/models/contact_model.dart';
import 'package:vcard_project/pages/people/contacts_details_page.dart';
import 'package:vcard_project/pages/people/form_page.dart';
import 'package:vcard_project/providers/contact_provider.dart';
import 'package:vcard_project/utils/helper_functions.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  static const String routeName = '/';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;
  final TextEditingController _searchCtrl = TextEditingController();
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      Provider.of<ContactProvider>(context, listen: false).getAllContacts();
      _initialized = true;
    }
  }

  Future<void> _refresh() async {
    _fetchData();
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        title: const Text('Contacts',
            style: TextStyle(fontWeight: FontWeight.w600)),
        centerTitle: true,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          final emptyContact = ContactModel(
            name: "",
            mobile: "",
            email: "",
            address: "",
            company: "",
            designation: "",
            website: "",
            image: "",
          );
          context.goNamed(FormPage.routeName, extra: emptyContact);
        },
        backgroundColor: const Color(0xFF6B46C1),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      bottomNavigationBar: _buildBottomBar(theme),
      body: Consumer<ContactProvider>(
        builder: (context, provider, child) {
          final list = provider.filteredList;

          return SafeArea(
            child: Column(
              children: [
                _buildTopCard(),
                Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: _buildSearchField(provider),
                ),
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: _refresh,
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 250),
                      child: list.isEmpty
                          ? _buildEmptyState(provider)
                          : ListView.separated(
                              key: ValueKey(list.length),
                              padding:
                                  const EdgeInsets.fromLTRB(16, 0, 16, 120),
                              itemCount: list.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final contact = list[index];
                                return _ContactCard(
                                  contact: contact,
                                  onTap: () => context.goNamed(
                                    ContactDetailsPage.routeName,
                                    extra: contact.id,
                                  ),
                                  onEdit: () {
                                    context.goNamed(FormPage.routeName,
                                        extra: contact);
                                  },
                                  onToggleFavorite: () =>
                                      provider.updateFavorite(contact),
                                  onDelete: () async {
                                    final ok =
                                        await _showConfirmDelete(context);
                                    if (ok ?? false) {
                                      await provider.deleteContact(contact.id);
                                      showMsg(context, 'Contact deleted');
                                    }
                                  },
                                );
                              },
                            ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Container(
        height: 110,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
              colors: [Color(0xFF6B46C1), Color(0xFF9F8BF8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 18, offset: Offset(0, 8))
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Expanded(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Text('Your contacts',
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.w600)),
                    SizedBox(height: 6),
                    Text('Manage, call or share quickly',
                        style: TextStyle(color: Colors.white70, fontSize: 13)),
                  ]),
            ),
            ElevatedButton.icon(
              onPressed: _openImportPlaceholder,
              icon: const Icon(Icons.download_rounded),
              label: const Text('Import'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: const Color(0xFF6B46C1),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12))),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _buildSearchField(ContactProvider provider) {
    return Material(
      elevation: 2,
      borderRadius: BorderRadius.circular(12),
      child: TextField(
        controller: _searchCtrl,
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.search),
          hintText: 'Search contacts...',
          suffixIcon: _searchCtrl.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchCtrl.clear();
                    provider.filterContacts('');
                    setState(() {});
                  },
                )
              : null,
          border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14),
        ),
        onChanged: (v) => provider.filterContacts(v),
      ),
    );
  }

  Widget _buildEmptyState(ContactProvider provider) {
    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
      children: [
        Icon(Icons.person_off, size: 64, color: Colors.grey.shade400),
        const SizedBox(height: 18),
        Text('No contacts found',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 18,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 8),
        Text('Add a contact using the + button or import contacts.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade600)),
        const SizedBox(height: 18),
        Center(
          child: ElevatedButton(
            onPressed: _openImportPlaceholder,
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF6B46C1),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12))),
            child: const Text('Import contacts'),
          ),
        ),
      ],
    );
  }

  Widget _buildBottomBar(ThemeData theme) {
    return SizedBox(
      height: 84,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(18)),
          boxShadow: [
            BoxShadow(
                color: Colors.black12, blurRadius: 12, offset: Offset(0, -4))
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() => selectedIndex = 0);
                  _fetchData();
                },
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.person,
                          color: selectedIndex == 0
                              ? const Color(0xFF6B46C1)
                              : Colors.black54),
                      const SizedBox(height: 6),
                      Text('All',
                          style: TextStyle(
                              color: selectedIndex == 0
                                  ? const Color(0xFF6B46C1)
                                  : Colors.black54)),
                    ]),
              ),
            ),
            Expanded(
              child: InkWell(
                onTap: () {
                  setState(() => selectedIndex = 1);
                  _fetchData();
                },
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.favorite,
                          color: selectedIndex == 1
                              ? const Color(0xFF6B46C1)
                              : Colors.black54),
                      const SizedBox(height: 6),
                      Text('Favorites',
                          style: TextStyle(
                              color: selectedIndex == 1
                                  ? const Color(0xFF6B46C1)
                                  : Colors.black54)),
                    ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<bool?> _showConfirmDelete(BuildContext context) {
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete contact'),
        content: const Text('Are you sure you want to delete this contact?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel')),
          ElevatedButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Delete')),
        ],
      ),
    );
  }

  void _openImportPlaceholder() {
    showMsg(context, 'Import not implemented in this demo.');
  }

  void _fetchData() {
    switch (selectedIndex) {
      case 0:
        Provider.of<ContactProvider>(context, listen: false).getAllContacts();
        break;
      case 1:
        Provider.of<ContactProvider>(context, listen: false)
            .getAllFavoriteContacts();
        break;
    }
  }
}

class _ContactCard extends StatelessWidget {
  final ContactModel contact;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onToggleFavorite;
  final VoidCallback onDelete;

  const _ContactCard({
    required this.contact,
    required this.onTap,
    required this.onEdit,
    required this.onToggleFavorite,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Dismissible(
      key: ValueKey(contact.id),
      direction: DismissDirection.endToStart,
      background: Container(
        padding: const EdgeInsets.only(right: 20),
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
            color: Colors.red, borderRadius: BorderRadius.circular(12)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Delete contact'),
            content:
                const Text('Are you sure you want to delete this contact?'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('No')),
              ElevatedButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Yes')),
            ],
          ),
        );
      },
      onDismissed: (_) => onDelete(),
      child: Material(
        elevation: 2,
        borderRadius: BorderRadius.circular(12),
        child: ListTile(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          onTap: onTap,
          leading: CircleAvatar(
            radius: 26,
            backgroundColor: Colors.purple.shade50,
            child: const Icon(Icons.person, color: Colors.purple),
          ),
          title: Text(contact.name,
              style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(contact.mobile,
              maxLines: 1, overflow: TextOverflow.ellipsis),
          trailing: Row(mainAxisSize: MainAxisSize.min, children: [
            IconButton(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_outlined),
            ),
            IconButton(
              onPressed: onToggleFavorite,
              icon: Icon(
                  contact.favorite ? Icons.favorite : Icons.favorite_border,
                  color: contact.favorite ? Colors.red : Colors.black54),
            ),
          ]),
        ),
      ),
    );
  }
}
