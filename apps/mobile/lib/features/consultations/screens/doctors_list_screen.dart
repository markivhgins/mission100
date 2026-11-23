import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';

class DoctorsListScreen extends ConsumerStatefulWidget {
  const DoctorsListScreen({super.key});

  @override
  ConsumerState<DoctorsListScreen> createState() => _DoctorsListScreenState();
}

class _DoctorsListScreenState extends ConsumerState<DoctorsListScreen> {
  List<dynamic> _doctors = [];
  bool _isLoading = true;
  String _searchQuery = '';
  String _activeFilter = 'All';
  Timer? _debounceTimer;

  final List<String> _filters = ['All', 'General Physician', 'Nutritionist', 'Homeopath', 'Yoga Expert', 'Fitness Coach'];

  // Map doctor first names to their local asset images
  static const Map<String, String> _doctorAssets = {
    'souvik':   'assets/souvik.jpeg',
    'ritwika':  'assets/ritwika.png',
    'ayushi':   'assets/ayushi.jpeg',
    'shikha':   'assets/shikha-sharma.jpeg',
    'ujjwal':   'assets/ujjawal2.jpeg',
    'laxmi':    'assets/laxmi-singh2.jpeg',
    'priyanka': 'assets/priyanka-bhagat.jpeg',
    'aswin':    'assets/aswiin.jpeg',
    'john':     'assets/user-avatar.png',
    'smith':    'assets/user-avatar.png',
    'priya':    'assets/user-avatar.png',
    'rahul':    'assets/user-avatar.png',
    'anita':    'assets/user-avatar.png',
    'suresh':   'assets/user-avatar.png',
  };

  static String? _resolveAsset(Map<dynamic, dynamic> doc) {
    // Already has a valid local asset path (static docs)
    final existing = doc['imagePath'] as String?;
    if (existing != null && existing.startsWith('assets/')) return existing;
    // Try matching by first name from user profile
    final profile = (doc['user'] as Map?)?['profile'] as Map?;
    final firstName = (profile?['firstName'] as String? ?? '').toLowerCase();
    return _doctorAssets[firstName];
  }

