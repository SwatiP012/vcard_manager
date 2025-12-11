import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher_string.dart';
import 'package:vcard_project/models/contact_model.dart';
import 'package:vcard_project/providers/contact_provider.dart';
import '../../utils/helper_functions.dart';

class ContactDetailsPage extends StatefulWidget {
  static const String routeName = 'details';
  final int id;

  const ContactDetailsPage({
    super.key,
    required this.id,
  });

  @override
  State<ContactDetailsPage> createState() => _ContactDetailsPageState();
}

class _ContactDetailsPageState extends State<ContactDetailsPage> {
  late int id;

  @override
  void initState() {
    id = widget.id;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () async {
              final shouldDelete = await showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("Delete Contact"),
                  content: const Text(
                      "Are you sure you want to delete this contact?"),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel")),
                    TextButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text("Delete")),
                  ],
                ),
              );

              if (shouldDelete) {
                await Provider.of<ContactProvider>(context, listen: false)
                    .deleteContact(widget.id);

                // Reload contacts
                Provider.of<ContactProvider>(context, listen: false)
                    .getAllContacts();

                Navigator.pop(context); 
              }
            },
          )
        ],
      ),

      body: Consumer<ContactProvider>(
        builder: (context, provider, child) {
          return FutureBuilder<ContactModel?>(
            future: provider.getContactById(id),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: Text('Please wait...'));
              }

              if (snapshot.hasError) {
                return const Center(child: Text('Failed to load data'));
              }

              final contact = snapshot.data;

              if (contact == null) {
                return const Center(child: Text('Contact not found'));
              }

              return ListView(
                padding: const EdgeInsets.all(8.0),
                children: [
                  _buildContactImage(contact),

                  ListTile(
                    title: Text(
                      contact.mobile.isEmpty ? 'No mobile' : contact.mobile,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          onPressed: () {
                            contact.mobile.isNotEmpty
                                ? callContact(contact.mobile)
                                : showMsg(context, 'No mobile number');
                          },
                          icon: const Icon(Icons.call),
                        ),
                        IconButton(
                          onPressed: () {
                            contact.mobile.isNotEmpty
                                ? smsContact(contact.mobile)
                                : showMsg(context, 'No mobile number');
                          },
                          icon: const Icon(Icons.sms),
                        ),
                      ],
                    ),
                  ),

                  ListTile(
                    title: Text(
                      contact.email.isEmpty ? 'Not found' : contact.email,
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        contact.email.isNotEmpty
                            ? _sendEmail(contact.email)
                            : showMsg(context, 'No email address');
                      },
                      icon: const Icon(Icons.email),
                    ),
                  ),

                  ListTile(
                    title: Text(
                      contact.address.isEmpty ? 'Not found' : contact.address,
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        contact.address.isNotEmpty
                            ? _openMap(contact.address)
                            : showMsg(context, 'No address');
                      },
                      icon: const Icon(Icons.map),
                    ),
                  ),

                  ListTile(
                    title: Text(
                      contact.website.isEmpty ? 'Not found' : contact.website,
                    ),
                    trailing: IconButton(
                      onPressed: () {
                        contact.website.isNotEmpty
                            ? _openBrowser(contact.website)
                            : showMsg(context, 'No website');
                      },
                      icon: const Icon(Icons.web),
                    ),
                  ),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildContactImage(ContactModel contact) {
    try {
      if (contact.image.isNotEmpty) {
        final file = File(contact.image);

        if (file.existsSync()) {
          return Image.file(
            file,
            width: double.infinity,
            height: 250,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return _placeholderImage();
            },
          );
        }
      }
    } catch (e) {
      return _placeholderImage();
    }

    return _placeholderImage();
  }

  Widget _placeholderImage() => Container(
        width: double.infinity,
        height: 250,
        color: Colors.grey[300],
        child: const Icon(Icons.person, size: 80, color: Colors.white),
      );

  void callContact(String mobile) async {
    final url = 'tel:$mobile';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      showMsg(context, 'Cannot perform this task');
    }
  }

  void smsContact(String mobile) async {
    final url = 'sms:$mobile';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      showMsg(context, 'Cannot perform this task');
    }
  }

  void _sendEmail(String email) async {
    final url = 'mailto:$email';
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      showMsg(context, 'Could not perform this operation');
    }
  }

  void _openBrowser(String website) async {
    final url = website.startsWith("http") ? website : "https://$website";
    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      showMsg(context, 'Could not perform this operation');
    }
  }

  void _openMap(String address) async {
    String url;
    if (Platform.isAndroid) {
      url = 'geo:0,0?q=$address';
    } else {
      url = 'http://maps.apple.com/?q=$address';
    }

    if (await canLaunchUrlString(url)) {
      await launchUrlString(url);
    } else {
      showMsg(context, 'Could not perform this operation');
    }
  }
}
