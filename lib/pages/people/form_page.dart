import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:vcard_project/models/contact_model.dart';
import 'package:vcard_project/pages/people/contact_list.dart';
import 'package:vcard_project/providers/contact_provider.dart';
import 'package:vcard_project/utils/constants.dart';
import 'package:vcard_project/utils/helper_functions.dart';

class FormPage extends StatefulWidget {
  static const String routeName = 'form';
  final ContactModel contactModel;

  const FormPage({super.key, required this.contactModel});

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final mobileController = TextEditingController();
  final emailController = TextEditingController();
  final addressController = TextEditingController();
  final companyController = TextEditingController();
  final designationController = TextEditingController();
  final webController = TextEditingController();

  @override
  void initState() {
    nameController.text = widget.contactModel.name;
    mobileController.text = widget.contactModel.mobile;
    emailController.text = widget.contactModel.email;
    addressController.text = widget.contactModel.address;
    companyController.text = widget.contactModel.company;
    designationController.text = widget.contactModel.designation;
    webController.text = widget.contactModel.website;
    super.initState();
  }

  @override
  void dispose() {
    nameController.dispose();
    mobileController.dispose();
    emailController.dispose();
    addressController.dispose();
    companyController.dispose();
    designationController.dispose();
    webController.dispose();
    super.dispose();
  }

  String? _validateName(String? v) {
    if (v == null || v.trim().isEmpty) return emptyErrMsgField;
    if (v.trim().length < 2) return 'Enter at least 2 characters';
    return null;
  }

  String? _validateMobile(String? v) {
    if (v == null || v.trim().isEmpty) return emptyErrMsgField;
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return 'Enter a valid mobile';
    return null;
  }

  String? _validateEmail(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final emailRE = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRE.hasMatch(v.trim())) return 'Enter a valid email';
    return null;
  }

  String? _validateWebsite(String? v) {
    if (v == null || v.trim().isEmpty) return null;
    final webRE = RegExp(r'^(https?:\/\/)?([\w-]+\.)+[\w-]{2,}\/?$');
    if (!webRE.hasMatch(v.trim())) return 'Enter a valid url';
    return null;
  }

  Future<void> saveContact() async {
    if (!_formKey.currentState!.validate()) return;

    widget.contactModel.name = nameController.text.trim();
    widget.contactModel.mobile = mobileController.text.trim();
    widget.contactModel.email = emailController.text.trim();
    widget.contactModel.address = addressController.text.trim();
    widget.contactModel.company = companyController.text.trim();
    widget.contactModel.designation = designationController.text.trim();
    widget.contactModel.website = webController.text.trim();

    try {
      final id = await Provider.of<ContactProvider>(context, listen: false)
          .insertContact(widget.contactModel);
      if (id > 0) {
        showMsg(context, 'Saved');
        context.goNamed(HomePage.routeName);
      } else {
        showMsg(context, 'Failed to save');
      }
    } catch (e) {
      showMsg(context, 'Failed to save');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
            widget.contactModel.id == null ? 'Add Contact' : 'Edit Contact'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black87,
        actions: [
          TextButton(
            onPressed: saveContact,
            child: const Text('Save',
                style: TextStyle(fontWeight: FontWeight.bold)),
          )
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
              child: ConstrainedBox(
                constraints:
                    BoxConstraints(minHeight: constraints.maxHeight - 40),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildAvatarSection(),
                      const SizedBox(height: 18),
                      Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildTextField(
                                controller: nameController,
                                label: 'Name',
                                hint: 'Full name',
                                validator: _validateName,
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: mobileController,
                                label: 'Mobile',
                                hint: '+91 9xxxxxxx',
                                keyboardType: TextInputType.phone,
                                validator: _validateMobile,
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: emailController,
                                label: 'Email',
                                hint: 'name@example.com',
                                keyboardType: TextInputType.emailAddress,
                                validator: _validateEmail,
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: addressController,
                                label: 'Address',
                                hint: 'Street, city',
                                keyboardType: TextInputType.streetAddress,
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: companyController,
                                label: 'Company',
                                hint: 'Company name',
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: designationController,
                                label: 'Designation',
                                hint: 'Role / title',
                                textInputAction: TextInputAction.next),
                            const SizedBox(height: 12),
                            _buildTextField(
                                controller: webController,
                                label: 'Website',
                                hint: 'https://example.com',
                                validator: _validateWebsite,
                                keyboardType: TextInputType.url,
                                textInputAction: TextInputAction.done),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => context.pop(),
                              child: const Text('Cancel'),
                              style: OutlinedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: saveContact,
                              child: const Text('Save Contact',
                                  style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  backgroundColor: const Color(0xFF6B46C1)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                    color: Colors.black12, blurRadius: 10, offset: Offset(0, 6))
              ],
            ),
            child: CircleAvatar(
              radius: 46,
              backgroundColor: Colors.purple.shade50,
              child: const Icon(Icons.person, size: 46, color: Colors.purple),
            ),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: () =>
                showMsg(context, 'Image picker not implemented in demo.'),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Add photo'),
          ),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? hint,
    String? Function(String?)? validator,
    TextInputType keyboardType = TextInputType.text,
    TextInputAction? textInputAction,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        prefixIcon: _iconForLabel(label),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        contentPadding:
            const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      ),
      validator: validator,
    );
  }

  Widget? _iconForLabel(String label) {
    switch (label.toLowerCase()) {
      case 'name':
        return const Icon(Icons.person);
      case 'mobile':
        return const Icon(Icons.phone);
      case 'email':
        return const Icon(Icons.email);
      case 'address':
        return const Icon(Icons.home);
      case 'company':
        return const Icon(Icons.location_city);
      case 'designation':
        return const Icon(Icons.work_outline);
      case 'website':
        return const Icon(Icons.web);
      default:
        return null;
    }
  }
}
