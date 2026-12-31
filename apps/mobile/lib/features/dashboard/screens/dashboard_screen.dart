import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../auth/providers/auth_provider.dart';
import '../../fitness/providers/fitness_provider.dart';
import '../../../core/network/api_client.dart';
import 'package:dio/dio.dart';
import 'package:geolocator/geolocator.dart';
import '../../../core/app_config.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../consultations/screens/razorpay_native_stub.dart'
    if (dart.library.js) '../../consultations/screens/razorpay_web.dart' as razorpay_web;
import 'package:razorpay_flutter/razorpay_flutter.dart'
    if (dart.library.js) '../../consultations/screens/razorpay_stub.dart';
class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final PageController _pageController = PageController();
  int _currentSlide = 0;
  Timer? _timer;
  List<dynamic> _featuredDoctors = [];
  List<dynamic> _bookedCheckups = [];
  bool _isLoadingDoctors = true;
  String _currentLocationText = 'Locating...';
  
  Razorpay? _razorpay;
  String? _pendingPlanOrderId;

  // ─── Search & Filter State ───
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newsletterEmailController = TextEditingController();
  bool _isNewsletterSubmitting = false;
  String _searchQuery = '';
  String? _filterSpecialty;
  double? _filterMinRating;
  String? _filterConsultationType;
  int? _filterMinExperience;
  bool get _hasActiveFilters =>
      _filterSpecialty != null ||
      _filterMinRating != null ||
      _filterConsultationType != null ||
      _filterMinExperience != null;

  List<dynamic> get _filteredDoctors {
    final q = (_searchQuery.isEmpty) ? '' : _searchQuery.toLowerCase();
    return _featuredDoctors.where((doc) {
      final profile = ((doc['user'] as Map?)?['profile'] as Map?) ?? {};
      final firstName = '${profile['firstName'] ?? ''}'.toLowerCase();
      final lastName = '${profile['lastName'] ?? ''}'.toLowerCase();
      final specialty = '${doc['specialization'] ?? doc['specialty'] ?? ''}'.toLowerCase();
      final rating = double.tryParse('${doc['rating'] ?? 0}') ?? 0.0;
      final experience = (doc['experience'] as num?)?.toInt() ?? 0;

      if (q.isNotEmpty) {
        final tagsList = doc['specialties'] as List?;
        final tags = tagsList?.map((e) => '$e'.toLowerCase()).join(' ') ?? '';
        if (!firstName.contains(q) && !lastName.contains(q) &&
            !specialty.contains(q) && !tags.contains(q)) {
          return false;
        }
      }
      if (_filterSpecialty != null && !specialty.contains(_filterSpecialty!.toLowerCase())) return false;
      if (_filterMinRating != null && rating < _filterMinRating!) return false;
      if (_filterMinExperience != null && experience < _filterMinExperience!) return false;
      return true;
    }).toList();
  }

  // Daily Vitals & Tracker State
  int _waterCups = 0;
  int _steps = 0;
  int _heartRate = 72;
  int _systolic = 120;
  int _diastolic = 80;

  final List<Map<String, String>> _heroSlides = [
    {
      'image': 'assets/heart_checkup_banner.png',
      'title': 'PREVENT HEART ATTACK BEFORE IT HAPPENS',
      'subtitle': 'Complete Heart Checkup at Home - Senior Doctor Visit & ECG.',
      'action': 'heart_checkup',
    },
    {
      'image': 'assets/free_checkup_banner.png',
      'title': 'FREE HEALTH CHECKUP',
      'subtitle': 'Comprehensive wellness assessment on the house.',
      'action': 'free_checkup',
    },
    {
      'image': 'assets/hero-slide-1.png',
      'title': 'WORLD-CLASS FACILITIES',
      'subtitle': 'Experience the pinnacle of modern healthcare.',
      'action': 'book',
    },
    {
      'image': 'assets/hero-slide-2.png',
      'title': 'ADVANCED TECHNOLOGY',
      'subtitle': 'State-of-the-art diagnostics and treatment.',
      'action': 'book',
    },
    {
      'image': 'assets/hero-slide-3.png',
      'title': 'TOP SPECIALISTS',
      'subtitle': 'Consult with globally recognized medical experts.',
      'action': 'book',
    }
  ];

  @override
  void initState() {
    super.initState();
    _fetchCurrentLocation();
    _fetchFeaturedDoctors();
    _fetchUpcomingAppointment();
    _fetchBookedCheckups();
    _fetchVitals();
    _setupRazorpay();
    _timer = Timer.periodic(const Duration(seconds: 4), (Timer timer) {
      if (_currentSlide < _heroSlides.length - 1) {
        _currentSlide++;
      } else {
        _currentSlide = 0;
      }
      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentSlide,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  void _setupRazorpay() {
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _onPaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _onPaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _onExternalWallet);
    }
  }



  String? _cachedAvatarUrl;
  ImageProvider? _cachedAvatarImage;

  ImageProvider? _getAvatarProvider(String? avatarUrl) {
    if (avatarUrl == null || avatarUrl.isEmpty) return null;
    if (_cachedAvatarUrl == avatarUrl && _cachedAvatarImage != null) {
      return _cachedAvatarImage;
    }
    _cachedAvatarUrl = avatarUrl;
    _cachedAvatarImage = avatarUrl.startsWith('data:image')
        ? MemoryImage(base64Decode(avatarUrl.split(',').last)) as ImageProvider
        : NetworkImage(avatarUrl);
    return _cachedAvatarImage;
  }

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
    final existing = doc['imagePath'] as String?;
    if (existing != null && existing.startsWith('assets/')) return existing;
    final profile = (doc['user'] as Map?)?['profile'] as Map?;
    final firstName = (profile?['firstName'] as String? ?? '').toLowerCase();
    return _doctorAssets[firstName];
  }

  Future<void> _fetchCurrentLocation() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.low,
        timeLimit: const Duration(seconds: 3),
      );
      final dio = Dio();
      final response = await dio.get(
        'https://nominatim.openstreetmap.org/reverse',
        queryParameters: {
          'format': 'json',
          'lat': position.latitude,
          'lon': position.longitude,
          'zoom': 10,
        },
        options: Options(
          headers: {'User-Agent': 'Mission100HospitalMobileApp'},
        ),
      );
      
      if (response.statusCode == 200) {
        final address = response.data['address'];
        if (address != null) {
          final state = address['state']?.trim() ?? '';
          // Walk through fields from most-specific to least, preferring anything != state
          String? city;
          for (final field in ['city_district', 'county', 'suburb', 'city', 'town', 'village']) {
            final val = (address[field] as String?)?.trim();
            if (val != null && val.isNotEmpty) {
              city = val;
              if (val.toLowerCase() != state.toLowerCase()) break; // found something more specific
            }
          }
          city ??= 'Unknown';
          if (mounted) {
            setState(() {
              if (state.isNotEmpty && city!.toLowerCase() != state.toLowerCase()) {
                _currentLocationText = '$city, $state';
              } else {
                _currentLocationText = city!;
              }
            });
          }
        }
      }
    } catch (e) {
      debugPrint('Error fetching location: $e');
      if (mounted) {
        setState(() {
          _currentLocationText = 'Unknown Location';
        });
      }
    }
  }

  Map<String, dynamic>? _upcomingAppointment;
  bool _isLoadingAppointment = true;

  Future<void> _fetchUpcomingAppointment() async {
    try {
      final res = await api.get('/appointments');
      if (res.data['success'] == true) {
        final all = res.data['data'] as List;
        final now = DateTime.now();
        List<dynamic> upcoming = [];
        for (final a in all) {
          try {
            if (a['status'] == 'CONFIRMED') {
              final date = DateTime.parse(a['date']);
              if (date.isAfter(now)) {
                upcoming.add(a);
              }
            }
          } catch (_) {
            if (a['status'] == 'CONFIRMED') {
              upcoming.add(a);
            }
          }
        }
        if (mounted) {
          setState(() {
            _upcomingAppointment = upcoming.isNotEmpty ? upcoming.first : null;
          });
        }
      }
    } catch (e) {
      debugPrint('Failed to fetch upcoming appointment: $e');
    } finally {
      if (mounted) setState(() => _isLoadingAppointment = false);
    }
  }

  String _formatAppointmentDate(String dateStr) {
    try {
      final date = DateTime.parse(dateStr).toLocal();
      final now = DateTime.now();
      final isToday = date.year == now.year && date.month == now.month && date.day == now.day;
      final isTomorrow = date.year == now.year && date.month == now.month && date.day == now.day + 1; 
      final monthStr = const ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'][date.month - 1];
      final ampm = date.hour >= 12 ? 'PM' : 'AM';
      final hour = date.hour > 12 ? date.hour - 12 : (date.hour == 0 ? 12 : date.hour);
      final min = date.minute.toString().padLeft(2, '0');
      
      String dayPart = '${date.day} $monthStr';
      if (isToday) {
        dayPart = 'Today';
      } else if (isTomorrow) {
        dayPart = 'Tomorrow';
      }

      return '$dayPart, $hour:$min $ampm';
    } catch (_) {
      return dateStr;
    }
  }

  Future<void> _fetchFeaturedDoctors() async {
    try {
      final res = await api.get('/doctors/search');
      List<dynamic> loadedDocs = [];
      if (res.data['success'] == true) {
        final dynamicList = res.data['data'] as List;
        loadedDocs = dynamicList.map((doc) {
          final mappedDoc = Map<String, dynamic>.from(doc);
          mappedDoc['user'] = doc['userId'];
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
          'about': '"Emergency Medicine, ICU Management & Clinical Pharmacology" — 7+ years experience across Emergency and ICU setups, preliminary diagnostic evaluations and vital monitoring.',
          'specialties': ['Emergency & Critical Care', 'ICU & HDU Management', 'Clinical Pharmacology', 'Vital Statistics'],
          'languages': ['Bengali', 'Hindi', 'English'],
          'certifications': ['West Bengal Medical Council (WBMC) Reg. No. 83963'],
          'imagePath': 'assets/ritwika.png'
        }
      ];

      if (mounted) {
        setState(() {
          _featuredDoctors = loadedDocs.isEmpty ? staticDocs : loadedDocs;
          _isLoadingDoctors = false;
        });
      }
    } catch (e) {
      debugPrint('Error fetching doctors: $e');
      if (mounted) setState(() => _isLoadingDoctors = false);
    }
  }

  Future<void> _fetchBookedCheckups() async {
    try {
      final res = await ApiClient().dio.get('/health/checkups');
      if (res.data['success'] == true) {
        if (mounted) {
          setState(() {
            _bookedCheckups = res.data['data'] ?? [];
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching checkups: $e');
    }
  }

  Future<void> _fetchVitals() async {
    try {
      Response res;
      try {
        res = await ApiClient().dio.get('/health/vitals');
      } catch (_) {
        res = await ApiClient().dio.get('/wellness/fitness');
      }
      if (res.data['success'] == true) {
        final today = res.data['data']?['today'] ?? res.data['data'];
        if (today != null && mounted) {
          setState(() {
            _steps = (today['steps'] as num?)?.toInt() ?? 0;
            _waterCups = (((today['waterIntake'] as num?)?.toDouble() ?? 0) / 250).round();
            if (today['heartRate'] is Map && today['heartRate']['resting'] != null) {
              _heartRate = (today['heartRate']['resting'] as num).toInt();
            }
            if (today['bloodPressure'] is Map) {
              _systolic = (today['bloodPressure']['systolic'] as num?)?.toInt() ?? 120;
              _diastolic = (today['bloodPressure']['diastolic'] as num?)?.toInt() ?? 80;
            }
          });
        }
      }
    } catch (e) {
      debugPrint('Error fetching vitals: $e');
    }
  }

  Future<void> _saveVitals({int? steps, int? waterCups, int? systolic, int? diastolic, int? heartRate}) async {
    try {
      final s = steps ?? _steps;
      final w = (waterCups ?? _waterCups) * 250;
      final hr = heartRate ?? _heartRate;
      final sys = systolic ?? _systolic;
      final dia = diastolic ?? _diastolic;
      final payload = {
        'steps': s,
        'waterIntake': w,
        'heartRate': {'resting': hr},
        'bloodPressure': {
          'systolic': sys,
          'diastolic': dia,
          'timestamp': DateTime.now().toIso8601String(),
          'time': '${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}',
        },
      };

      try {
        await ApiClient().dio.post('/health/vitals', data: payload);
      } catch (_) {
        await ApiClient().dio.put('/wellness/fitness', data: payload);
      }
    } catch (e) {
      debugPrint('Error saving vitals: $e');
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    _searchController.dispose();
    _newsletterEmailController.dispose();
    if (!kIsWeb) {
      _razorpay?.clear();
    }
    super.dispose();
  }

  Future<void> _subscribeNewsletter() async {
    final email = _newsletterEmailController.text.trim();
    if (email.isEmpty || !email.contains('@') || !email.contains('.')) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isNewsletterSubmitting = true);
    try {
      final response = await ApiClient().dio.post(
        '/general-query',
        data: {
          'email': email,
          'subject': 'NEWSLETTER',
          'type': 'NEWSLETTER',
          'message': 'Subscription to Mission100 Longevity Newsletter from Dashboard',
        },
      );

      if (!mounted) return;

      if (response.statusCode == 200 || response.data['success'] == true) {
        _newsletterEmailController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('🎉 Subscribed successfully to Longevity Newsletter!'),
            backgroundColor: Color(0xFF059669),
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.data['error'] ?? 'Subscription failed. Please try again.'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Network error: $e. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isNewsletterSubmitting = false);
    }
  }

  void _showFilterSheet(BuildContext context) {
    String? tempSpecialty = _filterSpecialty;
    double? tempMinRating = _filterMinRating;
    String? tempConsultationType = _filterConsultationType;
    int? tempMinExperience = _filterMinExperience;

    final specialties = [
      'General Physician', 'Nutritionist', 'Homeopathic', 'Yoga & Wellness',
      'Fitness Coach', 'Dietitian',
    ];
    final ratings = [4.5, 4.7, 4.9];
    final experiences = [3, 5, 8];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle
              Container(
                width: 40, height: 4,
                margin: const EdgeInsets.only(top: 12, bottom: 20),
                decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Filter Doctors', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    TextButton(
                      onPressed: () {
                        setModalState(() {
                          tempSpecialty = null;
                          tempMinRating = null;
                          tempConsultationType = null;
                          tempMinExperience = null;
                        });
                      },
                      child: const Text('Clear All', style: TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.bold)),
                    ),
                  ],
                ),
              ),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Specialty ──
                      const Text('Specialty', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: specialties.map((s) {
                          final isSelected = tempSpecialty == s;
                          return GestureDetector(
                            onTap: () => setModalState(() => tempSpecialty = isSelected ? null : s),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF4F46E5) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                                border: Border.all(
                                  color: isSelected ? const Color(0xFF4F46E5) : Colors.transparent,
                                ),
                              ),
                              child: Text(s,
                                style: TextStyle(
                                  fontSize: 13, fontWeight: FontWeight.w600,
                                  color: isSelected ? Colors.white : const Color(0xFF475569),
                                )),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // ── Minimum Rating ──
                      const Text('Minimum Rating', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: ratings.map((r) {
                          final isSelected = tempMinRating == r;
                          return GestureDetector(
                            onTap: () => setModalState(() => tempMinRating = isSelected ? null : r),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF10B981) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star_rounded, size: 16,
                                    color: isSelected ? Colors.white : const Color(0xFFF59E0B)),
                                  const SizedBox(width: 4),
                                  Text('$r+', style: TextStyle(
                                    fontSize: 13, fontWeight: FontWeight.w700,
                                    color: isSelected ? Colors.white : const Color(0xFF475569),
                                  )),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // ── Consultation Type ──
                      const Text('Consultation Type', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                      const SizedBox(height: 10),
                      Row(
                        children: ['Online', 'In-Person'].map((type) {
                          final isSelected = tempConsultationType == type;
                          return Padding(
                            padding: const EdgeInsets.only(right: 10),
                            child: GestureDetector(
                              onTap: () => setModalState(() => tempConsultationType = isSelected ? null : type),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFF1F5F9),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      type == 'Online' ? Icons.videocam_rounded : Icons.local_hospital_rounded,
                                      size: 16,
                                      color: isSelected ? Colors.white : const Color(0xFF475569),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(type, style: TextStyle(
                                      fontSize: 13, fontWeight: FontWeight.w600,
                                      color: isSelected ? Colors.white : const Color(0xFF475569),
                                    )),
                                  ],
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 20),

                      // ── Minimum Experience ──
                      const Text('Minimum Experience', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF1E293B))),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: experiences.map((e) {
                          final isSelected = tempMinExperience == e;
                          return GestureDetector(
                            onTap: () => setModalState(() => tempMinExperience = isSelected ? null : e),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: isSelected ? const Color(0xFF8B5CF6) : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('$e+ yrs', style: TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w700,
                                color: isSelected ? Colors.white : const Color(0xFF475569),
                              )),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 28),
                    ],
                  ),
                ),
              ),
              // Apply button
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _filterSpecialty = tempSpecialty;
                        _filterMinRating = tempMinRating;
                        _filterConsultationType = tempConsultationType;
                        _filterMinExperience = tempMinExperience;
                      });
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4F46E5),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: Text(
                      'Apply Filters${_hasActiveFilters || tempSpecialty != null || tempMinRating != null || tempConsultationType != null || tempMinExperience != null ? '' : ''}',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final String firstName = authState.user?['profile']?['firstName'] ?? 'Guest';
    final String? avatarUrl = authState.user?['profile']?['avatarUrl'] as String?;
    final activeMem = authState.user?['activeMembership'] as Map<String, dynamic>?;
    final bool hasActivePlan = activeMem != null && (activeMem['isActive'] == true);
    final String planTitle = hasActivePlan ? (activeMem['planName'] ?? 'Care Member') : 'Standard Patient';

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ═══════════════════════════════════════
              // LOCATION SELECTOR & HEADER AREA
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Location
                    Row(
                      children: [
                        const Icon(Icons.location_on, color: Colors.blue, size: 18),
                        const SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text('Current Location', style: TextStyle(fontSize: 11, color: Colors.grey, fontWeight: FontWeight.bold)),
                            Text(_currentLocationText, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Profile Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white,
                                boxShadow: const [
                                  BoxShadow(color: Color(0x1A000000), blurRadius: 10, offset: Offset(0, 4)),
                                  BoxShadow(color: Color(0x0D000000), blurRadius: 4, offset: Offset(0, 2)),
                                ],
                                image: avatarUrl != null
                                    ? DecorationImage(
                                        image: _getAvatarProvider(avatarUrl)!,
                                        fit: BoxFit.cover,
                                      )
                                    : null,
                              ),
                              child: avatarUrl == null
                                  ? Container(
                                      decoration: const BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: LinearGradient(
                                          colors: [Color(0xFF60A5FA), Color(0xFF3B82F6)],
                                          begin: Alignment.topLeft,
                                          end: Alignment.bottomRight,
                                        ),
                                      ),
                                      child: Center(
                                        child: Text(
                                          firstName.isNotEmpty ? firstName[0].toUpperCase() : 'U',
                                          style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    )
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Hi, $firstName', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111827), letterSpacing: -0.5)),
                                const SizedBox(height: 4),
                                if (hasActivePlan)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      gradient: const LinearGradient(colors: [Color(0xFFF59E0B), Color(0xFFD97706)]),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: const [BoxShadow(color: Color(0x33D97706), blurRadius: 6, offset: Offset(0, 2))],
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(Icons.workspace_premium, color: Colors.white, size: 14),
                                        const SizedBox(width: 4),
                                        Text(planTitle, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.2)),
                                      ],
                                    ),
                                  )
                                else
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFECFDF5),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(color: const Color(0xFFA7F3D0)),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.shield_outlined, color: Color(0xFF059669), size: 13),
                                        SizedBox(width: 4),
                                        Text('Standard Patient', style: TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.w700)),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            InkWell(
                              onTap: () => context.push('/about'),
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: const [
                                        BoxShadow(color: Color(0x1A059669), blurRadius: 10, offset: Offset(0, 4)),
                                      ],
                                      border: Border.all(color: const Color(0xFFECFDF5), width: 1),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0FDF4),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(Icons.info_outline_rounded, color: Color(0xFF059669), size: 22),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('About Us', style: TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            InkWell(
                              onTap: () => context.push('/profile'),
                              borderRadius: BorderRadius.circular(16),
                              child: Column(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    padding: const EdgeInsets.all(2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white,
                                      boxShadow: const [
                                        BoxShadow(color: Color(0x1A3B82F6), blurRadius: 10, offset: Offset(0, 4)),
                                      ],
                                      border: Border.all(color: const Color(0xFFEFF6FF), width: 1),
                                    ),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF0F9FF),
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                      ),
                                      child: const Icon(Icons.person_outline_rounded, color: Color(0xFF3B82F6), size: 22),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text('Profile', style: TextStyle(color: Color(0xFF3B82F6), fontSize: 11, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Search Bar
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      height: 52,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        border: Border.all(color: Colors.grey.shade100),
                        boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, 8))],
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.search, color: Color(0xFF9CA3AF)),
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (val) => setState(() => _searchQuery = val.trim()),
                              decoration: const InputDecoration(
                                hintText: 'Search doctors, specialties...',
                                hintStyle: TextStyle(fontSize: 14, color: Color(0xFF9CA3AF), fontWeight: FontWeight.w500),
                                border: InputBorder.none,
                              ),
                            ),
                          ),
                          if ((_searchQuery).isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                              child: const Icon(Icons.close, color: Color(0xFF9CA3AF), size: 18),
                            ),
                          Container(
                            width: 1,
                            height: 24,
                            color: const Color(0xFFE2E8F0),
                            margin: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          GestureDetector(
                            onTap: () => _showFilterSheet(context),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                const Icon(Icons.tune, color: Color(0xFF4F46E5), size: 20),
                                if (_hasActiveFilters)
                                  Positioned(
                                    top: -4, right: -4,
                                    child: Container(
                                      width: 8, height: 8,
                                      decoration: const BoxDecoration(
                                        color: Color(0xFFEF4444),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // ═══════════════════════════════════════
              // HERO BANNER SLIDER
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  children: [
                    RepaintBoundary(
                      child: Container(
                        height: 220,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 20, offset: Offset(0, 8))],
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: PageView.builder(
                        controller: _pageController,
                        onPageChanged: (idx) => setState(() => _currentSlide = idx),
                        itemCount: _heroSlides.length,
                        itemBuilder: (context, index) {
                          if (_heroSlides[index]['action'] == 'heart_checkup') {
                            return GestureDetector(
                              onTap: () => _showHeartCheckupDialog(context),
                              child: Image.asset(
                                'assets/heart_checkup_banner.png',
                                fit: BoxFit.fill,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                            );
                          }
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              Image.asset(
                                _heroSlides[index]['image']!, 
                                fit: BoxFit.cover,
                                alignment: Alignment.centerRight,
                              ),
                              Container(
                                decoration: const BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [Color(0xE60F172A), Color(0x990F172A), Colors.transparent],
                                    begin: Alignment.centerLeft,
                                    end: Alignment.centerRight,
                                  ),
                                ),
                              ),
                              Positioned(
                                left: 24,
                                top: 0,
                                bottom: 0,
                                width: MediaQuery.of(context).size.width * 0.6,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _heroSlides[index]['title']!, 
                                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Colors.white, height: 1.1, letterSpacing: 0.5)
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      _heroSlides[index]['subtitle']!, 
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500, color: Colors.white.withOpacity(0.95), height: 1.4)
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () {
                                        if (_heroSlides[index]['action'] == 'free_checkup') {
                                          _showRegistrationDialog(context);
                                        } else {
                                          context.push('/doctors');
                                        }
                                      },
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.white,
                                        foregroundColor: const Color(0xFF0F172A),
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(20),
                                        ),
                                      ),
                                      child: Text(
                                        _heroSlides[index]['action'] == 'free_checkup' ? 'Register Now' : 'Book Now', 
                                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold)
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        _heroSlides.length,
                        (index) => AnimatedContainer(
                          duration: const Duration(milliseconds: 300),
                          margin: const EdgeInsets.symmetric(horizontal: 4),
                          height: 6,
                          width: _currentSlide == index ? 24 : 8,
                          decoration: BoxDecoration(
                            color: _currentSlide == index ? const Color(0xFF4F46E5) : Colors.grey.shade300,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // ═══════════════════════════════════════
              // ACTIVE MEMBERSHIP QUOTA CARD
              // ═══════════════════════════════════════
              if (activeMem != null && (activeMem['isActive'] == true)) ...[
                _buildActiveMembershipCard(context, activeMem),
                const SizedBox(height: 20),
              ],

              // ═══════════════════════════════════════
              // DAILY VITALS & HEALTH TRACKER WIDGET
              // ═══════════════════════════════════════
              _buildDailyVitalsWidget(),

              const SizedBox(height: 24),



              // ═══════════════════════════════════════
              // UPCOMING APPOINTMENT
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Upcoming Appointment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                    const SizedBox(height: 12),
                    if (_isLoadingAppointment)
                      const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator(color: Color(0xFF4F46E5))))
                    else if (_upcomingAppointment == null)
                      // Edge case: No upcoming appointments
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF9FAFB),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: const Color(0xFFEEF2F6), width: 2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: const BoxDecoration(color: Color(0xFFF3F4F6), shape: BoxShape.circle),
                              child: const Icon(Icons.event_available_rounded, color: Color(0xFF9CA3AF), size: 24),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('No scheduled appointments', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF4B5563))),
                                  const SizedBox(height: 4),
                                  const Text('Book a consultation today.', style: TextStyle(fontSize: 12, color: Color(0xFF6B7280))),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: () => context.push('/doctors'),
                              style: TextButton.styleFrom(
                                backgroundColor: const Color(0xFF4F46E5).withOpacity(0.1),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              ),
                              child: const Text('Book Now', style: TextStyle(color: Color(0xFF4F46E5), fontSize: 13, fontWeight: FontWeight.bold)),
                            )
                          ],
                        ),
                      )
                    else
                      Builder(builder: (context) {
                        final a = _upcomingAppointment!;
                        final doctorInfo = a['doctorInfo'] is Map ? a['doctorInfo'] as Map : {};
                        final doctorName = doctorInfo['doctorName']?.toString() ?? 'Doctor';
                        final name = doctorName.startsWith('Dr.') ? doctorName : 'Dr. $doctorName';
                        final avatarUrl = doctorInfo['avatarUrl']?.toString() ?? '';
                        final type = a['type']?.toString() ?? 'ONLINE';
                        final isOnline = type == 'ONLINE';
                        final dateFormatted = _formatAppointmentDate(a['date'] ?? '');
                        
                        // Map avatar URL or name fragments to actual asset filenames
                        String? assetPath;
                        final cleanAvatar = avatarUrl.replaceAll(RegExp(r'^/'), '').toLowerCase();
                        final cleanName = name.toLowerCase();
                        const assetMap = {
                          'laxmi': 'assets/laxmi-singh2.jpeg',
                          'priyanka': 'assets/priyanka-bhagat.jpeg',
                          'bhagat': 'assets/priyanka-bhagat.jpeg',
                          'shikha': 'assets/shikha-sharma.jpeg',
                          'sharma': 'assets/shikha-sharma.jpeg',
                          'ujjwal': 'assets/ujjawal2.jpeg',
                          'aswiin': 'assets/aswiin.jpeg',
                          'souvik': 'assets/souvik.jpeg',
                          'ayushi': 'assets/ayushi.jpeg',
                          'john': 'assets/user-avatar.png',
                          'smith': 'assets/user-avatar.png',
                          'avatar': 'assets/user-avatar.png',
                        };
                        
                        for (final entry in assetMap.entries) {
                          if (cleanAvatar.contains(entry.key) || cleanName.contains(entry.key)) {
                            assetPath = entry.value;
                            break;
                          }
                        }

                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: const Color(0xFFEEF2F6)),
                            boxShadow: const [BoxShadow(color: Color(0x08000000), blurRadius: 16, offset: Offset(0, 8))],
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 56,
                                height: 56,
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  color: const Color(0xFFF3F4F6),
                                ),
                                child: assetPath != null
                                    ? ClipRRect(
                                        borderRadius: BorderRadius.circular(16),
                                        child: Image.asset(assetPath, fit: BoxFit.cover),
                                      )
                                    : const Icon(Icons.person, color: Color(0xFF9CA3AF), size: 28),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF111827))),
                                    const SizedBox(height: 4),
                                    Text('$dateFormatted • ${isOnline ? 'Video Call' : 'In-Person'}', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: const Color(0xFF4F46E5).withOpacity(0.9))),
                                  ],
                                ),
                              ),
                              Container(
                                width: 40,
                                height: 40,
                                decoration: BoxDecoration(color: isOnline ? const Color(0xFFEEF2FF) : const Color(0xFFF0FDF4), shape: BoxShape.circle),
                                child: Icon(isOnline ? Icons.videocam_rounded : Icons.local_hospital_rounded, color: isOnline ? const Color(0xFF4F46E5) : const Color(0xFF10B981), size: 20),
                              ),
                            ],
                          ),
                        );
                      }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // FREE HEALTH CHECKUP BANNER
              // ═══════════════════════════════════════

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF3B82F6), Color(0xFF2563EB)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                        blurRadius: 12,
                        offset: const Offset(0, 6),
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Text(
                                'LIMITED TIME',
                                style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1),
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Free Health Checkup',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Register now for a complimentary full-body basic checkup.',
                              style: TextStyle(color: Colors.white70, fontSize: 13),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: () => _showRegistrationDialog(context),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: const Color(0xFF2563EB),
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text('Register Now', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                            )
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.15),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.favorite_rounded, color: Colors.white, size: 40),
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // QUICK ACTION GRID
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.12,
                  children: [
                    _buildActionItem(context, 'My Appointments', 'Schedule & History', Icons.calendar_month_rounded, [const Color(0xFF10B981), const Color(0xFF059669)], () => context.push('/appointments')),
                    _buildActionItem(context, 'Consult Online', 'Instant Doctor Video', Icons.video_camera_front_rounded, [const Color(0xFF0D9488), const Color(0xFF0F766E)], () => context.push('/doctors')),
                    _buildActionItem(context, 'Checkups & Tests', 'Home Blood Tests & Scans', Icons.biotech_rounded, [const Color(0xFF059669), const Color(0xFF047857)], () => context.push('/checkups')),
                    AppConfig.isPlayStoreMode
                        ? _buildActionItem(context, 'Health Tips', 'Daily Advice', Icons.tips_and_updates_rounded, [const Color(0xFF34D399), const Color(0xFF059669)], () => context.go('/health_feed'))
                        : _buildActionItem(context, 'Ask Medical AI', '24/7 AI Assessment', Icons.smart_toy_rounded, [const Color(0xFF0284C7), const Color(0xFF0369A1)], () => context.push('/ai_assistant')),
                    _buildActionItem(context, 'Medical Records', 'Reports & Vault', Icons.folder_shared_rounded, [const Color(0xFF14B8A6), const Color(0xFF0D9488)], () => context.push('/records')),
                    _buildActionItem(context, 'Buy Medicine', 'Doorstep Delivery (Soon)', Icons.local_pharmacy_rounded, [const Color(0xFFF59E0B), const Color(0xFFD97706)], () => context.push('/medicine')),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // MISSION100 CARE PLANS
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Healthcare Care Plans', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                    InkWell(
                      onTap: () => context.push('/memberships'),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        child: Row(
                          children: [
                            Text(
                              'Memberships Hub',
                              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Theme.of(context).primaryColor),
                            ),
                            const SizedBox(width: 4),
                            Icon(Icons.arrow_forward_ios_rounded, size: 12, color: Theme.of(context).primaryColor),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 340,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  children: [
                    _buildCarePlanCard(
                      context: context,
                      title: 'Free Employee Plan',
                      subtitle: 'Basic Health & Vital Logging',
                      price: '₹0',
                      perDayText: 'Free Forever',
                      badgeText: 'STARTER TIER',
                      primaryColor: const Color(0xFF10B981),
                      benefits: [
                        'Monthly Office Health Checkups (12 Visits)',
                        'Blood Pressure (BP) Monitoring regularly',
                        'Blood Sugar tracking and monitoring',
                        'SpO2 & Weight monitoring',
                        '1 general doctor consultation included',
                      ],
                      buttonText: 'Activate Free Plan',
                    ),
                    _buildCarePlanCard(
                      context: context,
                      title: 'Silver Care',
                      subtitle: 'Basic Preventive Healthcare',
                      price: '₹2,999 / yr',
                      originalPrice: '₹8,000',
                      perDayText: 'Only ₹8 / day',
                      badgeText: 'PREVENTIVE CARE',
                      primaryColor: const Color(0xFF475569),
                      benefits: [
                        '12 Online Doctor Consultations / Year',
                        'Full Body Health Checkup at Home',
                        'Blood Sugar & BP Monitoring at Home',
                        'SpO2 Oxygen Monitoring at Home',
                        'Digital medical records vault storage',
                      ],
                      buttonText: 'Buy Silver Care',
                    ),
                    _buildCarePlanCard(
                      context: context,
                      title: 'Gold Longevity',
                      subtitle: 'Complete Healthcare & Access',
                      price: '₹4,999 / yr',
                      originalPrice: '₹12,000',
                      perDayText: 'Only ₹14 / day',
                      badgeText: 'ADVANCED CARE',
                      primaryColor: const Color(0xFFD97706),
                      benefits: [
                        '12 Online Doctor Consultations / Year',
                        '2 Home Doctor Visits Per Year',
                        'Full Body Health Checkup at Home',
                        'Blood Sugar & Vitals at Home',
                        'Priority booking & Dedicated Coordinator',
                      ],
                      buttonText: 'Buy Gold Longevity',
                    ),
                    _buildCarePlanCard(
                      context: context,
                      title: 'Diamond Platinum',
                      subtitle: 'Complete Healthcare Premium',
                      price: '₹9,999 / yr',
                      originalPrice: '₹27,000',
                      perDayText: 'Only ₹27 / day',
                      badgeText: 'COMPLETE HEALTH',
                      primaryColor: const Color(0xFF2563EB),
                      isPopular: true,
                      benefits: [
                        'Everything in Gold Care Plan Included',
                        '12 Home Doctor Visits Per Year',
                        'ECG Heart Checkup at Home',
                        'Dietician & Fitness Consultations',
                        '24/7 emergency medical support wrapper',
                      ],
                      buttonText: 'Buy Diamond Platinum',
                    ),
                    _buildCarePlanCard(
                      context: context,
                      title: 'Pro Fitness Plan',
                      subtitle: 'Elite Athletic & Metabolic Care',
                      price: '₹19,999 / yr',
                      originalPrice: '₹35,000',
                      perDayText: 'Only ₹55 / day',
                      badgeText: 'ELITE ATHLETIC',
                      primaryColor: const Color(0xFF059669),
                      benefits: [
                        'All Diamond Platinum benefits included',
                        'Personal Clinical Fitness Trainer',
                        'Sports Nutritionist consultations (4/Year)',
                        'Bi-monthly VO2 Max / metabolic profiling',
                        'Customized recovery & longevity protocol',
                      ],
                      buttonText: 'Buy Pro Fitness Plan',
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // OFFICIAL HEALTH CHECKUPS & BLOOD TESTS
              // ═══════════════════════════════════════
              _buildWebsitePackages(context),

              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // CLINICAL FOCUS AREAS
              // ═══════════════════════════════════════
              _buildClinicalFocusAreas(context),

              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // FEATURED DOCTORS
              // ═══════════════════════════════════════
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Top Specialists', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                    TextButton(onPressed: () => context.push('/doctors'), child: const Text('See All', style: TextStyle(color: Color(0xFF4F46E5), fontWeight: FontWeight.bold))),
                  ],
                ),
              ),
              if (_isLoadingDoctors)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: CircularProgressIndicator(color: Color(0xFF10B981))),
                )
              else if (_featuredDoctors.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(32.0),
                  child: Center(child: Text('No featured doctors available.', style: TextStyle(color: Colors.grey))),
                )
              else
                if (_filteredDoctors.isEmpty && ((_searchQuery).isNotEmpty || _hasActiveFilters))
                  Padding(
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.search_off_rounded, size: 48, color: Colors.grey.shade300),
                          const SizedBox(height: 12),
                          Text('No doctors match your filters', style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600)),
                          const SizedBox(height: 8),
                          TextButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _searchQuery = '';
                                _filterSpecialty = null;
                                _filterMinRating = null;
                                _filterConsultationType = null;
                                _filterMinExperience = null;
                              });
                            },
                            child: const Text('Clear all filters', style: TextStyle(color: Color(0xFF4F46E5))),
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  SizedBox(
                    height: 350,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      itemCount: _filteredDoctors.length,
                      itemBuilder: (context, index) {
                        return Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width * 0.8,
                            child: _buildFeaturedDoctorCard(context, _filteredDoctors[index]),
                          ),
                        );
                      },
                    ),
                  ),
              const SizedBox(height: 24),

              // ═══════════════════════════════════════
              // LONGEVITY NEWSLETTER
              // ═══════════════════════════════════════
              _buildLongevityNewsletterCard(context),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLongevityNewsletterCard(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF047857)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF059669).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.mark_email_unread_rounded, color: Colors.white, size: 24),
                ),
                const SizedBox(width: 12),
                const Expanded(
                  child: Text(
                    'Mission100 Longevity Bulletin',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.3,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Join thousands receiving weekly clinical updates on biomarker reversal, cardiac longevity, metabolic health, and nutritional protocols.',
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 12.5,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _newsletterEmailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white, fontSize: 13),
                    decoration: InputDecoration(
                      hintText: 'Enter your email address',
                      hintStyle: TextStyle(color: Colors.white.withOpacity(0.55), fontSize: 13),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.12),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide(color: Colors.white.withOpacity(0.2))),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.white, width: 1.5)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isNewsletterSubmitting ? null : _subscribeNewsletter,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFF065F46),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    elevation: 0,
                  ),
                  child: _isNewsletterSubmitting
                      ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(color: Color(0xFF065F46), strokeWidth: 2))
                      : const Text('Subscribe', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionItem(
    BuildContext context, 
    String title, 
    String subtitle, 
    IconData iconData, 
    List<Color> gradientColors, 
    VoidCallback onTap
  ) {
    final accentColor = gradientColors.first;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(22),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: accentColor.withOpacity(0.18), width: 1.5),
          boxShadow: [
            BoxShadow(
              color: accentColor.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: gradientColors,
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: accentColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(iconData, color: Colors.white, size: 22),
                ),
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: accentColor.withOpacity(0.08),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.arrow_forward_rounded, color: accentColor, size: 12),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    color: Color(0xFF0F172A),
                    height: 1.1,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Colors.grey.shade500,
                    height: 1.1,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeaturedDoctorCard(BuildContext context, dynamic doc) {
    final user = doc['user'] ?? {};
    final profile = user['profile'] ?? {};
    final name = 'Dr. ${profile['firstName'] ?? ''} ${profile['lastName'] ?? ''}'.trim();
    final specialty = doc['specialization'] ?? doc['specialty'] ?? 'General Practitioner';
    final rating = doc['rating']?.toString() ?? '4.8';
    final about = doc['about'] ?? doc['bio'] ?? 'Experienced physician committed to holistic healthcare.';
    final imagePath = doc['imagePath'] ?? 'assets/user-avatar.png';
    final doctorId = doc['_id']?.toString();
    List<String> tags = (doc['specialties'] as List?)?.map((e) => e.toString()).toList() ?? [specialty];
    if (tags.length > 3) tags = tags.sublist(0, 3); // max 3 tags

    return Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: const [BoxShadow(color: Color(0x0D000000), blurRadius: 20, offset: Offset(0, 4))],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Dark Gradient Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF0F172A), Color(0xFF1E3A5F), Color(0xFF065F46)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0x4DFFFFFF), width: 2.5),
                        boxShadow: const [BoxShadow(color: Color(0x4D000000), blurRadius: 16, offset: Offset(0, 4))],
                      ),
                      child: Image.asset(
                        imagePath,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 64,
                          height: 64,
                          color: const Color(0xFF134E4A),
                          child: const Icon(Icons.person, color: Colors.white, size: 32),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800)),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(color: const Color(0x3310B981), borderRadius: BorderRadius.circular(8)),
                          child: Text(specialty, style: const TextStyle(color: Color(0xFF10B981), fontSize: 10, fontWeight: FontWeight.w700, letterSpacing: 0.5)),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.verified, color: Color(0xFF10B981), size: 12),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                'Mission100Hospital Verified',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: const Color(0xFF6EE7B7), fontSize: 10, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(color: const Color(0x1EFFFFFF), borderRadius: BorderRadius.circular(12)),
                    child: Column(
                      children: [
                        Text('⭐ $rating', style: const TextStyle(color: Color(0xFFFBBF24), fontSize: 13, fontWeight: FontWeight.w800)),
                        const Text('Rating', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 9, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Body
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(about, style: const TextStyle(color: Color(0xFF4B5563), fontSize: 12, height: 1.4)),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: tags.map((tag) => Container(
                          margin: const EdgeInsets.only(right: 6),
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(8)),
                          child: Text(tag, style: const TextStyle(color: Color(0xFF065F46), fontSize: 11, fontWeight: FontWeight.w600)),
                        )).toList(),
                      ),
                    ),
                    const SizedBox(height: 14),
                  InkWell(
                    onTap: () {
                      context.push('/doctor_detail', extra: {
                        'doctorId': doctorId,
                        'doctor': doc,
                      });
                    },
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Color(0x4D10B981), blurRadius: 16, offset: Offset(0, 4))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text('View Details & Book', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w700)),
                          SizedBox(width: 8),
                          Icon(Icons.arrow_forward, color: Colors.white, size: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      );
  }

  Widget _buildCarePlanCard({
    required BuildContext context,
    required String title,
    required String subtitle,
    required String price,
    String? originalPrice,
    required String perDayText,
    required String badgeText,
    required Color primaryColor,
    required List<String> benefits,
    required String buttonText,
    bool isPopular = false,
  }) {
    return Container(
      width: 270,
      margin: const EdgeInsets.only(right: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: primaryColor.withOpacity(isPopular ? 0.6 : 0.25), width: isPopular ? 2 : 1.5),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(isPopular ? 0.15 : 0.06),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(badgeText, style: TextStyle(color: primaryColor, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(color: primaryColor, borderRadius: BorderRadius.circular(10)),
                    child: const Text('MOST POPULAR', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold)),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: primaryColor)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(color: primaryColor.withOpacity(0.06), borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(price, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: primaryColor)),
                          if (originalPrice != null && originalPrice.isNotEmpty) ...[
                            const SizedBox(width: 5),
                            Text(
                              originalPrice,
                              style: TextStyle(fontSize: 10, decoration: TextDecoration.lineThrough, color: Colors.grey.shade400, fontWeight: FontWeight.w600),
                            ),
                          ],
                        ],
                      ),
                      Text(perDayText, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: primaryColor.withOpacity(0.8))),
                    ],
                  ),
                ),
                const SizedBox(height: 10),
                ...benefits.map((b) => Padding(
                  padding: const EdgeInsets.only(bottom: 5),
                  child: Row(
                    children: [
                      Icon(Icons.check_circle_rounded, color: primaryColor, size: 14),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(b, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: Color(0xFF334155))),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      final priceNumeric = int.parse(price.replaceAll(RegExp(r'[^0-9]'), ''));
                      _showSubscriptionForm(title, priceNumeric, primaryColor);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 10),
                    ),
                    child: Text(buttonText, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveMembershipCard(BuildContext context, Map<String, dynamic> plan) {
    final planName = plan['planName']?.toString() ?? 'Mission100 Care Plan';
    final totalConsultations = (plan['totalConsultations'] as num?)?.toInt() ?? 12;
    final usedConsultations = (plan['usedConsultations'] as num?)?.toInt() ?? 0;
    final remainingConsultations = (totalConsultations - usedConsultations).clamp(0, 99);
    
    final totalCheckups = (plan['totalFullBodyCheckups'] as num?)?.toInt() ?? 1;
    final usedCheckups = (plan['usedFullBodyCheckups'] as num?)?.toInt() ?? 0;
    
    final totalHomeVisits = (plan['totalHomeVisits'] as num?)?.toInt() ?? 0;
    final usedHomeVisits = (plan['usedHomeVisits'] as num?)?.toInt() ?? 0;

    String expiryFormatted = '1 Year Validity';
    if (plan['expiryDate'] != null) {
      try {
        final exp = DateTime.parse(plan['expiryDate'].toString());
        expiryFormatted = 'Valid till ${exp.day}/${exp.month}/${exp.year}';
      } catch (_) {}
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF064E3B), Color(0xFF047857), Color(0xFF059669)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF047857).withOpacity(0.3),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.workspace_premium, color: Color(0xFFFDE047), size: 22),
                    ),
                    const SizedBox(width: 10),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          planName.toUpperCase(),
                          style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                        Text(
                          expiryFormatted,
                          style: TextStyle(color: Colors.white.withOpacity(0.85), fontSize: 11, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF10B981),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text('ACTIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 1)),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(color: Colors.white24, height: 1),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.video_call_rounded, color: Colors.white70, size: 16),
                            SizedBox(width: 6),
                            Text('Consultations', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text('$remainingConsultations Left', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                        Text('$usedConsultations of $totalConsultations used', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 10)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Row(
                          children: [
                            Icon(Icons.biotech_rounded, color: Colors.white70, size: 16),
                            SizedBox(width: 6),
                            Text('Full Checkup', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(usedCheckups >= totalCheckups ? 'Claimed' : '1 Included', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                        Text(usedCheckups >= totalCheckups ? 'Completed' : 'Ready to book', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 10)),
                      ],
                    ),
                  ),
                ),
                if (totalHomeVisits > 0) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.home_work_rounded, color: Colors.white70, size: 16),
                              SizedBox(width: 6),
                              Text('Home Visits', style: TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text('${totalHomeVisits - usedHomeVisits} Left', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900)),
                          Text('$usedHomeVisits of $totalHomeVisits used', style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 10)),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWebsitePackages(BuildContext context) {
    final packages = [
      {
        'id': 'heart_checkup',
        'title': 'Heart Check-up at Home',
        'subtitle': 'Prevent heart attack before it happens with home ECG & Cardiac Risk Mapping',
        'price': 499,
        'originalPrice': 999,
        'badge': 'CARDIAC CARE',
        'color': const Color(0xFFE11D48),
        'tests': [
          '12-Lead Portable ECG Test at Home',
          'Blood Pressure & Pulse Rhythm Analysis',
          'Fasting Blood Sugar Test at Home',
          'Pulse Rate & Rhythm Variability Monitoring',
          'Doctor Verified Heart Health Report',
          'Free Doorstep Technician Visit Included',
        ],
      },
      {
        'id': 'full_body_checkup',
        'title': 'Full Body Check-up',
        'subtitle': 'Comprehensive 62 vital parameters with complete blood & organ screening',
        'price': 999,
        'originalPrice': 2499,
        'badge': 'MOST POPULAR',
        'color': const Color(0xFF10B981),
        'tests': [
          'Complete Blood Count (CBC - 28 parameters)',
          'Kidney Advanced Test (KFT/RFT - 7 tests)',
          'Liver Function Extended (LFT - 12 tests)',
          'Lipid Profile Advanced (10 parameters)',
          'Thyroid Advanced (T3, T4, UTSH)',
          'Diabetes Profile (HbA1c & Fasting Glucose)',
          'ECG & Blood Pressure Mapping at Home',
          'Free Home Sample Collection & Verified Report',
        ],
      },
      {
        'id': 'complete_health_checkup',
        'title': 'Complete Health Check-up',
        'subtitle': '69 vital parameters including Vitamins, Thyroid, Cardiac Markers & Diabetes',
        'price': 1999,
        'originalPrice': 3499,
        'badge': 'COMPREHENSIVE',
        'color': const Color(0xFF0D9488),
        'tests': [
          'All 62 Parameters from Full Body Check-up',
          'Vitamin D3 (25-Hydroxy) & Vitamin B12 Profile',
          'Cardiac Risk Markers (Lipoprotein-a, ApoA1, ApoB, hs-CRP)',
          'Thyroid Advanced Total (T3, T4, UTSH)',
          'HbA1c (3-Month Glycemic Average)',
          'Free Home Sample Collection by Senior Phlebotomist',
          'Doctor Teleconsultation Included for Report Review',
        ],
      },
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Lab Tests & Health Checkups', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                  SizedBox(height: 2),
                  Text('Certified diagnostics with free home collection', style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
                ],
              ),
              TextButton(
                onPressed: () => context.push('/checkups'),
                child: const Text('View All', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 420,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            scrollDirection: Axis.horizontal,
            itemCount: packages.length,
            separatorBuilder: (_, __) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final pkg = packages[index];
              final Color themeColor = pkg['color'] as Color;
              final tests = pkg['tests'] as List<String>;

              return InkWell(
                onTap: () => context.push('/test_detail', extra: pkg),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  width: 300,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 16, offset: Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: themeColor.withOpacity(0.08),
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(color: themeColor, borderRadius: BorderRadius.circular(8)),
                                  child: Text(pkg['badge'] as String, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                                ),
                                Row(
                                  children: [
                                    Text('₹${pkg['originalPrice']}', style: TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey.shade500, fontSize: 12)),
                                    const SizedBox(width: 6),
                                    Text('₹${pkg['price']}', style: TextStyle(color: themeColor, fontSize: 18, fontWeight: FontWeight.w900)),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(pkg['title'] as String, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                            const SizedBox(height: 4),
                            Text(pkg['subtitle'] as String, maxLines: 2, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.3)),
                          ],
                        ),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Tests & Inclusions:', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                              const SizedBox(height: 8),
                              Expanded(
                                child: ListView.separated(
                                  physics: const NeverScrollableScrollPhysics(),
                                  itemCount: tests.length > 4 ? 4 : tests.length,
                                  separatorBuilder: (_, __) => const SizedBox(height: 6),
                                  itemBuilder: (ctx, i) => Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.check_circle_rounded, color: themeColor, size: 14),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          tests[i],
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(fontSize: 11, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 36,
                                child: OutlinedButton(
                                  onPressed: () => context.push('/test_detail', extra: pkg),
                                  style: OutlinedButton.styleFrom(
                                    side: BorderSide(color: themeColor, width: 1.5),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: Text('Inspect Biomarkers', style: TextStyle(color: themeColor, fontSize: 11.5, fontWeight: FontWeight.bold)),
                                ),
                              ),
                              const SizedBox(height: 8),
                              SizedBox(
                                width: double.infinity,
                                height: 42,
                                child: ElevatedButton(
                                  onPressed: () {
                                    _showHealthCheckupBookingForm(
                                      context,
                                      pkg['title'] as String,
                                      pkg['price'] as int,
                                      pkg['id'] as String,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: themeColor,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    elevation: 0,
                                  ),
                                  child: Text('Book Package • ₹${pkg['price']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12.5)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDailyVitalsWidget() {
    final int displayCups = _waterCups.clamp(0, 8);
    final bool waterGoalCompleted = displayCups >= 8;
    final int waterMl = displayCups * 250;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: const Color(0xFFE2E8F0)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Title Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.directions_run_rounded, color: Color(0xFF4F46E5), size: 20),
                    SizedBox(width: 8),
                    Text('Daily Health Activity', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                  ],
                ),
                InkWell(
                  onTap: () => context.push('/fitness'),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF10B981), Color(0xFF059669)]),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Fitness Hub', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 11)),
                        SizedBox(width: 4),
                        Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 13),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Item 1: Steps Goal Row (Scoped Consumer to prevent full-dashboard rebuilds)
            Consumer(
              builder: (context, ref, _) {
                final fitnessState = ref.watch(fitnessProvider);
                final int liveSteps = fitnessState.steps > _steps ? fitnessState.steps : _steps;
                final int stepGoal = fitnessState.stepGoal > 0 ? fitnessState.stepGoal : 8000;
                final double stepsProgress = (liveSteps / stepGoal).clamp(0.0, 1.0);
                return Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF1F5F9)),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(12)),
                            child: const Icon(Icons.directions_walk_rounded, color: Color(0xFF16A34A), size: 22),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Steps Walked', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E293B))),
                                    Text('$liveSteps / $stepGoal', style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF16A34A))),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(4),
                                  child: LinearProgressIndicator(
                                    value: stepsProgress,
                                    minHeight: 6,
                                    backgroundColor: const Color(0xFFE2E8F0),
                                    valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF16A34A)),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${(stepsProgress * 100).toInt()}% Goal • ~${(liveSteps * 0.04).toInt()} Est. kcal • ${fitnessState.sensorAvailable ? 'Phone Sensor Active' : 'Sensor / GPS Hub'}',
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    const SizedBox(width: 6),
                                    InkWell(
                                      onTap: () => context.push('/fitness'),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                        decoration: BoxDecoration(color: const Color(0xFF16A34A), borderRadius: BorderRadius.circular(8)),
                                        child: Row(
                                          children: [
                                            Icon(fitnessState.sensorAvailable ? Icons.sensors_rounded : Icons.directions_run_rounded, color: Colors.white, size: 12),
                                            const SizedBox(width: 4),
                                            Text(fitnessState.sensorAvailable ? 'Sensor Live' : 'Track', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 11)),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            // Item 2: Water Tracker Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: waterGoalCompleted ? const Color(0xFFECFDF5) : const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: waterGoalCompleted ? const Color(0xFFA7F3D0) : const Color(0xFFDBEAFE)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: Icon(
                      waterGoalCompleted ? Icons.check_circle_rounded : Icons.water_drop_rounded,
                      color: waterGoalCompleted ? const Color(0xFF059669) : const Color(0xFF2563EB),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          waterGoalCompleted ? 'Hydration Goal Completed!' : 'Water Intake Tracker',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: waterGoalCompleted ? const Color(0xFF059669) : const Color(0xFF1E40AF),
                          ),
                        ),
                        Text('$displayCups / 8 Cups ($waterMl ml)', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                      ],
                    ),
                  ),
                  if (waterGoalCompleted)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFF059669), borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                        children: [
                          Icon(Icons.verified_rounded, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('Goal Met', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    )
                  else
                    InkWell(
                      onTap: () {
                        setState(() {
                          if (_waterCups < 8) _waterCups++;
                          if (_waterCups > 8) _waterCups = 8;
                        });
                        _saveVitals(waterCups: _waterCups);
                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              _waterCups >= 8
                                  ? '🎉 Daily Hydration Goal Completed! (8/8 Cups • 2000 ml)'
                                  : '💧 Added 1 Cup of Water! ($_waterCups/8 Cups total)',
                            ),
                            backgroundColor: _waterCups >= 8 ? const Color(0xFF059669) : null,
                          ),
                        );
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(color: const Color(0xFF2563EB), borderRadius: BorderRadius.circular(10)),
                        child: const Row(
                          children: [
                            Icon(Icons.add, color: Colors.white, size: 14),
                            SizedBox(width: 4),
                            Text('Add Cup', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Item 3: Blood Pressure & Heart Rate Tracker Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFFFF1F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFFE4E6)),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12)),
                    child: const Icon(Icons.favorite_rounded, color: Color(0xFFE11D48), size: 20),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Blood Pressure & Pulse', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFFBE123C))),
                        Text('$_systolic/$_diastolic mmHg • $_heartRate BPM', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Color(0xFF1E293B))),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () => _showLogBpDialog(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(color: const Color(0xFFE11D48), borderRadius: BorderRadius.circular(10)),
                      child: const Row(
                        children: [
                          Icon(Icons.edit, color: Colors.white, size: 14),
                          SizedBox(width: 4),
                          Text('Log BP', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showLogBpDialog(BuildContext context) {
    final sysCtrl = TextEditingController(text: _systolic.toString());
    final diaCtrl = TextEditingController(text: _diastolic.toString());
    final hrCtrl = TextEditingController(text: _heartRate.toString());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Icon(Icons.favorite_rounded, color: Color(0xFFE11D48)),
            SizedBox(width: 10),
            Text('Log Blood Pressure & Pulse', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: sysCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Systolic (mmHg)', hintText: 'e.g. 120'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Diastolic (mmHg)', hintText: 'e.g. 80'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hrCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Resting Pulse (BPM)', hintText: 'e.g. 72'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final sys = int.tryParse(sysCtrl.text) ?? _systolic;
              final dia = int.tryParse(diaCtrl.text) ?? _diastolic;
              final hr = int.tryParse(hrCtrl.text) ?? _heartRate;
              setState(() {
                _systolic = sys;
                _diastolic = dia;
                _heartRate = hr;
              });
              _saveVitals(systolic: sys, diastolic: dia, heartRate: hr);
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('❤️ Blood Pressure Logged: $sys/$dia mmHg • $hr BPM'),
                  backgroundColor: const Color(0xFF10B981),
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            child: const Text('Save Vitals', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showHeartCheckupDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            Text('❤️ ', style: TextStyle(fontSize: 22)),
            Text('Complete Heart Checkup', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Prevent Heart Attack Before It Happens!', style: TextStyle(fontWeight: FontWeight.w900, color: Color(0xFFDC2626))),
            SizedBox(height: 12),
            Text('Package Includes:'),
            SizedBox(height: 6),
            Text('• Senior Doctor Consultation at Home'),
            Text('• ECG Testing & Instant Reporting'),
            Text('• Customized Diet & Lifestyle Guidance'),
            SizedBox(height: 16),
            Text('Call for Appointment:', style: TextStyle(color: Colors.grey, fontSize: 12)),
            Text('+91 9220620209', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.teal)),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _showHealthCheckupBookingForm(context, 'Heart Check-up at Home', 499, 'heart_checkup');
            },
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
            child: const Text('BOOK HOME VISIT NOW • ₹499', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showRegistrationDialog(BuildContext context) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();
    final ageController = TextEditingController();
    final dateController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('Free Health Checkup', style: TextStyle(fontWeight: FontWeight.bold)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text('Please fill out your details to register for the complimentary checkup.', style: TextStyle(color: Colors.grey, fontSize: 13)),
                const SizedBox(height: 20),
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: phoneController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'Phone Number',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email Address',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: ageController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Age',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        decoration: const InputDecoration(
                          labelText: 'Gender',
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.wc_outlined),
                        ),
                        items: ['Male', 'Female', 'Other'].map((String value) {
                          return DropdownMenuItem<String>(
                            value: value,
                            child: Text(value),
                          );
                        }).toList(),
                        onChanged: (_) {},
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: dateController,
                  readOnly: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: DateTime.now(),
                      firstDate: DateTime.now(),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                    );
                    if (picked != null) {
                      dateController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
                    }
                  },
                  decoration: const InputDecoration(
                    labelText: 'Preferred Date (Optional)',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.date_range_outlined),
                    hintText: 'Select a Date',
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              onPressed: () async {
                final name = nameController.text.trim();
                final phone = phoneController.text.trim();
                if (name.isEmpty || phone.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter name and phone number')),
                  );
                  return;
                }
                Navigator.pop(context);
                try {
                  await ApiClient().dio.post('/health/checkups', data: {
                    'focusArea': 'Free Health Checkup',
                    'patientName': name,
                    'phone': phone,
                    'dob': ageController.text.trim().isNotEmpty ? ageController.text.trim() : 'Not specified',
                    'gender': 'Not specified',
                    'address': 'Home Visit requested',
                    'preferredDate': dateController.text.trim().isNotEmpty ? dateController.text.trim() : 'As soon as possible',
                    'symptoms': 'Complimentary full-body basic checkup registration',
                  });
                  _fetchBookedCheckups();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Registration submitted successfully! Our team will contact you to schedule your free checkup.'),
                        backgroundColor: Color(0xFF10B981),
                      ),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Failed to submit registration. Please try again.'), backgroundColor: Colors.red),
                    );
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: const Text('Submit Registration'),
            ),
          ],
        );
      }
    );
  }

  Widget _buildClinicalFocusAreas(BuildContext context) {
    final areas = [
      {'icon': '❤️', 'title': 'Cardiac Wellness', 'slug': 'heart-attack-prevention', 'desc': 'Prioritizing cardiac safety through advanced ECG analysis, blood pressure mapping, and risk assessment.'},
      {'icon': '⏳', 'title': 'Lifestyle Longevity', 'slug': 'anti-aging-science', 'desc': 'Biological age testing, mitochondrial repair, and longevity science to extend healthy years.'},
      {'icon': '🛡️', 'title': 'Early Detection', 'slug': 'body-preservation', 'desc': 'Screening 69+ vital biomarkers to detect silent metabolic and organ diseases decades early.'},
      {'icon': '📊', 'title': 'Vital Monitoring', 'slug': 'vital-monitoring', 'desc': 'Continuous 24/7 telemetry monitoring of blood pressure, SpO2, heart rate, and glucose.'},
      {'icon': '🦴', 'title': 'Rehabilitation & Bone Strength', 'slug': 'bone-strength', 'desc': 'DXA bone mineral density profiling and physical therapy to preserve mobility into senior years.'},
      {'icon': '🥗', 'title': 'Cellular Nutrition, Yoga & Ayurveda', 'slug': 'yoga-ayurveda', 'desc': 'Vedic dosha alignment, clinical nutrition, microbiome restoration, and pranayama vitality protocols.'},
      {'icon': '🩸', 'title': 'Metabolic & Sugar Control', 'slug': 'metabolic-sugar-control', 'desc': 'Reversing insulin resistance, optimizing HbA1c, and protecting microvasculature from sugar damage.'},
      {'icon': '💊', 'title': 'Vitamins & Cellular Defense', 'slug': 'Vitamins', 'desc': 'Replenishing critical Vitamin B12, D3, and trace mineral deficiencies to fortify immunity.'},
      {'icon': '🧠', 'title': 'Happiness, Emotional Vitality & Mental Health', 'slug': 'mental-health-stress', 'desc': 'Neuro-resilience, cortisol regulation, deep sleep optimization, mindfulness and emotional wellbeing.'},
      {'icon': '📈', 'title': 'Longevity Modeling', 'slug': 'longevity-modeling', 'desc': 'Actuarial health risk modeling and predictive analytics for achieving a healthy 100-year life.'},
      {'icon': '👤', 'title': 'Behavioral Analysis', 'slug': 'behavioral-analysis', 'desc': 'Habit restructuring, circadian clock synchronization, and sustainable wellness coaching.'},
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Clinical Focus Areas',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF111827)),
              ),
              Text(
                '11 Core Pillars',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500),
              ),
            ],
          ),
          const SizedBox(height: 16),
          GridView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.54,
            ),
            itemCount: areas.length,
            itemBuilder: (context, index) {
              final area = areas[index];
              return InkWell(
                onTap: () => context.push('/service_detail', extra: area),
                borderRadius: BorderRadius.circular(20),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF0FDF4),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFDCFCE7), width: 1.5),
                    boxShadow: const [BoxShadow(color: Color(0x0A000000), blurRadius: 10, offset: Offset(0, 4))],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [BoxShadow(color: Color(0x0D000000), blurRadius: 6, offset: Offset(0, 2))],
                        ),
                        child: Text(area['icon']!, style: const TextStyle(fontSize: 26)),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        area['title']!,
                        style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13.5, color: Color(0xFF065F46), height: 1.2),
                      ),
                      const SizedBox(height: 6),
                      Expanded(
                        child: Text(
                          area['desc']!,
                          style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), height: 1.35),
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Column(
                        children: [
                          SizedBox(
                            height: 36,
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => context.push('/service_detail', extra: area),
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Color(0xFF10B981), width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                padding: EdgeInsets.zero,
                              ),
                              child: const Text('Clinical Details', style: TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold)),
                            ),
                          ),
                          const SizedBox(height: 8),
                          Builder(
                            builder: (context) {
                              final index = _bookedCheckups.indexWhere(
                                (checkup) => checkup != null && checkup['focusArea'] == area['title'],
                              );
                              final matchedCheckup = index != -1 ? _bookedCheckups[index] : null;

                              if (matchedCheckup != null) {
                                final status = matchedCheckup['status'] ?? 'PENDING';
                                Color statusColor;
                                switch (status.toUpperCase()) {
                                  case 'PENDING': statusColor = const Color(0xFFF59E0B); break;
                                  case 'REVIEWED': statusColor = const Color(0xFF10B981); break;
                                  case 'CANCELLED': statusColor = const Color(0xFFEF4444); break;
                                  default: statusColor = const Color(0xFF6B7280);
                                }

                                return Container(
                                  height: 36,
                                  width: double.infinity,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: statusColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(color: statusColor.withOpacity(0.5)),
                                  ),
                                  child: Text('Status: $status', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: statusColor)),
                                );
                              }

                              return SizedBox(
                                height: 36,
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () => _showHealthCheckupBookingForm(context, area['title']!),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF10B981),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                    elevation: 2,
                                    padding: EdgeInsets.zero,
                                  ),
                                  child: const Text('Book Checkup', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showHealthCheckupBookingForm(BuildContext context, String focusAreaTitle, [int? packagePrice, String? packageId]) {
    final user = ref.read(authProvider).user;
    final profile = user?['profile'] as Map<String, dynamic>?;
    final defaultName = '${profile?['firstName'] ?? ''} ${profile?['lastName'] ?? ''}'.trim();
    final defaultPhone = user?['phone'] ?? '';
    final defaultAddress = profile?['address'] ?? '';

    final dateController = TextEditingController();
    final symptomsController = TextEditingController();
    final nameController = TextEditingController(text: defaultName);
    final phoneController = TextEditingController(text: defaultPhone);
    final addressController = TextEditingController(text: defaultAddress);
    final dobController = TextEditingController();

    final couponController = TextEditingController();
    String? appliedCoupon;
    int discountAmount = 0;
    String? couponMessage;
    bool isCouponValid = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isBooking = false;
        return StatefulBuilder(
          builder: (context, setModalState) {
            final int basePrice = packagePrice ?? 0;
            final int finalPrice = (basePrice - discountAmount).clamp(0, 999999);

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom + 24,
                top: 32,
                left: 24,
                right: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Book Health Checkup', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF111827))),
                      IconButton(
                        icon: const Icon(Icons.close_rounded, color: Color(0xFF94A3B8)),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFECFDF5),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text('For: $focusAreaTitle', style: const TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold, fontSize: 13)),
                      ),
                      if (basePrice > 0) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0FDF4),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: const Color(0xFFBBF7D0)),
                          ),
                          child: Text('Price: ₹$finalPrice', style: const TextStyle(color: Color(0xFF16A34A), fontWeight: FontWeight.w900, fontSize: 13)),
                        ),
                        if (discountAmount > 0) ...[
                          const SizedBox(width: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(6)),
                            child: const Text('10% OFF', style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.w800)),
                          ),
                        ],
                      ],
                    ],
                  ),
                  const SizedBox(height: 24),
                  
                  const Text('Full Name', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'Enter patient name',
                      prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF10B981)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      hintText: 'Enter phone number',
                      prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF10B981)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('Date of Birth', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: dobController,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now().subtract(const Duration(days: 365 * 20)),
                        firstDate: DateTime(1900),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) {
                        dobController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Select Date of Birth',
                      prefixIcon: const Icon(Icons.cake_outlined, color: Color(0xFF10B981)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('Address', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: addressController,
                    decoration: InputDecoration(
                      hintText: 'Enter full address',
                      prefixIcon: const Icon(Icons.home_outlined, color: Color(0xFF10B981)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  const Text('Preferred Date', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: DateTime.now(),
                        firstDate: DateTime.now(),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) {
                        dateController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
                      }
                    },
                    decoration: InputDecoration(
                      hintText: 'Select a Date',
                      prefixIcon: const Icon(Icons.calendar_month_rounded, color: Color(0xFF10B981)),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text('Symptoms or Notes (Optional)', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                  const SizedBox(height: 8),
                  TextField(
                    controller: symptomsController,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Any specific health concerns?',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: Colors.grey.shade300)),
                      focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: Color(0xFF10B981))),
                    ),
                  ),
                  if (basePrice > 0) ...[
                    const SizedBox(height: 16),
                    const Text('Referral / Coupon Code (Optional)', style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF475569))),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: couponController,
                            textCapitalization: TextCapitalization.characters,
                            enabled: appliedCoupon == null,
                            decoration: InputDecoration(
                              hintText: 'e.g. MISSION100, HEALTH10',
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                              prefixIcon: const Icon(Icons.confirmation_number_outlined, color: Color(0xFF10B981)),
                              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: () {
                            final code = couponController.text.trim().toUpperCase();
                            if (appliedCoupon != null) {
                              setModalState(() {
                                appliedCoupon = null;
                                discountAmount = 0;
                                couponMessage = null;
                                isCouponValid = false;
                                couponController.clear();
                              });
                              return;
                            }
                            if (code.isEmpty) {
                              setModalState(() {
                                couponMessage = 'Please enter a coupon code';
                                isCouponValid = false;
                              });
                              return;
                            }
                            final discount = (basePrice * 0.10).round();
                            setModalState(() {
                              appliedCoupon = code;
                              discountAmount = discount;
                              couponMessage = 'Coupon $code applied! 10% discount (-₹$discount)';
                              isCouponValid = true;
                            });
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: appliedCoupon != null ? Colors.red.shade400 : const Color(0xFF0F172A),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                          ),
                          child: Text(
                            appliedCoupon != null ? 'Remove' : 'Apply',
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                    if (couponMessage != null) ...[
                      const SizedBox(height: 6),
                      Text(
                        couponMessage!,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isCouponValid ? const Color(0xFF10B981) : Colors.red,
                        ),
                      ),
                    ],
                  ],
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      onPressed: isBooking ? null : () async {
                        if (dateController.text.trim().isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a preferred date')));
                          return;
                        }

                        setModalState(() => isBooking = true);

                        try {
                          final noteWithCoupon = appliedCoupon != null
                              ? '${symptomsController.text.trim()} [Coupon applied: $appliedCoupon (-₹$discountAmount)]'.trim()
                              : symptomsController.text.trim();

                          await ApiClient().dio.post(
                            '/health/checkups',
                            data: {
                              'focusArea': focusAreaTitle,
                              'packageId': packageId ?? focusAreaTitle.toLowerCase().replaceAll(' ', '_'),
                              'price': finalPrice,
                              'discount': discountAmount,
                              'couponCode': appliedCoupon,
                              'paymentStatus': (finalPrice > 0) ? 'PENDING' : 'FREE',
                              'preferredDate': dateController.text.trim(),
                              'symptoms': noteWithCoupon,
                              'patientName': nameController.text.trim(),
                              'phone': phoneController.text.trim(),
                              'dob': dobController.text.trim(),
                              'address': addressController.text.trim(),
                              'gender': 'Not specified',
                              'patientPhone': phoneController.text.trim(),
                              'patientDob': dobController.text.trim(),
                              'patientAddress': addressController.text.trim(),
                            },
                          );
                          
                          if (context.mounted) {
                            _fetchBookedCheckups();
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Row(
                                  children: [
                                    const Icon(Icons.check_circle_rounded, color: Colors.white),
                                    const SizedBox(width: 12),
                                    Expanded(child: Text('Checkup for $focusAreaTitle booked successfully!', style: const TextStyle(fontWeight: FontWeight.bold))),
                                  ],
                                ),
                                backgroundColor: const Color(0xFF10B981),
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            setModalState(() => isBooking = false);
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to book checkup. Please try again.'), backgroundColor: Colors.red));
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: isBooking
                          ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : Text(
                              finalPrice > 0 ? 'Confirm Booking • ₹$finalPrice' : 'Confirm Free Checkup',
                              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}

  void _onPaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final verifyRes = await ApiClient().dio.post('/payments/verify-subscription', data: {
        'razorpayOrderId': response.orderId ?? _pendingPlanOrderId,
        'razorpayPaymentId': response.paymentId,
        'razorpaySignature': response.signature,
      });

      if (verifyRes.data['success'] == true) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle_rounded, color: Colors.white),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('Subscription Activated Successfully!', style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
              backgroundColor: const Color(0xFF10B981),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      } else {
        throw Exception('Payment verification failed');
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification Failed. Contact Support.'), backgroundColor: Colors.red));
    }
  }

  void _onPaymentError(PaymentFailureResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment cancelled or failed.'), backgroundColor: Colors.red));
    }
  }

  void _onExternalWallet(ExternalWalletResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('External Wallet Selected: ${response.walletName}')));
    }
  }

  void _showSubscriptionForm(String planTitle, int priceNumeric, Color primaryColor) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final emailController = TextEditingController();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        bool isProcessing = false;

        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              margin: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
              ),
              padding: const EdgeInsets.all(24),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Subscribe to $planTitle', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: primaryColor)),
                              const SizedBox(height: 4),
                              Text('Amount to Pay: ₹$priceNumeric', style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    const Text('Subscriber Details', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                    const SizedBox(height: 16),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(labelText: 'Full Name', prefixIcon: const Icon(Icons.person_outline), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(labelText: 'Phone Number', prefixIcon: const Icon(Icons.phone_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(labelText: 'Email Address (For Invoice)', prefixIcon: const Icon(Icons.email_outlined), border: OutlineInputBorder(borderRadius: BorderRadius.circular(16))),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: isProcessing ? null : () async {
                          if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill all required fields.')));
                            return;
                          }

                          setModalState(() => isProcessing = true);

                          if (priceNumeric == 0) {
                            try {
                              await ApiClient().dio.post(
                                '/payments/activate-free-plan',
                                data: {'planName': planTitle},
                              );
                            } catch (_) {}
                            if (context.mounted) {
                              Navigator.pop(context);
                              setState(() {});
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: const Row(
                                    children: [
                                      Icon(Icons.check_circle_rounded, color: Colors.white),
                                      SizedBox(width: 12),
                                      Expanded(child: Text('Free Plan Activated Successfully! 🎉', style: TextStyle(fontWeight: FontWeight.bold))),
                                    ],
                                  ),
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                              );
                            }
                            return;
                          }

                          try {
                            final orderRes = await ApiClient().dio.post(
                              '/payments/create-subscription-order',
                              data: {
                                'planName': planTitle,
                                'amount': priceNumeric,
                                'currency': 'INR',
                              },
                            );

                            final orderData = orderRes.data['data'];
                            final orderId = orderData['razorpayOrderId'];
                            final keyId = orderData['keyId'] ?? 'rzp_live_T4v3QB7PdhCdqD';
                            _pendingPlanOrderId = orderId;

                            if (context.mounted) {
                              Navigator.pop(context);
                            }

                            final options = {
                              'key': keyId,
                              'amount': orderData['amount'],
                              'currency': 'INR',
                              'name': 'Mission100 Hospital',
                              'description': '$planTitle Subscription',
                              'order_id': orderId,
                              'prefill': {
                                'name': nameController.text.trim(),
                                'contact': phoneController.text.trim(),
                                'email': emailController.text.trim(),
                              },
                              'theme': {
                                'color': '#${primaryColor.value.toRadixString(16).substring(2)}',
                              },
                            };

                            if (kIsWeb) {
                              razorpay_web.openRazorpayWeb(
                                options: options,
                                onSuccess: (paymentId, webOrderId, signature) async {
                                  try {
                                    final verifyRes = await ApiClient().dio.post('/payments/verify-subscription', data: {
                                      'razorpayOrderId': webOrderId,
                                      'razorpayPaymentId': paymentId,
                                      'razorpaySignature': signature,
                                    });
                                    if (verifyRes.data['success'] == true) {
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context).showSnackBar(
                                          SnackBar(
                                            content: Row(
                                              children: [
                                                const Icon(Icons.check_circle_rounded, color: Colors.white),
                                                const SizedBox(width: 12),
                                                const Expanded(child: Text('Subscription Activated Successfully!', style: TextStyle(fontWeight: FontWeight.bold))),
                                              ],
                                            ),
                                            backgroundColor: const Color(0xFF10B981),
                                            behavior: SnackBarBehavior.floating,
                                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                          ),
                                        );
                                      }
                                    } else {
                                      throw Exception('Payment verification failed');
                                    }
                                  } catch (e) {
                                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Verification Failed. Contact Support.'), backgroundColor: Colors.red));
                                  }
                                },
                                onFailure: (reason) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Payment cancelled or failed.'), backgroundColor: Colors.red));
                                  }
                                },
                              );
                            } else {
                              _razorpay!.open(options);
                            }

                          } catch (e) {
                            if (context.mounted) {
                              setModalState(() => isProcessing = false);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to initiate payment. Please try again.'), backgroundColor: Colors.red));
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                        ),
                        child: isProcessing 
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Proceed to Payment', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}

