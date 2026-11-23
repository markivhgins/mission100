import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';

class PartnershipsScreen extends StatefulWidget {
  const PartnershipsScreen({super.key});

  @override
  State<PartnershipsScreen> createState() => _PartnershipsScreenState();
}

class _PartnershipsScreenState extends State<PartnershipsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _orgController = TextEditingController();
  final _cityController = TextEditingController();
  final _detailsController = TextEditingController();

  bool _isSubmitting = false;

  final List<String> _partnershipTypes = [
    'Diagnostic Franchise Inquiry',
    'Hospital & Lab Tie-up',
    'Join as Visiting Doctor / Specialist',
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _orgController.dispose();
    _cityController.dispose();
    _detailsController.dispose();
    super.dispose();
  }

  String get _currentPartnershipType => _partnershipTypes[_tabController.index];

  Future<void> _submitPartnershipLead() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    try {
      final response = await api.post(
        '/general-query',
        data: {
          'name': _nameController.text.trim(),
          'phone': _phoneController.text.trim(),
          'email': _emailController.text.trim(),
          'companyName': _orgController.text.trim(),
          'city': _cityController.text.trim(),
          'subject': 'Partnership Lead: $_currentPartnershipType',
          'message': 'Partnership Type: $_currentPartnershipType\n'
              'Organization / Practice: ${_orgController.text.trim()}\n'
              'City: ${_cityController.text.trim()}\n'
              'Details: ${_detailsController.text.trim()}',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.data['success'] == true) {
        _nameController.clear();
        _phoneController.clear();
        _emailController.clear();
        _orgController.clear();
        _cityController.clear();
        _detailsController.clear();

        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
            title: const Row(
              children: [
                Icon(Icons.handshake_rounded, color: Color(0xFF059669), size: 28),
                SizedBox(width: 10),
                Text('Inquiry Received', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
              ],
            ),
            content: Text(
              'Thank you for your interest in partnering with Mission 100 Hospital. Our Head of Strategic Alliances will review your proposal and contact you within 24 business hours.',
              style: const TextStyle(height: 1.5, color: Color(0xFF334155)),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('OK', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF059669))),
              ),
            ],
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['error'] ?? 'Submission failed'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error: $e'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Strategic Partnerships',
          style: TextStyle(color: Color(0xFF0F172A), fontWeight: FontWeight.w700, fontSize: 17),
        ),
        backgroundColor: Colors.white,
        elevation: 0.5,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Color(0xFF0F172A), size: 20),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Intro Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF064E3B), Color(0xFF047857)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF059669).withValues(alpha: 0.25),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.hub_rounded, color: Colors.white, size: 28),
                      SizedBox(width: 10),
                      Text(
                        'Partner With Mission 100',
                        style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Collaborate with India’s pioneering longevity and preventive diagnostics network. Expand diagnostic accessibility, integrate hospital infrastructure, or consult as an elite medical specialist.',
                    style: TextStyle(color: Colors.white.withValues(alpha: 0.9), fontSize: 13, height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Tab Selector Cards
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: TabBar(
                controller: _tabController,
                indicatorColor: const Color(0xFF059669),
                indicatorWeight: 3,
                labelColor: const Color(0xFF059669),
                unselectedLabelColor: const Color(0xFF64748B),
                labelStyle: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12),
                unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 12),
                tabs: const [
                  Tab(text: 'Franchise'),
                  Tab(text: 'Hospital Tie-up'),
                  Tab(text: 'Visiting Doctor'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Dynamic Tab Content Card
            _buildTabOverviewCard(_tabController.index),
            const SizedBox(height: 20),

            // Lead Form Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.edit_note_rounded, color: Color(0xFF059669), size: 22),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Partnership Application: $_currentPartnershipType',
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Please share your profile/organization credentials to initiate discussions.',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 18),

                    _buildFieldLabel('Full Name / Representative Name'),
                    _buildTextField(_nameController, 'e.g. Dr. Rajesh Verma', Icons.person_outline_rounded, (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter name';
                      return null;
                    }),
                    const SizedBox(height: 12),

                    _buildFieldLabel('Contact Number (10 digits)'),
                    _buildTextField(_phoneController, '9876543210', Icons.phone_outlined, (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter phone number';
                      if (val.replaceAll(RegExp(r'\D'), '').length < 10) return 'Enter a valid 10-digit number';
                      return null;
                    }, keyboardType: TextInputType.phone, prefixText: '+91 '),
                    const SizedBox(height: 12),

                    _buildFieldLabel('Business / Official Email'),
                    _buildTextField(_emailController, 'rajesh@clinic.com', Icons.email_outlined, (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter email';
                      if (!val.contains('@')) return 'Enter a valid email';
                      return null;
                    }, keyboardType: TextInputType.emailAddress),
                    const SizedBox(height: 12),

                    _buildFieldLabel(_tabController.index == 2
                        ? 'Medical Specialization & Reg Number'
                        : 'Hospital / Clinic / Organization Name'),
                    _buildTextField(_orgController, _tabController.index == 2 ? 'e.g. MD Cardiology (MCI-12345)' : 'e.g. Apex Diagnostics Centre', Icons.business_rounded, (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter details';
                      return null;
                    }),
                    const SizedBox(height: 12),

                    _buildFieldLabel('City & State'),
                    _buildTextField(_cityController, 'e.g. South Delhi, Delhi NCR', Icons.location_city_rounded, (val) {
                      if (val == null || val.trim().isEmpty) return 'Please enter location';
                      return null;
                    }),
                    const SizedBox(height: 12),

                    _buildFieldLabel('Proposal / Partnership Scope'),
                    TextFormField(
                      controller: _detailsController,
                      maxLines: 4,
                      decoration: InputDecoration(
                        hintText: 'Describe your existing patient volume, facility square footage, or clinical practice focus...',
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5)),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) return 'Please provide proposal details';
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting ? null : _submitPartnershipLead,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF059669),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Submit Partnership Inquiry', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildTabOverviewCard(int tabIndex) {
    String title;
    String desc;
    List<String> benefits;
    IconData icon;

    if (tabIndex == 0) {
      title = 'Diagnostic Collection Franchise';
      desc = 'Launch a Mission 100 sample collection center in your city. Benefit from centralized NABL accredited laboratory processing, proprietary software, and verified lead flow.';
      benefits = [
        'Zero lab capex: Centralized processing by Mission 100 core facility',
        'End-to-end cloud LIMS & patient barcode booking platform',
        'High return on investment with guaranteed pathology revenue share',
        'Local marketing & direct customer app dispatch in your pin code',
      ];
      icon = Icons.storefront_rounded;
    } else if (tabIndex == 1) {
      title = 'Hospital & Diagnostic Lab Tie-up';
      desc = 'Partner your hospital, nursing home, or diagnostic imaging center with Mission 100. Provide your outpatients with longevity risk modeling and home test options.';
      benefits = [
        'Outsourced specialized pathology (ApoB, Lp(a), Telomere, CGM)',
        'Seamless integration with our Telemedicine EHR infrastructure',
        'Joint corporate health camp and executive screening agreements',
        'Cross-referral network for secondary and tertiary clinical procedures',
      ];
      icon = Icons.local_hospital_rounded;
    } else {
      title = 'Join as Visiting Doctor / Healthcare Specialist';
      desc = 'Connect with thousands of patients proactively managing chronic disease prevention, cardiovascular risk, and longevity optimization.';
      benefits = [
        'Flexible hours: Set your own teleconsultation and clinic availability',
        'Pre-screened patients with complete digital pathology profiles',
        'Transparent weekly payout and performance incentives',
        'Full administrative support and automated prescription dispatch',
      ];
      icon = Icons.medical_services_rounded;
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: const Color(0xFFECFDF5),
                child: Icon(icon, color: const Color(0xFF059669), size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            desc,
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.45),
          ),
          const SizedBox(height: 14),
          const Divider(height: 1, color: Color(0xFFF1F5F9)),
          const SizedBox(height: 12),
          const Text('Key Partnership Benefits:', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 13, color: Color(0xFF1E293B))),
          const SizedBox(height: 8),
          ...benefits.map((b) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 4, right: 8),
                      child: Icon(Icons.check_circle_rounded, size: 15, color: Color(0xFF059669)),
                    ),
                    Expanded(
                      child: Text(
                        b,
                        style: const TextStyle(fontSize: 12.5, color: Color(0xFF334155), height: 1.4),
                      ),
                    ),
                  ],
                ),
              )),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
      ),
    );
  }

  Widget _buildTextField(
    TextEditingController controller,
    String hint,
    IconData icon,
    String? Function(String?) validator, {
    TextInputType keyboardType = TextInputType.text,
    String? prefixText,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        prefixText: prefixText,
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF64748B)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFCBD5E1))),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF059669), width: 1.5)),
        filled: true,
        fillColor: const Color(0xFFF8FAFC),
      ),
      validator: validator,
    );
  }
}
