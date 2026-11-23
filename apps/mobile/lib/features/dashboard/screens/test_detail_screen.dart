import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';

class TestDetailScreen extends StatefulWidget {
  final Map<String, dynamic>? package;
  final String? querySlug;

  const TestDetailScreen({super.key, this.package, this.querySlug});

  @override
  State<TestDetailScreen> createState() => _TestDetailScreenState();
}

class _TestDetailScreenState extends State<TestDetailScreen> {
  static final Map<String, Map<String, dynamic>> _masterPackages = {
    'heart_checkup': {
      'id': 'heart_checkup',
      'slug': 'heart-checkup-at-home',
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
    'full_body_checkup': {
      'id': 'full_body_checkup',
      'slug': 'full-body-checkup',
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
    'complete_health_checkup': {
      'id': 'complete_health_checkup',
      'slug': 'complete-health-checkup',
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
  };

  Map<String, dynamic> _resolvePackage() {
    final pkg = widget.package;
    if (pkg != null && pkg.isNotEmpty && pkg['title'] != null) {
      return pkg;
    }
    final rawKey = (widget.querySlug ?? pkg?['id'] ?? pkg?['slug'] ?? 'complete_health_checkup').toString().toLowerCase();
    if (rawKey.contains('heart') || rawKey == '3') {
      return _masterPackages['heart_checkup']!;
    } else if (rawKey.contains('body') || rawKey == '2') {
      return _masterPackages['full_body_checkup']!;
    } else {
      return _masterPackages['complete_health_checkup']!;
    }
  }
  // Master database of detailed panels matching website tests.json
  static final Map<String, List<Map<String, dynamic>>> _testPanelsDatabase = {
    'complete_health_checkup': [
      {
        'category': 'Lipid Profile Advanced',
        'count': 10,
        'icon': Icons.water_drop_outlined,
        'color': Color(0xFFE11D48),
        'items': [
          'Total Cholesterol',
          'HDL Cholesterol - Direct (Good Cholesterol)',
          'LDL Cholesterol - Direct (Bad Cholesterol)',
          'LDL / HDL Ratio',
          'Non-HDL Cholesterol',
          'TC / HDL Cholesterol Ratio',
          'Triglycerides',
          'VLDL Cholesterol',
          'HDL / LDL Ratio',
          'TRIG / HDL Ratio',
        ],
      },
      {
        'category': 'Liver Function Extended (LFT)',
        'count': 12,
        'icon': Icons.healing_outlined,
        'color': Color(0xFFD97706),
        'items': [
          'Alkaline Phosphatase (ALP)',
          'Bilirubin - Direct',
          'Bilirubin - Total',
          'Bilirubin - Indirect',
          'Gamma Glutamyl Transferase (GGT)',
          'Protein - Total',
          'Serum Albumin',
          'Serum Globulin',
          'SGOT / AST (Aspartate Aminotransferase)',
          'SGPT / ALT (Alanine Aminotransferase)',
          'Serum Albumin / Globulin Ratio',
          'SGOT / SGPT Ratio',
        ],
      },
      {
        'category': 'Kidney Function Advanced (KFT/RFT)',
        'count': 7,
        'icon': Icons.filter_alt_outlined,
        'color': Color(0xFF0284C7),
        'items': [
          'BUN / Creatinine Ratio',
          'Blood Urea Nitrogen (BUN)',
          'Calcium',
          'Serum Creatinine',
          'Uric Acid',
          'Urea (Calculated)',
          'Urea / Serum Creatinine Ratio',
        ],
      },
      {
        'category': 'Thyroid Advanced Panel',
        'count': 3,
        'icon': Icons.biotech_outlined,
        'color': Color(0xFF7C3AED),
        'items': [
          'Total Triiodothyronine (T3)',
          'Total Thyroxine (T4)',
          'Ultrasensitive TSH (UTSH)',
        ],
      },
      {
        'category': 'Cardiac Risk Markers',
        'count': 5,
        'icon': Icons.favorite_border_rounded,
        'color': Color(0xFFDC2626),
        'items': [
          'High Sensitivity C-Reactive Protein (hs-CRP)',
          'Lipoprotein (a) [Lp(a)]',
          'Apolipoprotein - A1 (Apo-A1)',
          'Apolipoprotein - B (Apo-B)',
          'ApoB / ApoA1 Ratio',
        ],
      },
      {
        'category': 'Diabetes Profile (Glycemic Control)',
        'count': 2,
        'icon': Icons.bloodtype_outlined,
        'color': Color(0xFF059669),
        'items': [
          'HbA1c (Glycosylated Hemoglobin - 3 Month Average)',
          'Average Blood Glucose (ABG / Estimated Avg Glucose)',
        ],
      },
      {
        'category': 'Vitamin Deficiencies Profile',
        'count': 2,
        'icon': Icons.wb_sunny_outlined,
        'color': Color(0xFFEA580C),
        'items': [
          'Vitamin B-12 (Cyanocobalamin)',
          '25-OH Vitamin D (Total)',
        ],
      },
      {
        'category': 'Cardiac ECG Evaluation',
        'count': 1,
        'icon': Icons.monitor_heart_outlined,
        'color': Color(0xFFE11D48),
        'items': [
          '12-Lead Portable ECG Test at Home (Detect Arrhythmia & Ischemia early)',
        ],
      },
      {
        'category': 'Complete Blood Count (CBC / Hemogram)',
        'count': 28,
        'icon': Icons.science_outlined,
        'color': Color(0xFF0D9488),
        'items': [
          'Hemoglobin',
          'Total Leucocytes Count (WBC)',
          'Platelet Count',
          'Total RBC Count',
          'Hematocrit (PCV)',
          'Mean Corpuscular Volume (MCV)',
          'Mean Corpuscular Hemoglobin (MCH)',
          'Mean Corp. Hemo. Conc (MCHC)',
          'Red Cell Distribution Width (RDW-CV)',
          'Red Cell Distribution Width - SD (RDW-SD)',
          'Neutrophils Percentage',
          'Lymphocytes Percentage',
          'Monocytes Percentage',
          'Eosinophils Percentage',
          'Basophils Percentage',
          'Neutrophils - Absolute Count',
          'Lymphocytes - Absolute Count',
          'Monocytes - Absolute Count',
          'Eosinophils - Absolute Count',
          'Basophils - Absolute Count',
          'Immature Granulocyte Percentage (IG%)',
          'Immature Granulocytes (IG)',
          'Nucleated Red Blood Cells',
          'Nucleated Red Blood Cells %',
          'Mean Platelet Volume (MPV)',
          'Plateletcrit (PCT)',
          'Platelet Distribution Width (PDW)',
          'Platelet to Large Cell Ratio (PLCR)',
        ],
      },
    ],
    'full_body_checkup': [
      {
        'category': 'Lipid Profile Advanced',
        'count': 10,
        'icon': Icons.water_drop_outlined,
        'color': Color(0xFFE11D48),
        'items': [
          'Total Cholesterol',
          'HDL Cholesterol - Direct',
          'LDL Cholesterol - Direct',
          'LDL / HDL Ratio',
          'Non-HDL Cholesterol',
          'TC / HDL Ratio',
          'Triglycerides',
          'VLDL Cholesterol',
          'HDL / LDL Ratio',
          'TRIG / HDL Ratio',
        ],
      },
      {
        'category': 'Liver Function Extended (LFT)',
        'count': 12,
        'icon': Icons.healing_outlined,
        'color': Color(0xFFD97706),
        'items': [
          'Alkaline Phosphatase (ALP)',
          'Bilirubin - Direct',
          'Bilirubin - Total',
          'Bilirubin - Indirect',
          'Gamma Glutamyl Transferase (GGT)',
          'Protein - Total',
          'Serum Albumin',
          'Serum Globulin',
          'SGOT (AST)',
          'SGPT (ALT)',
          'Serum Albumin / Globulin Ratio',
          'SGOT / SGPT Ratio',
        ],
      },
      {
        'category': 'Kidney Function Advanced (KFT/RFT)',
        'count': 7,
        'icon': Icons.filter_alt_outlined,
        'color': Color(0xFF0284C7),
        'items': [
          'BUN / Creatinine Ratio',
          'Blood Urea Nitrogen (BUN)',
          'Calcium',
          'Serum Creatinine',
          'Uric Acid',
          'Urea (Calculated)',
          'Urea / Serum Creatinine Ratio',
        ],
      },
      {
        'category': 'Thyroid Advanced Panel',
        'count': 3,
        'icon': Icons.biotech_outlined,
        'color': Color(0xFF7C3AED),
        'items': [
          'Total Triiodothyronine (T3)',
          'Total Thyroxine (T4)',
          'Ultrasensitive TSH (UTSH)',
        ],
      },
      {
        'category': 'Diabetes Screening',
        'count': 2,
        'icon': Icons.bloodtype_outlined,
        'color': Color(0xFF059669),
        'items': [
          'HbA1c (Glycosylated Hemoglobin)',
          'Average Blood Glucose (ABG)',
        ],
      },
      {
        'category': 'Cardiac Risk & Vitals at Home',
        'count': 4,
        'icon': Icons.monitor_heart_outlined,
        'color': Color(0xFFDC2626),
        'items': [
          '12-Lead Portable ECG Test at Home',
          'Blood Pressure Check & Pulse Variability',
          'Fasting Blood Sugar Test',
          'Pulse Rate Monitoring',
        ],
      },
      {
        'category': 'Complete Blood Count (CBC - 28 tests)',
        'count': 24,
        'icon': Icons.science_outlined,
        'color': Color(0xFF0D9488),
        'items': [
          'Hemoglobin',
          'Total Leucocytes Count (WBC)',
          'Platelet Count',
          'Total RBC Count',
          'Hematocrit (PCV)',
          'Mean Corpuscular Volume (MCV)',
          'Mean Corpuscular Hemoglobin (MCH)',
          'Mean Corp. Hemo. Conc (MCHC)',
          'Red Cell Distribution Width (RDW-CV)',
          'Neutrophils %',
          'Lymphocytes %',
          'Monocytes %',
          'Eosinophils %',
          'Basophils %',
          'Absolute Counts (Neutrophils, Lymphocytes, Monocytes, Eosinophils, Basophils)',
          'Plateletcrit & MPV',
        ],
      },
    ],
    'heart_checkup': [
      {
        'category': '12-Lead Portable ECG at Home',
        'count': 1,
        'icon': Icons.monitor_heart_rounded,
        'color': Color(0xFFE11D48),
        'items': [
          '12-Lead Portable Clinical ECG recording taken right at your doorstep with instant digital telemetry transfer.',
        ],
      },
      {
        'category': 'Blood Pressure Mapping',
        'count': 1,
        'icon': Icons.speed_rounded,
        'color': Color(0xFF0284C7),
        'items': [
          'Systolic & Diastolic BP assessment, Mean Arterial Pressure evaluation, and hypertension risk categorization.',
        ],
      },
      {
        'category': 'Fasting Blood Sugar Test',
        'count': 1,
        'icon': Icons.water_drop_rounded,
        'color': Color(0xFF059669),
        'items': [
          'Immediate glucometer fasting glucose screening to detect hidden glycemic dysregulation affecting cardiac tissue.',
        ],
      },
      {
        'category': 'Pulse Rate & Rhythm Variability',
        'count': 1,
        'icon': Icons.timeline_rounded,
        'color': Color(0xFF7C3AED),
        'items': [
          'Continuous pulse regularity, resting heart rate analysis, and early detection of atrial fibrillation or ectopic beats.',
        ],
      },
      {
        'category': 'Doctor Verified Risk Report',
        'count': 1,
        'icon': Icons.verified_user_rounded,
        'color': Color(0xFF10B981),
        'items': [
          'Comprehensive cardiac summary reviewed and verified by a Mission100 Senior Cardiologist / General Physician.',
        ],
      },
    ],
  };

  void _showBookingSheet(BuildContext context, Map<String, dynamic> pkg) {
    final nameController = TextEditingController();
    final phoneController = TextEditingController();
    final addressController = TextEditingController();
    final dateController = TextEditingController();
    final symptomsController = TextEditingController();
    final couponController = TextEditingController();
    String? appliedCoupon;
    int discountAmount = 0;
    String? couponMessage;
    bool isCouponValid = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        bool isBooking = false;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            final basePrice = (pkg['price'] as num?)?.toInt() ?? 0;
            final finalPrice = (basePrice - discountAmount).clamp(0, 999999);

            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
                top: 28,
                left: 20,
                right: 20,
              ),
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
                              Text(pkg['title'] ?? 'Health Package', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'Package Fee: ₹$finalPrice',
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                                  ),
                                  if (discountAmount > 0) ...[
                                    const SizedBox(width: 6),
                                    Text(
                                      '₹$basePrice',
                                      style: TextStyle(
                                        fontSize: 11,
                                        decoration: TextDecoration.lineThrough,
                                        color: Colors.grey.shade400,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                      decoration: BoxDecoration(color: const Color(0xFFDCFCE7), borderRadius: BorderRadius.circular(6)),
                                      child: const Text('10% OFF', style: TextStyle(color: Color(0xFF16A34A), fontSize: 10, fontWeight: FontWeight.w800)),
                                    ),
                                  ],
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Patient Name', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        hintText: 'Enter patient full name',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.person_outline, color: Color(0xFF10B981)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Phone Number', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        hintText: 'Enter contact phone number',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.phone_outlined, color: Color(0xFF10B981)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Collection Address', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: addressController,
                      decoration: InputDecoration(
                        hintText: 'Enter complete home address for visit',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.home_outlined, color: Color(0xFF10B981)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Preferred Date', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: dateController,
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now().add(const Duration(days: 1)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(const Duration(days: 90)),
                        );
                        if (picked != null) {
                          dateController.text = "${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}";
                        }
                      },
                      decoration: InputDecoration(
                        hintText: 'Select preferred collection date',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                        prefixIcon: const Icon(Icons.calendar_month_rounded, color: Color(0xFF10B981)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Symptoms or Special Notes (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
                    TextField(
                      controller: symptomsController,
                      maxLines: 2,
                      decoration: InputDecoration(
                        hintText: 'Any current medications or medical history?',
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Referral / Coupon Code (Optional)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Color(0xFF475569))),
                    const SizedBox(height: 6),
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
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: isBooking ? null : () async {
                          if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty || addressController.text.trim().isEmpty || dateController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please fill patient name, phone, address, and preferred date.')));
                            return;
                          }

                          setModalState(() => isBooking = true);
                          try {
                            final noteWithCoupon = appliedCoupon != null
                                ? '${symptomsController.text.trim()} [Coupon applied: $appliedCoupon (-₹$discountAmount)]'.trim()
                                : symptomsController.text.trim();

                            await api.post('/health/checkups', data: {
                              'focusArea': pkg['title'],
                              'packageId': pkg['id'],
                              'price': finalPrice,
                              'discount': discountAmount,
                              'couponCode': appliedCoupon,
                              'paymentStatus': 'PENDING',
                              'patientName': nameController.text.trim(),
                              'phone': phoneController.text.trim(),
                              'address': addressController.text.trim(),
                              'preferredDate': dateController.text.trim(),
                              'symptoms': noteWithCoupon,
                              'dob': 'Not specified',
                              'gender': 'Not specified',
                              'patientPhone': phoneController.text.trim(),
                              'patientAddress': addressController.text.trim(),
                            });

                            if (context.mounted) {
                              Navigator.pop(ctx);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text('✅ ${pkg['title']} booked successfully! Our phlebotomist will contact you.'),
                                  backgroundColor: const Color(0xFF10B981),
                                  behavior: SnackBarBehavior.floating,
                                ),
                              );
                            }
                          } catch (e) {
                            if (ctx.mounted) {
                              setModalState(() => isBooking = false);
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to book checkup. Please try again.'), backgroundColor: Colors.red));
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: isBooking
                            ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text('Confirm Booking • ₹$finalPrice', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 15)),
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

  @override
  Widget build(BuildContext context) {
    final pkg = _resolvePackage();
    final String id = pkg['id'] ?? 'complete_health_checkup';
    final String title = pkg['title'] ?? 'Health Package';
    final String subtitle = pkg['subtitle'] ?? '';
    final int price = (pkg['price'] as num?)?.toInt() ?? 999;
    final int originalPrice = (pkg['originalPrice'] as num?)?.toInt() ?? 1999;
    final int discountPct = originalPrice > price ? (((originalPrice - price) / originalPrice) * 100).round() : 50;
    final Color themeColor = pkg['color'] is Color ? pkg['color'] as Color : const Color(0xFF10B981);

    // Fasting and sample specifications
    final bool isHeartCheckup = id == 'heart_checkup';
    final String fastingRequirement = isHeartCheckup
        ? 'No specific fasting required. ECG and home vitals taken conveniently at your residence.'
        : '10-12 hours overnight fasting required before sample collection. Plain water is permitted.';
    final String sampleType = isHeartCheckup ? '12-Lead ECG & Vitals Screening' : 'Blood & Urine Samples';
    final String turnaroundTime = 'Within 24-48 Hours';

    // Panels for this package
    final panels = _testPanelsDatabase[id] ?? _testPanelsDatabase['complete_health_checkup']!;
    final int totalParameters = id == 'heart_checkup' ? 4 : (id == 'full_body_checkup' ? 62 : 69);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0F172A),
        title: const Text('Package Biomarkers & Details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Hero Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [themeColor.withOpacity(0.12), Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: themeColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$totalParameters PARAMETERS',
                          style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDC2626).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFDC2626).withOpacity(0.3)),
                        ),
                        child: Text(
                          '$discountPct% OFF',
                          style: const TextStyle(color: Color(0xFFDC2626), fontSize: 11, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), height: 1.2),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      subtitle,
                      style: TextStyle(fontSize: 13, color: Colors.grey.shade700, height: 1.4),
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        '₹$price',
                        style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: themeColor),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        '₹$originalPrice',
                        style: TextStyle(fontSize: 16, decoration: TextDecoration.lineThrough, color: Colors.grey.shade500),
                      ),
                      const SizedBox(width: 8),
                      const Text(
                        '(Inclusive of all taxes & home visit)',
                        style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Key Logistics Grid
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 3))],
                ),
                child: Column(
                  children: [
                    _buildSpecRow(
                      Icons.schedule_rounded,
                      'Turnaround Time',
                      turnaroundTime,
                      'Verified report delivered to your app and email.',
                      const Color(0xFF0284C7),
                    ),
                    const Divider(height: 20, color: Color(0xFFF1F5F9)),
                    _buildSpecRow(
                      Icons.science_rounded,
                      'Sample Type',
                      sampleType,
                      'Free home collection by sterile, certified technician.',
                      const Color(0xFF10B981),
                    ),
                    const Divider(height: 20, color: Color(0xFFF1F5F9)),
                    _buildSpecRow(
                      Icons.restaurant_rounded,
                      'Fasting Requirements',
                      isHeartCheckup ? 'No Fasting Needed' : '10-12 Hours Fasting',
                      fastingRequirement,
                      const Color(0xFFD97706),
                    ),
                  ],
                ),
              ),
            ),

            // Package Highlights & Trust Features
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.verified_rounded, color: Color(0xFF16A34A), size: 20),
                        SizedBox(width: 8),
                        Text('What is Included in This Package?', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14, color: Color(0xFF166534))),
                      ],
                    ),
                    const SizedBox(height: 10),
                    _buildFeatureBullet('Free Home Sample Collection by certified Phlebotomists'),
                    _buildFeatureBullet('Reports Verified by Senior Clinical Pathologist & Cardiologist'),
                    _buildFeatureBullet('Digital Smart Report with normal vs abnormal color coding'),
                    _buildFeatureBullet('Teleconsultation support for report interpretation and advice'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            // Test Panels Breakdown
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Biomarkers & Test Panels',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A)),
                  ),
                  Text(
                    '${panels.length} Clinical Profiles',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Panel Accordions
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: panels.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, i) {
                final panel = panels[i];
                final String category = panel['category'] as String;
                final int count = panel['count'] as int;
                final IconData icon = panel['icon'] as IconData;
                final Color color = panel['color'] as Color;
                final List<String> items = List<String>.from(panel['items'] as List);

                return Material(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Theme(
                    data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      leading: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(icon, color: color, size: 20),
                      ),
                      title: Text(
                        category,
                        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14, color: Color(0xFF1E293B)),
                      ),
                      subtitle: Text(
                        '$count ${count == 1 ? 'Parameter' : 'Parameters Included'}',
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 11, fontWeight: FontWeight.w600),
                      ),
                      childrenPadding: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
                      children: [
                        const Divider(height: 1, color: Color(0xFFF1F5F9)),
                        const SizedBox(height: 10),
                        ...items.map((item) => Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(Icons.check_circle_rounded, color: color, size: 16),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: const TextStyle(fontSize: 12.5, color: Color(0xFF475569), fontWeight: FontWeight.w500, height: 1.3),
                                ),
                              ),
                            ],
                          ),
                        )),
                      ],
                    ),
                  ),
                );
              },
            ),

            const SizedBox(height: 100), // spacing for sticky bottom bar
          ],
        ),
      ),
      bottomSheet: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
          border: const Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Total Package Price', style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
                    Row(
                      children: [
                        Text('₹$price', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: themeColor)),
                        const SizedBox(width: 8),
                        Text('₹$originalPrice', style: TextStyle(fontSize: 13, decoration: TextDecoration.lineThrough, color: Colors.grey.shade400)),
                      ],
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _showBookingSheet(context, pkg),
                style: ElevatedButton.styleFrom(
                  backgroundColor: themeColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.calendar_today_rounded, size: 16),
                    SizedBox(width: 8),
                    Text('Book Test Now', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpecRow(IconData icon, String title, String value, String desc, Color color) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8), height: 1.2)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_rounded, color: Color(0xFF16A34A), size: 16),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 12, color: Color(0xFF166534), fontWeight: FontWeight.w600))),
        ],
      ),
    );
  }
}
