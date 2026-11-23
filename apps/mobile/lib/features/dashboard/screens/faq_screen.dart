import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class FaqItem {
  final String category;
  final String question;
  final String answer;

  const FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}

class FaqScreen extends StatefulWidget {
  const FaqScreen({super.key});

  @override
  State<FaqScreen> createState() => _FaqScreenState();
}

class _FaqScreenState extends State<FaqScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final List<String> _categories = [
    'All',
    'Checkups & Lab Tests',
    'Doctor Teleconsultations',
    'Care Plans & Memberships',
    'Corporate Wellness',
    'Payments & Refunds',
    'Preventive Longevity',
  ];

  final List<FaqItem> _allFaqs = const [
    // 1. Checkups & Lab Tests
    FaqItem(
      category: 'Checkups & Lab Tests',
      question: 'Do I need to fast before my scheduled blood tests?',
      answer: 'Yes. For comprehensive full body checkups, lipid profiles, and fasting glucose tests, a 10 to 12 hour overnight fast is strictly required. You may drink plain water to remain adequately hydrated, but avoid tea, coffee, milk, and breakfast until sample collection is completed.',
    ),
    FaqItem(
      category: 'Checkups & Lab Tests',
      question: 'How does home sample collection work and what is the timing?',
      answer: 'Our certified, vaccinated phlebotomists arrive at your doorstep equipped with barcode-sealed, temperature-controlled sample vacuettes. Home sample collection slots are available every morning between 6:00 AM and 11:30 AM across Delhi NCR.',
    ),
    FaqItem(
      category: 'Checkups & Lab Tests',
      question: 'When and how will I receive my diagnostic reports?',
      answer: 'Standard hematology and biochemistry reports are verified by clinical pathologists and uploaded to your mobile app within 12 to 24 hours. You can view, share, or download the smart PDF report directly from the "Medical Records" tab.',
    ),
    FaqItem(
      category: 'Checkups & Lab Tests',
      question: 'Can I reschedule my home sample collection date or time?',
      answer: 'Yes. You can reschedule your home collection slot free of charge by contacting support at least 4 hours prior to your scheduled slot. Our dispatch team will assign a new convenient time window.',
    ),

    // 2. Doctor Teleconsultations
    FaqItem(
      category: 'Doctor Teleconsultations',
      question: 'How do online video doctor consultations work?',
      answer: 'Once booked, your upcoming consultation appears in your "Appointments" tab. At the scheduled time, tap "Join Video Call" to launch our secure, end-to-end encrypted medical consultation room. Your doctor can review your health history and reports during the session.',
    ),
    FaqItem(
      category: 'Doctor Teleconsultations',
      question: 'Is the digital prescription legally valid at local pharmacies?',
      answer: 'Yes. All digital prescriptions generated on Mission100 Hospital conform strictly to the National Medical Commission (NMC) Telemedicine Practice Guidelines 2020. They are digitally signed by licensed doctors and recognized by retail and online pharmacies across India.',
    ),
    FaqItem(
      category: 'Doctor Teleconsultations',
      question: 'What is the complimentary follow-up window after my consultation?',
      answer: 'Every doctor consultation includes a 7-day complimentary text follow-up window. If your doctor recommended lab tests, you can share the reports and receive dosage confirmation without paying an additional consultation fee.',
    ),
    FaqItem(
      category: 'Doctor Teleconsultations',
      question: 'What happens if I experience network disruption during the call?',
      answer: 'If the video session drops, our platform automatically attempts reconnection. Furthermore, our support coordinator will place an immediate direct telephonic bridge between you and the consulting physician so your care is never interrupted.',
    ),

    // 3. Care Plans & Memberships
    FaqItem(
      category: 'Care Plans & Memberships',
      question: 'What is the validity period of Mission100 health memberships?',
      answer: 'All individual and family memberships (Silver Care, Gold Care, Platinum Care, Pro Fitness) remain valid for exactly 365 calendar days from the moment of activation.',
    ),
    FaqItem(
      category: 'Care Plans & Memberships',
      question: 'How do I monitor my membership quotas and benefits?',
      answer: 'Your "Memberships Hub" screen features interactive usage meters showing remaining free doctor consultations, diagnostic checkup vouchers, and priority concierge access in real time.',
    ),
    FaqItem(
      category: 'Care Plans & Memberships',
      question: 'Can my family members use my membership benefits?',
      answer: 'Our Gold and Platinum memberships include primary member plus family coverage (spouse and dependent parents/children). You can link family profiles in your app under "Family Health Accounts".',
    ),
    FaqItem(
      category: 'Care Plans & Memberships',
      question: 'Can unused membership benefits roll over to the following year?',
      answer: 'Annual membership quotas are valid during the 12-month tenure. Benefits cannot be converted to cash or rolled over into subsequent years upon renewal.',
    ),

    // 4. Corporate Wellness
    FaqItem(
      category: 'Corporate Wellness',
      question: 'How do onsite corporate health screening camps work?',
      answer: 'Our mobile clinical team visits your corporate headquarters with diagnostic equipment, portable ECG machines, and phlebotomists. Employees undergo non-disruptive 15-minute biometric assessments during business hours.',
    ),
    FaqItem(
      category: 'Corporate Wellness',
      question: 'How are company employees onboarded into the wellness portal?',
      answer: 'Employers provide an employee roster or domain whitelist. Employees register using their corporate email and instantly receive their designated wellness benefits, checkup quotas, and teleconsultation allowances.',
    ),
    FaqItem(
      category: 'Corporate Wellness',
      question: 'Do employers get access to employee medical records?',
      answer: 'No. Employee confidentiality and medical privacy are absolute. Employers only receive anonymized, aggregated organizational Health Index reports highlighting stress, ergonomics, and metabolic risks without identifying individuals.',
    ),

    // 5. Payments & Refunds
    FaqItem(
      category: 'Payments & Refunds',
      question: 'What payment methods does Mission100 Hospital accept?',
      answer: 'We support all major payment modes via Razorpay secure checkout: UPI (Google Pay, PhonePe, Paytm), Credit Cards, Debit Cards, Net Banking across 50+ banks, and corporate credit vouchers.',
    ),
    FaqItem(
      category: 'Payments & Refunds',
      question: 'What is the cancellation and refund policy for appointments?',
      answer: 'Confirmed doctor consultations and diagnostic packages are non-refundable because dedicated medical practitioners and technicians are allocated. However, appointments can be rescheduled free of charge if requested 24 hours prior.',
    ),
    FaqItem(
      category: 'Payments & Refunds',
      question: 'How are failed transactions and double charges handled?',
      answer: 'If funds are debited but a booking fails to generate, Razorpay automatically initiates an auto-refund to your original bank account within 3 to 5 banking days. For duplicate charges, our support desk verifies and settles credits immediately.',
    ),

    // 6. Preventive Longevity
    FaqItem(
      category: 'Preventive Longevity',
      question: 'What is Longevity Modeling at Mission100 Hospital?',
      answer: 'Longevity modeling uses preventive pathology, biological age indicators, and metabolic biomarkers to identify premature organ wear-and-tear years before chronic diseases manifest, helping individuals live actively to 100.',
    ),
    FaqItem(
      category: 'Preventive Longevity',
      question: 'How does the Heart Attack Prevention assessment work?',
      answer: 'Our cardiac protocol integrates advanced resting 12-lead ECG, lipid subfractions (ApoB, Lp(a)), high-sensitivity CRP, and lifestyle risk modeling to calculate your proactive Heart Health Score.',
    ),
  ];

  List<FaqItem> get _filteredFaqs {
    return _allFaqs.where((faq) {
      final matchesCategory = _selectedCategory == 'All' || faq.category == _selectedCategory;
      final matchesSearch = _searchQuery.isEmpty ||
          faq.question.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          faq.answer.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final faqs = _filteredFaqs;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Frequently Asked Questions',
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
      body: CustomScrollView(
        slivers: [
          // Search & Category Header
          SliverToBoxAdapter(
            child: Container(
              color: Colors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (val) => setState(() => _searchQuery = val.trim()),
                    decoration: InputDecoration(
                      hintText: 'Search questions, tests, refunds...',
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search_rounded, color: Color(0xFF64748B), size: 20),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear_rounded, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      filled: true,
                      fillColor: const Color(0xFFF1F5F9),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Horizontal Category Pills
                  SizedBox(
                    height: 36,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: _categories.length,
                      itemBuilder: (context, index) {
                        final cat = _categories[index];
                        final isSelected = _selectedCategory == cat;

                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(
                              cat,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                                color: isSelected ? Colors.white : const Color(0xFF334155),
                              ),
                            ),
                            selected: isSelected,
                            onSelected: (_) => setState(() => _selectedCategory = cat),
                            backgroundColor: const Color(0xFFF8FAFC),
                            selectedColor: const Color(0xFF059669),
                            showCheckmark: false,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                              side: BorderSide(color: isSelected ? const Color(0xFF059669) : const Color(0xFFE2E8F0)),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),

          // FAQ Accordion List
          if (faqs.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.help_outline_rounded, size: 48, color: Color(0xFF94A3B8)),
                    const SizedBox(height: 12),
                    Text(
                      'No answers found for "$_searchQuery"',
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                          _selectedCategory = 'All';
                        });
                      },
                      child: const Text('Reset filters', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final item = faqs[index];
                    return Card(
                      elevation: 0,
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      color: Colors.white,
                      clipBehavior: Clip.antiAlias,
                      child: ExpansionTile(
                        tilePadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                        childrenPadding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                        iconColor: const Color(0xFF059669),
                        collapsedIconColor: const Color(0xFF64748B),
                        title: Text(
                          item.question,
                          style: const TextStyle(
                            fontSize: 14.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF0F172A),
                            height: 1.35,
                          ),
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            item.category,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF059669),
                            ),
                          ),
                        ),
                        children: [
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),
                          Text(
                            item.answer,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: Color(0xFF334155),
                              height: 1.55,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  childCount: faqs.length,
                ),
              ),
            ),

          // Still Have Questions Callout
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFECFDF5),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFA7F3D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.headset_mic_rounded, color: Color(0xFF059669), size: 24),
                        SizedBox(width: 10),
                        Text(
                          'Have a specific question?',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF065F46),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Our clinical helpdesk is available 24/7 on WhatsApp and direct helpline.',
                      style: TextStyle(fontSize: 12.5, color: Color(0xFF047857)),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final message = Uri.encodeComponent('Hello Mission100 Team, I have a question regarding services.');
                              launchUrl(Uri.parse('https://wa.me/918796471583?text=$message'), mode: LaunchMode.externalApplication);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF25D366),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.chat_bubble_rounded, size: 16),
                            label: const Text('WhatsApp Us', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => context.push('/support'),
                            style: OutlinedButton.styleFrom(
                              side: const BorderSide(color: Color(0xFF059669), width: 1.5),
                              foregroundColor: const Color(0xFF059669),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                            icon: const Icon(Icons.mail_outline_rounded, size: 16),
                            label: const Text('Send Query', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
