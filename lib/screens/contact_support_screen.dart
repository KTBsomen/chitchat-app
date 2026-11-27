import 'package:chitchat/appstate/variables.dart';
import 'package:chitchat/constants/colors.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

/// In-app Contact & Support form posting multipart/form-data directly to the
/// GetLostLeads endpoint without launching an external website.
class ContactSupportScreen extends StatefulWidget {
  final String? initialSubject;

  const ContactSupportScreen({super.key, this.initialSubject});

  @override
  State<ContactSupportScreen> createState() => _ContactSupportScreenState();
}

class _ContactSupportScreenState extends State<ContactSupportScreen> {
  static const String _formEndpoint =
      'https://getlostleads.com/f/6a3bb09ac3214e2137aa8f48';

  static const List<String> _subjects = [
    'Feedback and Suggestion',
    'Account Deletion Request',
    'Account Recovery',
    'Contact and Support',
  ];

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _messageController = TextEditingController();

  String? _selectedSubject;
  bool _isSubmitting = false;
  String? _errorMessage;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialSubject != null &&
        _subjects.contains(widget.initialSubject)) {
      _selectedSubject = widget.initialSubject;
    }

    final profile = AppVariables.get<Map<String, dynamic>>('profile');
    if (profile != null) {
      final name = profile['name']?.toString().trim();
      final email = profile['email']?.toString().trim();
      if (name != null && name.isNotEmpty) {
        _nameController.text = name;
      }
      if (email != null && email.isNotEmpty) {
        _emailController.text = email;
      }
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    FocusScope.of(context).unfocus();

    final name = _nameController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final message = _messageController.text.trim();

    if (_selectedSubject == null ||
        _selectedSubject!.isEmpty ||
        name.isEmpty ||
        email.isEmpty) {
      setState(() {
        _isSuccess = false;
        _errorMessage =
            'Please fill in Subject, Name, and Email before submitting.';
      });
      return;
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() {
        _isSuccess = false;
        _errorMessage = 'Please enter a valid email address.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
      _isSuccess = false;
    });

    try {
      final formData = FormData.fromMap({
        'subject': _selectedSubject!,
        'name': name,
        'email': email,
        if (phone.isNotEmpty) 'phone': phone,
        if (message.isNotEmpty) 'message': message,
      });

      final dio = Dio();
      final response = await dio.post(
        _formEndpoint,
        data: formData,
        options: Options(
          contentType: 'multipart/form-data',
          headers: const {'Accept': 'application/json'},
          followRedirects: true,
          validateStatus: (status) => status != null && status < 400,
        ),
      );

      if (!mounted) return;

      if (response.statusCode != null && response.statusCode! < 400) {
        setState(() {
          _isSubmitting = false;
          _isSuccess = true;
          _errorMessage = null;
          _phoneController.clear();
          _messageController.clear();
        });
      } else {
        setState(() {
          _isSubmitting = false;
          _errorMessage = 'Failed to send request. Please try again.';
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isSubmitting = false;
        _errorMessage =
            'Could not send your request. Please check your internet connection and try again.';
      });
    }
  }

  InputDecoration _inputDecoration({
    required String hintText,
    IconData? prefixIcon,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(color: Colors.white54, fontSize: 14),
      prefixIcon:
          prefixIcon != null ? Icon(prefixIcon, color: Colors.white60) : null,
      filled: true,
      fillColor: Colors.white.withValues(alpha: 0.07),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildLabel(String label, {bool required = false, String? note}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: RichText(
        text: TextSpan(
          text: label,
          style: const TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
          children: [
            if (required)
              const TextSpan(
                text: ' *',
                style: TextStyle(color: Colors.redAccent),
              ),
            if (note != null)
              TextSpan(
                text: ' $note',
                style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.normal,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Contact & Support',
          style: TextStyle(
            color: Colors.white,
            fontFamily: 'Poppins',
            fontWeight: FontWeight.w600,
            fontSize: 20,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Need help, have feedback, or want to request account deletion/recovery? Send us a message below.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 24),
                _buildLabel('Subject', required: true),
                DropdownButtonFormField<String>(
                  initialValue: _selectedSubject,
                  dropdownColor: const Color.fromARGB(255, 24, 24, 62),
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  iconEnabledColor: Colors.white70,
                  decoration: _inputDecoration(
                    hintText: 'Select a subject',
                    prefixIcon: Icons.topic_outlined,
                  ),
                  hint: const Text(
                    'Select a subject',
                    style: TextStyle(color: Colors.white54, fontSize: 14),
                  ),
                  items: _subjects
                      .map(
                        (subject) => DropdownMenuItem<String>(
                          value: subject,
                          child: Text(subject),
                        ),
                      )
                      .toList(),
                  onChanged: _isSubmitting
                      ? null
                      : (value) {
                          setState(() {
                            _selectedSubject = value;
                            _errorMessage = null;
                          });
                        },
                ),
                const SizedBox(height: 18),
                _buildLabel('Name', required: true),
                TextFormField(
                  controller: _nameController,
                  enabled: !_isSubmitting,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hintText: 'Your name',
                    prefixIcon: Icons.person_outline,
                  ),
                ),
                const SizedBox(height: 18),
                _buildLabel('Email', required: true),
                TextFormField(
                  controller: _emailController,
                  enabled: !_isSubmitting,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hintText: 'Your email',
                    prefixIcon: Icons.email_outlined,
                  ),
                ),
                const SizedBox(height: 18),
                _buildLabel('Phone Number', note: '(optional)'),
                TextFormField(
                  controller: _phoneController,
                  enabled: !_isSubmitting,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  decoration: _inputDecoration(
                    hintText: 'Your phone number',
                    prefixIcon: Icons.phone_outlined,
                  ),
                ),
                const SizedBox(height: 18),
                _buildLabel('Message'),
                TextFormField(
                  controller: _messageController,
                  enabled: !_isSubmitting,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                  maxLines: 5,
                  minLines: 4,
                  textInputAction: TextInputAction.newline,
                  decoration: _inputDecoration(hintText: 'Your message'),
                ),
                const SizedBox(height: 20),
                if (_errorMessage != null)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.error.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.error.withValues(alpha: 0.6),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          color: Colors.redAccent,
                          size: 20,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _errorMessage!,
                            style: const TextStyle(
                              color: Colors.redAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                if (_isSuccess)
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: AppColors.success.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: AppColors.success.withValues(alpha: 0.6),
                      ),
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.greenAccent,
                          size: 20,
                        ),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Thanks — your request has been sent. We'll get back to you soon.",
                            style: TextStyle(
                              color: Colors.greenAccent,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                SizedBox(
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isSubmitting ? null : _submitForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor:
                          AppColors.primary.withValues(alpha: 0.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isSubmitting
                        ? const SizedBox(
                            height: 22,
                            width: 22,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: Colors.white,
                            ),
                          )
                        : const Text(
                            'Submit Request',
                            style: TextStyle(
                              fontFamily: 'Poppins',
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

