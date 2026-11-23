import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';

class DoctorDetailScreen extends StatefulWidget {
  final String doctorId;
  final dynamic doctor;

  const DoctorDetailScreen({super.key, required this.doctorId, this.doctor});

  @override
  State<DoctorDetailScreen> createState() => _DoctorDetailScreenState();
}

class _DoctorDetailScreenState extends State<DoctorDetailScreen> {
  bool _isSharing = false;
  Map<String, dynamic>? _resolvedDoctor;
  bool _isLoadingDoctor = false;

  static final List<Map<String, dynamic>> _staticDoctors = [
    {
      '_id': 'static-1',
      'user': {'profile': {'firstName': 'Souvik', 'lastName': 'Mahapatra'}},
      'specialization': 'General Physician (MBBS)',
      'experience': 8,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.9',
      'qualification': 'MBBS, MD',
      'bio': 'Dr. Souvik Mahapatra is an experienced general physician with 8+ years of practice. Specializes in preventive care, lifestyle medicine and chronic disease management.',
      'about': '"Comprehensive Medical Care & Patient Management" — Dedicated General Physician committed to holistic healthcare and preventive medicine.',
      'specialties': ['Comprehensive Medical Care', 'Patient Management', 'Preventive Healthcare'],
      'imagePath': 'assets/souvik.jpeg'
    },
    {
      '_id': 'static-2',
      'user': {'profile': {'firstName': 'Ayushi', 'lastName': 'Gangwar'}},
      'specialization': 'Nutritionist & Dietitian',
      'experience': 6,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.8',
      'qualification': 'M.Sc (Food and Nutrition)',
      'bio': 'Dr. Ayushi Gangwar is a certified nutritionist and dietitian. She creates personalized diet plans for weight management, PCOS, diabetes, and sports nutrition.',
      'about': '"Clinical Nutrition & Personalized Diet Planning" — Expert Dietitian providing evidence-based dietary guidance for better health.',
      'specialties': ['Diabetes Management', 'Hypertension', 'Weight Management', 'Gluten-Free Diets'],
      'imagePath': 'assets/ayushi.jpeg'
    },
    {
      '_id': 'static-3',
      'user': {'profile': {'firstName': 'Shikha', 'lastName': 'Sharma'}},
      'specialization': 'Clinical Nutritionist',
      'experience': 5,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.7',
      'qualification': 'MSc Nutrition Science',
      'bio': 'Shikha Sharma is a clinical nutritionist focusing on therapeutic diets, gut health, and metabolic disorders. She helps patients achieve lasting lifestyle changes.',
      'about': '"Clinical Nutrition & Hospital-Based Diet Planning" — Experienced clinical nutritionist creating balanced diet plans for vegetarian and non-vegetarian lifestyles.',
      'specialties': ['Clinical Nutrition', 'Vegetarian & Non-Vegetarian Diets', 'Medical Nutritional Therapy'],
      'imagePath': 'assets/shikha-sharma.jpeg'
    },
    {
      '_id': 'static-4',
      'user': {'profile': {'firstName': 'Ujjwal', 'lastName': 'Kumar'}},
      'specialization': 'Homeopathic Doctor',
      'experience': 10,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.8',
      'qualification': 'BHMS',
      'bio': 'Dr. Ujjwal Kumar is a seasoned homeopathic physician with over 10 years of experience treating chronic illnesses, skin conditions, and autoimmune disorders naturally.',
      'about': '"Holistic Healthcare & Patient Management" — Dedicated healthcare professional committed to holistic patient care with expertise in homeopathic medicine.',
      'specialties': ['Holistic Healthcare', 'Homeopathic Treatment', 'Patient Management', 'Emergency Handling'],
      'imagePath': 'assets/ujjawal2.jpeg'
    },
    {
      '_id': 'static-5',
      'user': {'profile': {'firstName': 'Laxmi', 'lastName': 'Singh'}},
      'specialization': 'Yoga & Wellness Expert',
      'experience': 7,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.9',
      'qualification': 'PG Diploma in Yoga Education',
      'bio': 'Laxmi Singh is a certified yoga educator and wellness coach. She offers personalized yoga therapy sessions for stress relief, flexibility, back pain and mental health.',
      'about': '"Yoga Teaching, Evaluation & Holistic Wellness" — Certified Yoga Instructor combining traditional yoga practices with modern wellness techniques.',
      'specialties': ['Yoga Teaching', 'Yoga Evaluation', 'Stress Management', 'Holistic Wellness', 'Lifestyle Improvement'],
      'imagePath': 'assets/laxmi-singh2.jpeg'
    },
    {
      '_id': 'static-6',
      'user': {'profile': {'firstName': 'Priyanka', 'lastName': 'Bhagat'}},
      'specialization': 'Certified Nutritionist',
      'experience': 4,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.8',
      'qualification': 'Certified Nutritionist & Health Coach',
      'bio': 'Priyanka Bhagat is a certified nutritionist and health coach. She specializes in weight management, hormonal balance, and plant-based nutrition plans.',
      'about': '"Weight Management, Nutrition Counseling & Holistic Wellness" — 6+ years experience, 100+ clients guided toward healthier lifestyles through personalized nutrition strategies.',
      'specialties': ['Weight Loss Management', 'Nutrition Counseling', 'Lifestyle Modification', 'Gut Health'],
      'imagePath': 'assets/priyanka-bhagat.jpeg'
    },
    {
      '_id': 'static-7',
      'user': {'profile': {'firstName': 'Aswin', 'lastName': 'Kumar'}},
      'specialization': 'Fitness Coach',
      'experience': 5,
      'consultationFee': 999,
      'onlineConsultationFee': 499,
      'rating': '4.7',
      'qualification': 'Certified Personal Trainer',
      'bio': 'Aswin Kumar is a certified fitness coach with expertise in strength training, weight loss, and functional fitness. He creates custom workout plans for all fitness levels.',
      'about': '"Certified Fitness Trainer and Gym Coach with dedicated experience." — Anytime Fitness trainer providing holistic fitness solutions and personal training.',
      'specialties': ['Strength Training', 'Body Conditioning', 'Weight Management', 'Gym Coaching'],
      'imagePath': 'assets/aswiin.jpeg'
    },
  ];

