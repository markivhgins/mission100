import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../core/network/api_client.dart';

class CheckupsScreen extends StatefulWidget {
  const CheckupsScreen({super.key});

  @override
  State<CheckupsScreen> createState() => _CheckupsScreenState();
}

class _CheckupsScreenState extends State<CheckupsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _isLoading = true;
  List<dynamic> _checkups = [];
  String? _error;

  final List<Map<String, dynamic>> _officialPackages = [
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

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _fetchCheckups();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _fetchCheckups() async {
    try {
      final res = await api.get('/health/checkups');
      if (res.data['success'] == true) {
        setState(() {
          _checkups = res.data['data'] ?? [];
          _isLoading = false;
        });
      } else {
        setState(() {
          _error = res.data['error'] ?? 'Failed to load checkups';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _error = 'Network error occurred. Please try again.';
        _isLoading = false;
      });
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toUpperCase()) {
      case 'PENDING':
        return const Color(0xFFF59E0B);
      case 'SAMPLE_COLLECTED':
        return const Color(0xFF0284C7);
      case 'REVIEWED':
      case 'COMPLETED':
        return const Color(0xFF10B981);
      case 'CANCELLED':
        return const Color(0xFFEF4444);
      default:
        return const Color(0xFF6B7280);
    }
  }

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
            final basePrice = pkg['price'] as int? ?? 0;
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
                              Text(pkg['title'], style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    'Package Price: ₹$finalPrice',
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
                        hintText: 'Enter home address for sample collection',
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
                        hintText: 'Any specific health concerns or fasting status?',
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
                              _fetchCheckups();
                              _tabController.animateTo(1);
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
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Checkups & Blood Tests', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF1E293B),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        bottom: TabBar(
          controller: _tabController,
          labelColor: const Color(0xFF10B981),
          unselectedLabelColor: const Color(0xFF64748B),
          indicatorColor: const Color(0xFF10B981),
          indicatorWeight: 3,
          labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
          tabs: const [
            Tab(text: 'Available Packages'),
            Tab(text: 'My Bookings'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // ── Tab 1: Available Packages ──
          ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: _officialPackages.length,
            separatorBuilder: (_, __) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final pkg = _officialPackages[index];
              final Color color = pkg['color'] as Color;
              final tests = pkg['tests'] as List<String>;

              return Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 12, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
                                child: Text(pkg['badge'] as String, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5)),
                              ),
                              Row(
                                children: [
                                  Text('₹${pkg['originalPrice']}', style: TextStyle(decoration: TextDecoration.lineThrough, color: Colors.grey.shade500, fontSize: 13)),
                                  const SizedBox(width: 8),
                                  Text('₹${pkg['price']}', style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.w900)),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(pkg['title'] as String, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                          const SizedBox(height: 4),
                          Text(pkg['subtitle'] as String, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.3)),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Package Inclusions:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                          const SizedBox(height: 8),
                          ...tests.map((t) => Padding(
                            padding: const EdgeInsets.only(bottom: 6),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_rounded, color: color, size: 16),
                                const SizedBox(width: 8),
                                Expanded(child: Text(t, style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500))),
                              ],
                            ),
                          )),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: () => context.push('/test_detail', extra: pkg),
                              icon: Icon(Icons.biotech_rounded, color: color, size: 18),
                              label: Text('Inspect Details & Biomarkers', style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 13)),
                              style: OutlinedButton.styleFrom(
                                side: BorderSide(color: color, width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          SizedBox(
                            width: double.infinity,
                            height: 46,
                            child: ElevatedButton(
                              onPressed: () => _showBookingSheet(context, pkg),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: color,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                elevation: 0,
                              ),
                              child: Text('Book Home Sample Collection • ₹${pkg['price']}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // ── Tab 2: My Booked Checkups ──
          _isLoading
              ? const Center(child: CircularProgressIndicator(color: Color(0xFF10B981)))
              : _error != null
                  ? Center(child: Text(_error!, style: const TextStyle(color: Colors.red)))
                  : _checkups.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.monitor_heart_outlined, size: 64, color: Colors.grey.shade300),
                              const SizedBox(height: 16),
                              const Text('No checkups booked yet', style: TextStyle(color: Colors.grey, fontSize: 16)),
                              const SizedBox(height: 12),
                              ElevatedButton(
                                onPressed: () => _tabController.animateTo(0),
                                style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF10B981)),
                                child: const Text('Browse Packages', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                              ),
                            ],
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _fetchCheckups,
                          color: const Color(0xFF10B981),
                          child: ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _checkups.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 14),
                            itemBuilder: (context, index) {
                              final checkup = _checkups[index];
                              final status = checkup['status'] ?? 'PENDING';
                              final price = checkup['price'];

                              return Container(
                                padding: const EdgeInsets.all(18),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  boxShadow: const [BoxShadow(color: Color(0x05000000), blurRadius: 10, offset: Offset(0, 4))],
                                  border: Border.all(color: const Color(0xFFF1F5F9)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            checkup['focusArea'] ?? 'Health Checkup',
                                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: _getStatusColor(status).withOpacity(0.12),
                                            borderRadius: BorderRadius.circular(10),
                                          ),
                                          child: Text(
                                            status,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w800,
                                              color: _getStatusColor(status),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1, color: Color(0xFFF1F5F9))),
                                    _buildDetailRow(Icons.calendar_today_outlined, 'Preferred Date', checkup['preferredDate'] ?? 'N/A'),
                                    const SizedBox(height: 6),
                                    _buildDetailRow(Icons.person_outline, 'Patient Name', checkup['patientName'] ?? 'N/A'),
                                    const SizedBox(height: 6),
                                    _buildDetailRow(Icons.phone_outlined, 'Phone Number', checkup['phone'] ?? checkup['patientPhone'] ?? 'N/A'),
                                    const SizedBox(height: 6),
                                    _buildDetailRow(Icons.home_outlined, 'Address', checkup['address'] ?? checkup['patientAddress'] ?? 'N/A'),
                                    if (price != null && price > 0) ...[
                                      const SizedBox(height: 6),
                                      _buildDetailRow(Icons.payments_outlined, 'Package Fee', '₹$price (${checkup['paymentStatus'] ?? 'PENDING'})'),
                                    ],
                                    if (checkup['symptoms'] != null && checkup['symptoms'].toString().isNotEmpty) ...[
                                      const SizedBox(height: 10),
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFF8FAFC),
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        child: Row(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            const Icon(Icons.note_alt_outlined, size: 14, color: Color(0xFF64748B)),
                                            const SizedBox(width: 8),
                                            Expanded(
                                              child: Text(
                                                checkup['symptoms'],
                                                style: const TextStyle(fontSize: 12, color: Color(0xFF475569)),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 15, color: const Color(0xFF94A3B8)),
        const SizedBox(width: 8),
        Text('$label: ', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)))),
      ],
    );
  }
}
