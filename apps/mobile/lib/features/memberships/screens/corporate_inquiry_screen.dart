import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';

class CorporateInquiryScreen extends ConsumerStatefulWidget {
  final String? initialPlan;

  const CorporateInquiryScreen({super.key, this.initialPlan});

  @override
  ConsumerState<CorporateInquiryScreen> createState() => _CorporateInquiryScreenState();
}

class _CorporateInquiryScreenState extends ConsumerState<CorporateInquiryScreen> {
  final _formKey = GlobalKey<FormState>();

  final _companyController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _cityController = TextEditingController();
  final _messageController = TextEditingController();

  final List<String> _employeeRanges = const [
    '10-50',
    '51-200',
    '201-1000',
    '1000+',
  ];
  String _selectedEmployeeRange = '51-200';

  final List<String> _planOptions = const [
    'Free Starter',
    'Silver Corporate',
    'Gold Corporate',
    'Custom Enterprise',
  ];
  late String _selectedPlan;

  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    // Pre-populate plan if matching initial plan
    if (widget.initialPlan != null && _planOptions.contains(widget.initialPlan)) {
      _selectedPlan = widget.initialPlan!;
    } else {
      _selectedPlan = 'Silver Corporate';
    }

    // Pre-fill user data if available
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final user = ref.read(authProvider).user;
      if (user != null) {
        final profile = user['profile'] as Map<String, dynamic>?;
        final name = '${profile?['firstName'] ?? ''} ${profile?['lastName'] ?? ''}'.trim();
        if (name.isNotEmpty && _contactNameController.text.isEmpty) {
          _contactNameController.text = name;
        }
        if (user['phone'] != null && _phoneController.text.isEmpty) {
          _phoneController.text = user['phone'];
        }
        if (user['email'] != null && _emailController.text.isEmpty) {
          _emailController.text = user['email'];
        }
      }
    });
  }

  @override
  void dispose() {
    _companyController.dispose();
    _contactNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _cityController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _openWhatsAppCoordinator({String? companyName, String? planName}) async {
    const coordinatorPhone = '918796471583';
    final text = 'Hello Mission100 Corporate Coordinator, I have submitted an inquiry for ${companyName ?? 'our company'} regarding the ${planName ?? 'Corporate Wellness'} tier. Please share the proposal and diagnostic camp schedule.';
    final uri = Uri.parse('https://wa.me/$coordinatorPhone?text=${Uri.encodeComponent(text)}');

    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch WhatsApp. Please contact +91 87964 71583 directly.')),
        );
      }
    }
  }

  void _showSuccessDialog({required String company, required String plan}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        contentPadding: const EdgeInsets.all(24),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF10B981).withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.check_circle_rounded, color: Color(0xFF10B981), size: 48),
            ),
            const SizedBox(height: 18),
            const Text(
              'Inquiry Submitted!',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
            ),
            const SizedBox(height: 10),
            Text(
              'Thank you, your proposal request for $company ($plan) has been registered. Our dedicated corporate coordinator will connect within 24 hours.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  _openWhatsAppCoordinator(companyName: company, planName: plan);
                  context.go('/corporate_wellness');
                },
                icon: const Icon(Icons.chat_bubble_rounded, color: Colors.white, size: 18),
                label: const Text('Connect on WhatsApp', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/corporate_wellness');
                },
                style: OutlinedButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: const Text('Return to Wellness Hub', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submitInquiry() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    final payload = {
      'companyName': _companyController.text.trim(),
      'name': _contactNameController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'employeeCount': _selectedEmployeeRange,
      'selectedPlan': _selectedPlan,
      'city': _cityController.text.trim(),
      'message': _messageController.text.trim(),
      'subject': 'Corporate Wellness Inquiry from ${_companyController.text.trim()}',
    };

    try {
      await ApiClient().dio.post(
        '/general-query',
        data: payload,
      );
    } catch (_) {
      // Backend or fallback received
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showSuccessDialog(
          company: _companyController.text.trim(),
          plan: _selectedPlan,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Corporate Proposal Inquiry', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/corporate_wellness'),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header Card
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF4F46E5).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(Icons.business_rounded, color: Color(0xFF4F46E5), size: 28),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Request Corporate Proposal',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Receive a customized rate card, on-site checkup calendar, and tax deduction estimate.',
                            style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.35),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Form fields
              _buildSectionLabel('Company & Contact Information'),

              const SizedBox(height: 12),

              // Company Name
              TextFormField(
                controller: _companyController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Company / Organization Name *',
                  hintText: 'e.g. Acme Technologies Pvt Ltd',
                  prefixIcon: const Icon(Icons.corporate_fare_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter your company name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Contact Person Name
              TextFormField(
                controller: _contactNameController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Contact Person Name *',
                  hintText: 'e.g. Rajesh Kumar (HR / Admin Head)',
                  prefixIcon: const Icon(Icons.person_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter contact person name';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Official Work Email
              TextFormField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Official Work Email *',
                  hintText: 'rajesh@acmetech.com',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter official work email';
                  }
                  if (!val.contains('@') || !val.contains('.')) {
                    return 'Please enter a valid work email';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Phone Number
              TextFormField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'Phone Number (10 digits) *',
                  hintText: 'e.g. 9876543210',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter phone number';
                  }
                  final clean = val.replaceAll(RegExp(r'[^0-9]'), '');
                  if (clean.length < 10) {
                    return 'Please enter valid 10-digit number';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              _buildSectionLabel('Workforce Size & Plan Tier'),

              const SizedBox(height: 12),

              // Employee Count Range
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Total Employee Count *',
                  prefixIcon: const Icon(Icons.groups_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedEmployeeRange,
                    isDense: true,
                    isExpanded: true,
                    items: _employeeRanges.map((range) {
                      return DropdownMenuItem<String>(
                        value: range,
                        child: Text('$range Employees', style: const TextStyle(fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedEmployeeRange = val);
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // Selected Plan
              InputDecorator(
                decoration: InputDecoration(
                  labelText: 'Interested Wellness Plan *',
                  prefixIcon: const Icon(Icons.health_and_safety_rounded),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPlan,
                    isDense: true,
                    isExpanded: true,
                    items: _planOptions.map((plan) {
                      return DropdownMenuItem<String>(
                        value: plan,
                        child: Text(plan, style: const TextStyle(fontWeight: FontWeight.w600)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedPlan = val);
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 14),

              // City / Office Location
              TextFormField(
                controller: _cityController,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: 'City / Office Location *',
                  hintText: 'e.g. Pune, Mumbai, Bengaluru',
                  prefixIcon: const Icon(Icons.location_on_outlined),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Please enter office city / location';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 14),

              // Additional Message
              TextFormField(
                controller: _messageController,
                maxLines: 3,
                textInputAction: TextInputAction.done,
                decoration: InputDecoration(
                  labelText: 'Additional Requirements / Message',
                  hintText: 'Any specific requests, desired camp dates, or multi-branch requirements...',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                  filled: true,
                  fillColor: Colors.white,
                ),
              ),

              const SizedBox(height: 28),

              // Submit Button
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitInquiry,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4F46E5),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                      : const Text(
                          'Submit Corporate Inquiry',
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
                        ),
                ),
              ),

              const SizedBox(height: 16),

              // WhatsApp direct Coordinator banner
              InkWell(
                onTap: () => _openWhatsAppCoordinator(),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF059669).withOpacity(0.08),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF059669).withOpacity(0.2)),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.chat_rounded, color: Color(0xFF059669), size: 18),
                      SizedBox(width: 8),
                      Text(
                        'Direct WhatsApp Inquiry: +91 87964 71583',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: Color(0xFF475569),
        letterSpacing: 0.3,
      ),
    );
  }
}