  @override
  void initState() {
    super.initState();
    if (widget.doctor != null && widget.doctor is Map && (widget.doctor as Map).isNotEmpty) {
      _resolvedDoctor = Map<String, dynamic>.from(widget.doctor);
    } else {
      final docId = widget.doctorId.trim().toLowerCase();
      final match = _staticDoctors.firstWhere(
        (d) {
          final fName = '${(d['user']?['profile']?['firstName'] ?? '')}'.toLowerCase();
          final lName = '${(d['user']?['profile']?['lastName'] ?? '')}'.toLowerCase();
          final id = '${d['_id'] ?? ''}'.toLowerCase();
          return id == docId || fName == docId || '$fName-$lName' == docId || '$fName $lName' == docId;
        },
        orElse: () => {},
      );
      if (match.isNotEmpty) {
        _resolvedDoctor = match;
      } else {
        _loadDoctor();
      }
    }
  }

  Future<void> _loadDoctor() async {
    final docId = widget.doctorId.trim();
    setState(() => _isLoadingDoctor = true);
    try {
      final res = await api.get('/doctors/$docId');
      if (res.data['success'] == true && res.data['data'] != null) {
        final doc = Map<String, dynamic>.from(res.data['data']);
        if (mounted) setState(() => _resolvedDoctor = doc);
      }
    } catch (_) {
      if (mounted) setState(() => _resolvedDoctor = _staticDoctors.first);
    } finally {
      if (mounted) setState(() => _isLoadingDoctor = false);
    }
  }