  @override
  void initState() {
    super.initState();
    _fetchDoctors();
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    setState(() => _searchQuery = query);
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _fetchDoctors();
    });
  }

  void _onFilterChanged(String filter) {
    setState(() => _activeFilter = filter);
    _fetchDoctors();
  }

  Future<void> _fetchDoctors() async {
    setState(() => _isLoading = true);
    try {
      final res = await api.get('/doctors/search');
      List<dynamic> loadedDocs = [];
      if (res.data['success'] == true) {
        final dynamicList = res.data['data'] as List;
        loadedDocs = dynamicList.map((doc) {
          final mappedDoc = Map<String, dynamic>.from(doc);
          mappedDoc['user'] = doc['userId'];
          // Resolve the correct local asset using the name lookup
          mappedDoc['imagePath'] = _resolveAsset(mappedDoc);
          return mappedDoc;
        }).toList();
      }

      final staticDocs = [
        {
          '_id': 'static-1',
          'user': {'profile': {'firstName': 'Souvik', 'lastName': 'Mahapatra'}},
          'specialization': 'General Physician (MBBS)',
          'experience': 8,
          'consultationFee': 999,
          'onlineConsultationFee': 499,
          'rating': '4.9',
          'patientsCount': '1200+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'MBBS',
          'bio': 'Dr. Souvik Mahapatra is a dedicated and compassionate healthcare professional. With clinical experience as a General Physician and a background in comprehensive medical care, he is committed to providing holistic healthcare solutions and comprehensive patient care.',
          'clinicalFocus': 'Comprehensive Medical Care & Patient Management',
          'languages': ['Hindi', 'English'],
          'certifications': <String>[],
          'areasOfFocus': [
            'Comprehensive Medical Care',
            'Patient Management',
            'Preventive Healthcare'
          ],
          'imagePath': 'assets/souvik.jpeg'
        },
        {
          '_id': 'static-8',
          'user': {'profile': {'firstName': 'Ritwika', 'lastName': 'Saha'}},
          'specialization': 'Emergency & Critical Care / Pharmacology',
          'experience': 7,
          'consultationFee': 999,
          'onlineConsultationFee': 499,
          'rating': '4.9',
          'patientsCount': '1800+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'MBBS, MD (Pharmacology)',
          'bio': 'Dr. Ritwika Saha is a skilled medical practitioner with extensive experience across Emergency, Respiratory ICU, and HDU setups. She specializes in preliminary diagnostic evaluations, patient stabilization, clinical pharmacology, and comprehensive vital monitoring.',
          'clinicalFocus': 'Emergency Medicine, ICU Management & Clinical Pharmacology',
          'languages': ['Bengali', 'Hindi', 'English'],
          'certifications': ['West Bengal Medical Council (WBMC) Reg. No. 83963'],
          'areasOfFocus': [
            'Emergency & Critical Care',
            'ICU & HDU Patient Management',
            'Clinical Pharmacology & Therapeutics',
            'Gastroenterology Support',
            'Vital Statistics & Clinical Monitoring'
          ],
          'imagePath': 'assets/ritwika.png'
        },
        {
          '_id': 'static-2',
          'user': {'profile': {'firstName': 'Ayushi', 'lastName': 'Gangwar'}},
          'specialization': 'Nutritionist & Dietitian',
          'experience': 6,
          'consultationFee': 999,
          'onlineConsultationFee': 499,
          'rating': '4.8',
          'patientsCount': '950+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'M.Sc (Food and Nutrition)',
          'bio': 'Ayushi has expertise in clinical nutrition, personalized diet planning, and therapeutic nutrition counseling. She provides practical, evidence-based dietary guidance to help patients improve their health, drawing from her experience at Chandan Hospital.',
          'clinicalFocus': 'Clinical Nutrition & Personalized Diet Planning',
          'languages': ['Hindi'],
          'certifications': <String>[],
          'areasOfFocus': [
            'Diabetes Management',
            'Hypertension',
            'Weight Management',
            'Gluten-Free Diets'
          ],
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
          'patientsCount': '800+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'MSc Nutrition Science',
          'bio': 'Shikha Sharma is a clinical nutritionist with experience in hospital settings. She specializes in creating balanced, personalized diet plans tailored to both vegetarian and non-vegetarian lifestyles to support overall health and clinical recovery.',
          'clinicalFocus': 'Clinical Nutrition & Hospital-Based Diet Planning',
          'languages': ['Hindi', 'English'],
          'certifications': ['Certified Dietitian Nutritionist'],
          'areasOfFocus': [
            'Clinical Nutrition',
            'Vegetarian & Non-Vegetarian Diets',
            'Medical Nutritional Therapy'
          ],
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
          'patientsCount': '1400+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'BHMS',
          'bio': 'Dr. Ujjwal Kumar is a dedicated and compassionate healthcare professional. With clinical experience as a Duty Medical Officer and a background in homeopathic medicine, he is committed to providing holistic healthcare solutions and comprehensive patient care.',
          'clinicalFocus': 'Holistic Healthcare & Patient Management',
          'languages': ['Hindi', 'English'],
          'certifications': <String>[],
          'areasOfFocus': [
            'Holistic Healthcare',
            'Homeopathic Treatment',
            'Patient Management',
            'Emergency Handling'
          ],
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
          'patientsCount': '1100+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'PG Diploma in Yoga Education',
          'bio': 'Ms. Laxmi Singh is a certified Yoga Instructor dedicated to promoting physical, mental, and emotional well-being through yoga. She holds a Post Graduation Diploma in Yoga Education and is certified by the Yoga Certification Board.',
          'clinicalFocus': 'Yoga Teaching, Evaluation & Holistic Wellness',
          'languages': ['Hindi', 'English'],
          'certifications': [
            'Yoga Certification Board - Yoga Teaching and Evaluation',
            'PG Diploma in Yoga Education'
          ],
          'areasOfFocus': [
            'Yoga Teaching',
            'Yoga Evaluation',
            'Stress Management',
            'Holistic Wellness',
            'Lifestyle Improvement'
          ],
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
          'patientsCount': '750+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'Certified Nutritionist & Health Coach',
          'bio': 'Priyanka Bhagat is a Nutritionist and Weight Loss Expert with 6 years of experience in the health and wellness industry. She specializes in nutrition counseling, lifestyle modification, weight management, and holistic wellness.',
          'clinicalFocus': 'Weight Management, Nutrition Counseling & Holistic Wellness',
          'languages': ['Hindi', 'English'],
          'certifications': [
            'Principles of Nutrition',
            'Gut Health',
            'Holistic Health',
            'Integrative Dietetics'
          ],
          'areasOfFocus': [
            'Weight Loss Management',
            'Nutrition Counseling',
            'Lifestyle Modification',
            'Holistic Wellness',
            'Gut Health'
          ],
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
          'patientsCount': '600+',
          'hospital': 'Mission100 Hospital',
          'qualification': 'Certified Personal Trainer',
          'bio': 'Mr. Aswin is a dedicated and compassionate fitness professional. With experience as a Fitness Trainer and Gym Coach, he is committed to providing holistic fitness solutions and physical wellness.',
          'clinicalFocus': 'Certified Fitness Trainer and Gym Coach with dedicated experience',
          'languages': ['Hindi', 'English'],
          'certifications': ['Certified Gym Trainer and Coach'],
          'areasOfFocus': [
            'Strength Training',
            'Body Conditioning',
            'Weight Management',
            'Gym Coaching'
          ],
          'imagePath': 'assets/aswiin.jpeg'
        }
      ];

      if (loadedDocs.isEmpty) {
        loadedDocs = staticDocs;
      }

      var filtered = loadedDocs;
      if (_searchQuery.isNotEmpty) {
        filtered = filtered.where((doc) {
          final profile = (doc['user'] as Map<String, dynamic>?)?['profile'] as Map<String, dynamic>?;
          final name = '${profile?['firstName'] ?? ''} ${profile?['lastName'] ?? ''}'.toLowerCase();
          return name.contains(_searchQuery.toLowerCase());
        }).toList();
      }

      if (_activeFilter != 'All') {
        filtered = filtered.where((doc) {
          final specialty = (doc['specialization'] ?? doc['specialty'] ?? '').toString().toLowerCase();
          if (_activeFilter == 'General Physician') {
            return specialty.contains('general physician') || specialty.contains('mbbs');
          }
          if (_activeFilter == 'Nutritionist') {
            return specialty.contains('nutritionist') || specialty.contains('dietitian');
          }
          if (_activeFilter == 'Homeopath') {
            return specialty.contains('homeopath');
          }
          if (_activeFilter == 'Yoga Expert') {
            return specialty.contains('yoga') || specialty.contains('wellness');
          }
          if (_activeFilter == 'Fitness Coach') {
            return specialty.contains('fitness') || specialty.contains('trainer') || specialty.contains('coach');
          }
          return false;
        }).toList();
      }

      if (mounted) setState(() => _doctors = filtered);
    } catch (e) {
      debugPrint('Failed to fetch doctors: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: context.canPop() ? IconButton(icon: const Icon(Icons.arrow_back, color: Colors.black), onPressed: () => context.pop()) : null,
        title: const Text('Find a Doctor', style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18)),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month_outlined, color: Color(0xFF059669)),
            tooltip: 'My Appointments',
            onPressed: () => context.push('/appointments'),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(130),
          child: Column(
            children: [
              // Search
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                child: TextField(
                  onChanged: _onSearchChanged,
                  decoration: InputDecoration(
                    hintText: 'Search doctors, specialties...',
                    prefixIcon: const Icon(Icons.search),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                  ),
                ),
              ),
              // Filters
              SizedBox(
                height: 50,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _filters.length,
                  itemBuilder: (context, index) {
                    final filter = _filters[index];
                    final isActive = _activeFilter == filter;
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: FilterChip(
                        label: Text(filter, style: TextStyle(color: isActive ? Colors.white : Colors.grey[700], fontWeight: FontWeight.bold)),
                        selected: isActive,
                        onSelected: (_) => _onFilterChanged(filter),
                        backgroundColor: Colors.white,
                        selectedColor: Colors.teal,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide(color: isActive ? Colors.teal : Colors.grey[300]!)),
                        showCheckmark: false,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.teal))
          : _doctors.isEmpty
              ? const Center(child: Text('No doctors found.', style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: _doctors.length,
                  itemBuilder: (context, index) {
                    final doc = _doctors[index];
                    return _buildDoctorCard(doc);
                  },
                ),
    );
  }

  Widget _buildDoctorCard(dynamic doc) {
    final user = doc['user'] ?? {};
    final profile = user['profile'] ?? {};
    final name = 'Dr. ${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'.trim();
    final specialty = doc['specialization'] ?? doc['specialty'] ?? 'General Practitioner';
    final exp = doc['experience'] ?? 5;
    final fee = doc['consultationFee'] ?? 999;
    final onlineFee = doc['onlineConsultationFee'] ?? 499;
    final rating = doc['rating'] ?? '4.8';
    final imagePath = doc['imagePath'] as String?;
    final doctorId = doc['_id'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: Column(
        children: [
          Row(
            children: [
              if (imagePath != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(35),
                  child: Image.asset(
                    imagePath,
                    width: 70,
                    height: 70,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => CircleAvatar(
                      radius: 35,
                      backgroundColor: Colors.teal[50],
                      child: const Icon(Icons.person, color: Colors.teal, size: 35),
                    ),
                  ),
                )
              else
                CircleAvatar(radius: 35, backgroundColor: Colors.teal[50], child: const Icon(Icons.person, color: Colors.teal, size: 35)),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('$specialty • $exp yrs exp', style: const TextStyle(color: Colors.grey, fontSize: 14)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.orange[50], borderRadius: BorderRadius.circular(12)),
                          child: Text('★ $rating', style: const TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(12)),
                          child: Text('₹$onlineFee - ₹$fee', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 12)),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () {
                    context.push('/doctor_detail', extra: {
                      'doctorId': doctorId,
                      'doctor': doc,
                    });
                  },
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: Colors.teal[300]!),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('View Profile', style: TextStyle(color: Colors.teal)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    context.push('/booking', extra: {
                      'doctorId': doctorId,
                      'name': name,
                      'specialty': specialty,
                      'doctor': doc,
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.teal,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Book Appt', style: TextStyle(color: Colors.white)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