  Future<void> _handleShare() async {
    setState(() => _isSharing = true);
    try {
      final res = await api.post('/doctors/${widget.doctorId}/share');
      if (res.data['success'] == true) {
        final shareUrl = res.data['data']['shareUrl'];
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Link copied: $shareUrl')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to share')));
      }
    } finally {
      if (mounted) setState(() => _isSharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoadingDoctor) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
      );
    }

    final doctor = _resolvedDoctor ?? (widget.doctor is Map ? widget.doctor as Map : null) ?? _staticDoctors.first;
    final user = doctor['user'] ?? {};
    final profile = user['profile'] ?? {};
    final name = 'Dr. ${profile["firstName"] ?? ""} ${profile["lastName"] ?? ""}'.trim();
    final specialty = doctor['specialization'] ?? doctor['specialty'] ?? 'General Physician';
    final experience = doctor['experience'] ?? 5;
    final rating = doctor['rating'] ?? 4.9;
    final patientsCount = doctor['patientsCount']?.toString() ?? '1.2k+';
    final fee = doctor['consultationFee'] ?? 999;
    final onlineFee = doctor['onlineConsultationFee'] ?? 499;
    final qualification = doctor['qualification'] ?? 'MBBS';
    final bio = doctor['bio'] ?? 'A dedicated and compassionate healthcare professional committed to holistic healthcare.';
    final clinicalFocus = doctor['clinicalFocus'] ?? doctor['expertise'] ?? '';
    final List<String> languages = (doctor['languages'] as List?)?.map((e) => e.toString()).toList() ?? ['English', 'Hindi'];
    final List<String> certifications = (doctor['certifications'] as List?)?.map((e) => e.toString()).toList() ?? [];
    final List<String> areasOfFocus = (doctor['areasOfFocus'] as List?)?.map((e) => e.toString()).toList() ??
        (doctor['specialties'] as List?)?.map((e) => e.toString()).toList() ??
        [specialty];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: Colors.teal), onPressed: () => context.pop()),
        title: const Text('Doctor Profile', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: Colors.white,
                border: Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Column(
                children: [
                  // Doctor photo
                  (() {
                    final imgPath = doctor['imagePath'] as String?;
                    if (imgPath != null) {
                      return ClipRRect(
                        borderRadius: BorderRadius.circular(60),
                        child: Image.asset(
                          imgPath, width: 100, height: 100, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => CircleAvatar(
                            radius: 50, backgroundColor: Colors.teal[50],
                            child: const Icon(Icons.person, color: Colors.teal, size: 50),
                          ),
                        ),
                      );
                    }
                    return CircleAvatar(
                      radius: 50, backgroundColor: Colors.teal[50],
                      child: const Icon(Icons.person, color: Colors.teal, size: 50),
                    );
                  })(),
                  const SizedBox(height: 16),
                  Text(name, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 4),
                  Text('$specialty • $experience Yrs Exp', style: const TextStyle(color: Colors.grey, fontSize: 16)),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
                    child: Text(qualification, style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildStatBox('⭐', rating.toString(), 'Rating'),
                      const SizedBox(width: 32),
                      _buildStatBox('👥', patientsCount, 'Patients'),
                      const SizedBox(width: 32),
                      _buildStatBox('💬', '120+', 'Reviews'),
                    ],
                  ),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Clinical Focus / Quote
                  if (clinicalFocus.isNotEmpty) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF0FDF4),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFDCFCE7)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.format_quote_rounded, color: Color(0xFF059669), size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Clinical Focus & Philosophy',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF065F46)),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  clinicalFocus,
                                  style: const TextStyle(fontSize: 13, fontStyle: FontStyle.italic, color: Color(0xFF166534), height: 1.4),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Languages Spoken
                  const Text('Languages Spoken', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: languages.map((lang) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.translate_rounded, size: 14, color: Color(0xFF64748B)),
                          const SizedBox(width: 6),
                          Text(lang, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                        ],
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),

                  // Areas of Expertise
                  const Text('Areas of Focus & Expertise', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: areasOfFocus.map((area) => Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEFF6FF),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFDBEAFE)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_outline_rounded, size: 14, color: Color(0xFF2563EB)),
                          const SizedBox(width: 6),
                          Text(area, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E40AF))),
                        ],
                      ),
                    )).toList(),
                  ),
                  const SizedBox(height: 24),

                  // About
                  const Text('About Doctor', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 8),
                  Text(bio, style: const TextStyle(color: Color(0xFF475569), height: 1.5, fontSize: 13.5)),
                  const SizedBox(height: 24),

                  // Education & Certifications
                  const Text('Education & Certifications', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A))),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(qualification, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF0F172A))),
                        const SizedBox(height: 6),
                        const Row(
                          children: [
                            Icon(Icons.verified_rounded, color: Color(0xFF10B981), size: 16),
                            SizedBox(width: 6),
                            Text('Mission100 Verified Clinical Specialist', style: TextStyle(color: Color(0xFF059669), fontSize: 12, fontWeight: FontWeight.w600)),
                          ],
                        ),
                        if (certifications.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                          const SizedBox(height: 12),
                          ...certifications.map((cert) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Icon(Icons.shield_outlined, color: Color(0xFF0284C7), size: 15),
                                const SizedBox(width: 8),
                                Expanded(child: Text(cert, style: const TextStyle(fontSize: 12, color: Color(0xFF334155), fontWeight: FontWeight.w500))),
                              ],
                            ),
                          )),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(20),
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Consultation Fee', style: TextStyle(color: Colors.grey, fontSize: 11)),
                  Text('₹$onlineFee (Online)', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w900, fontSize: 15)),
                  Text('₹$fee (Clinic)', style: const TextStyle(color: Colors.teal, fontWeight: FontWeight.w900, fontSize: 15)),
                ],
              ),
            ),
            Row(
              children: [
                IconButton(
                  onPressed: _isSharing ? null : _handleShare,
                  style: IconButton.styleFrom(backgroundColor: Colors.blue[50], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: _isSharing ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2)) : const Icon(Icons.share, color: Colors.blue),
                ),
                const SizedBox(width: 10),
                IconButton(
                  onPressed: () {
                    context.push('/booking', extra: {
                      'doctorId': widget.doctorId,
                      'doctor': widget.doctor,
                      'name': name,
                      'specialty': specialty,
                      'type': 'VIDEO',
                    });
                  },
                  tooltip: 'Book Video Consultation',
                  style: IconButton.styleFrom(backgroundColor: Colors.green[50], shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  icon: const Icon(Icons.videocam_rounded, color: Colors.green),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    context.push('/booking', extra: {
                      'doctorId': widget.doctorId,
                      'doctor': widget.doctor,
                      'name': name,
                      'specialty': specialty,
                    });
                  },
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
                  child: const Text('Book Appt', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatBox(String icon, String val, String label) {
    return Column(
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(height: 4),
        Text(val, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }
}
