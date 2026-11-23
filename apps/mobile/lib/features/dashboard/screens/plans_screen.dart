import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../../core/network/api_client.dart';
import '../../auth/providers/auth_provider.dart';
import '../../consultations/screens/razorpay_native_stub.dart'
    if (dart.library.js) '../../consultations/screens/razorpay_web.dart' as razorpay_web;
import 'package:razorpay_flutter/razorpay_flutter.dart'
    if (dart.library.js) '../../consultations/screens/razorpay_stub.dart';

class PlansScreen extends ConsumerStatefulWidget {
  const PlansScreen({super.key});

  @override
  ConsumerState<PlansScreen> createState() => _PlansScreenState();
}

class _PlansScreenState extends ConsumerState<PlansScreen> {
  Razorpay? _razorpay;
  String? _pendingPlanOrderId;
  int? _expandedFaqIndex;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      _razorpay = Razorpay();
      _razorpay!.on(Razorpay.EVENT_PAYMENT_SUCCESS, _handlePaymentSuccess);
      _razorpay!.on(Razorpay.EVENT_PAYMENT_ERROR, _handlePaymentError);
      _razorpay!.on(Razorpay.EVENT_EXTERNAL_WALLET, _handleExternalWallet);
    }
  }

  @override
  void dispose() {
    _razorpay?.clear();
    super.dispose();
  }

  void _handlePaymentSuccess(PaymentSuccessResponse response) async {
    try {
      final res = await ApiClient().dio.post('/payments/verify-subscription', data: {
        'razorpayOrderId': response.orderId ?? _pendingPlanOrderId,
        'razorpayPaymentId': response.paymentId,
        'razorpaySignature': response.signature,
      });

      if (res.data['success'] == true && mounted) {
        _showSuccessDialog(
          title: 'Subscription Activated! 🎉',
          message: 'Your care plan is now active. You have full access to your consultations, health checkup, and priority care.',
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Payment verification failed. Please contact support.'), backgroundColor: Colors.red),
        );
      }
    }
  }

  void _handlePaymentError(PaymentFailureResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment failed: ${response.message ?? 'Cancelled by user'}'), backgroundColor: Colors.red),
      );
    }
  }

  void _handleExternalWallet(ExternalWalletResponse response) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Wallet selected: ${response.walletName}')),
      );
    }
  }

  void _showSuccessDialog({required String title, required String message}) {
    showDialog(
      context: context,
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
            Text(title, textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
            const SizedBox(height: 10),
            Text(message, textAlign: TextAlign.center, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4)),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.of(ctx).pop();
                  context.go('/dashboard');
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF059669),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                child: const Text('Go to Dashboard', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openSubscriptionModal({
    required String planTitle,
    required int priceNumeric,
    required Color primaryColor,
  }) {
    final user = ref.read(authProvider).user;
    final profile = user?['profile'] as Map<String, dynamic>?;
    final nameInit = '${profile?['firstName'] ?? ''} ${profile?['lastName'] ?? ''}'.trim();
    final nameController = TextEditingController(text: nameInit.isNotEmpty ? nameInit : '');
    final phoneController = TextEditingController(text: user?['phone'] ?? '');
    final emailController = TextEditingController(text: user?['email'] ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalCtx) {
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
                              Text(
                                priceNumeric == 0 ? 'Activate $planTitle' : 'Subscribe to $planTitle',
                                style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: primaryColor),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                priceNumeric == 0 ? 'Cost: Free Forever' : 'Amount: ₹$priceNumeric / year',
                                style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () => Navigator.pop(modalCtx),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text('Subscriber Details', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF334155))),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: 'Full Name',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: phoneController,
                      keyboardType: TextInputType.phone,
                      decoration: InputDecoration(
                        labelText: 'Phone Number (10 digits)',
                        prefixIcon: const Icon(Icons.phone_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: emailController,
                      keyboardType: TextInputType.emailAddress,
                      decoration: InputDecoration(
                        labelText: 'Email Address',
                        prefixIcon: const Icon(Icons.email_outlined),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14)),
                      ),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: ElevatedButton(
                        onPressed: isProcessing ? null : () async {
                          if (nameController.text.trim().isEmpty || phoneController.text.trim().isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please fill all required details.')),
                            );
                            return;
                          }

                          setModalState(() => isProcessing = true);

                          // Instant Activation for Free Employee Plan
                          if (priceNumeric == 0) {
                            try {
                              await ApiClient().dio.post('/payments/activate-free-plan', data: {
                                'planName': planTitle,
                              });
                            } catch (_) {
                              // Local fallback
                            }

                            if (mounted) {
                              if (modalCtx.mounted) Navigator.pop(modalCtx);
                              _showSuccessDialog(
                                title: 'Free Plan Activated! 🌟',
                                message: 'Welcome to the Mission100 Free Employee Plan. Your basic vital tracking and 1 included consultation are active!',
                              );
                            }
                            return;
                          }

                          // Paid Plans via Razorpay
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

                            if (mounted) {
                              if (modalCtx.mounted) Navigator.pop(modalCtx);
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
                                'color': '#${primaryColor.value.toRadixString(16).padLeft(8, '0').substring(2)}',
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
                                    if (verifyRes.data['success'] == true && context.mounted) {
                                      _showSuccessDialog(
                                        title: 'Subscription Activated! 🎉',
                                        message: 'Your payment was successful and $planTitle is now active on your profile.',
                                      );
                                    }
                                  } catch (e) {
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(content: Text('Verification Failed. Contact Support.'), backgroundColor: Colors.red),
                                      );
                                    }
                                  }
                                },
                                onFailure: (reason) {
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Payment cancelled or failed.'), backgroundColor: Colors.red),
                                    );
                                  }
                                },
                              );
                            } else {
                              _razorpay!.open(options);
                            }
                          } catch (e) {
                            if (context.mounted) {
                              setModalState(() => isProcessing = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Failed to initiate payment. Please try again.'), backgroundColor: Colors.red),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: primaryColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                        ),
                        child: isProcessing
                            ? const SizedBox(height: 22, width: 22, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : Text(
                                priceNumeric == 0 ? 'Activate Plan (Free)' : 'Proceed to Pay ₹$priceNumeric',
                                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold, color: Colors.white),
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Individual & Family Plans', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/memberships'),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF059669).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'PREVENTIVE HEALTH PLANS',
                      style: TextStyle(color: Color(0xFF059669), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Protect Your Health\nWithout Hospital Hassles',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.25, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Doctor consultations, full body checks, and home healthcare starting from ₹0 to ₹16/day.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Plan 1: Free Employee Plan (₹0)
            _buildPlanCard(
              title: 'Free Employee Plan',
              badge: 'FREE STARTER',
              price: '₹0',
              period: '/ lifetime',
              perDay: 'Completely Free',
              savings: 'Zero Cost, Maximum Impact',
              color: const Color(0xFF10B981),
              features: [
                'Monthly Office Health Checkups (12 Visits)',
                'Blood Pressure (BP) Monitoring regularly',
                'Blood Sugar tracking and monitoring',
                'Weight monitoring for a healthier you',
                'SpO2 (Oxygen Saturation) level checks',
                '1 general doctor teleconsultation included',
              ],
              buttonText: 'Activate Free Plan',
              priceNumeric: 0,
            ),

            const SizedBox(height: 20),

            // Plan 2: Silver Care (₹2,999/yr, was ₹8,000)
            _buildPlanCard(
              title: 'Silver Care',
              badge: 'PREVENTIVE CARE',
              price: '₹2,999',
              originalPrice: '₹8,000',
              period: '/ yr',
              perDay: 'Only ₹8 / day',
              savings: 'Save ₹5,001 Every Year',
              color: const Color(0xFF475569),
              features: [
                'Basic Silver Care Plan Coverage',
                '12 Online Doctor Consultations Per Year',
                'Full Body Health Checkup at Home',
                'Blood Sugar Test at Home',
                'Blood Pressure & Oxygen (SpO2) at Home',
                'Digital medical records vault storage',
              ],
              buttonText: 'Subscribe to Silver Care',
              priceNumeric: 2999,
            ),

            const SizedBox(height: 20),

            // Plan 3: Gold Longevity (₹4,999/yr, was ₹12,000)
            _buildPlanCard(
              title: 'Gold Longevity',
              badge: 'ADVANCED LONGEVITY',
              price: '₹4,999',
              originalPrice: '₹12,000',
              period: '/ yr',
              perDay: 'Only ₹14 / day',
              savings: 'Save ₹7,001 Every Year',
              color: const Color(0xFFD97706),
              features: [
                '12 Online Doctor Consultations Per Year',
                '2 Home Doctor Visits Per Year',
                'Full Body Health Checkup at Home',
                'Blood Sugar & Vitals at Home',
                'Priority Appointments Booking',
                'Dedicated Personal Health Coordinator',
                'Monthly Vitals Checkup at Home & Follow-up',
              ],
              buttonText: 'Get Gold Longevity',
              priceNumeric: 4999,
            ),

            const SizedBox(height: 20),

            // Plan 4: Diamond Platinum (₹9,999/yr, was ₹27,000)
            _buildPlanCard(
              title: 'Diamond Platinum',
              badge: 'MOST COMPREHENSIVE',
              price: '₹9,999',
              originalPrice: '₹27,000',
              period: '/ yr',
              perDay: 'Only ₹27 / day',
              savings: 'Save ₹17,001 Every Year',
              color: const Color(0xFF2563EB),
              isPopular: true,
              features: [
                'Everything in Gold Care Plan Included',
                '12 Online Doctor Consultations Per Year',
                '12 Home Doctor Visits Per Year',
                'Full Body Health Checkup at Home',
                'ECG Heart Checkup at Home',
                'Dietician Consultation at Home',
                'Fitness Consultations Per Year',
                'Priority Appointments Booking & Coordinator',
                '24x7 Emergency Medical Support',
              ],
              buttonText: 'Get Diamond Platinum',
              priceNumeric: 9999,
            ),

            const SizedBox(height: 20),

            // Plan 5: Pro Fitness Plan (₹19,999/yr, was ₹35,000)
            _buildPlanCard(
              title: 'Pro Fitness Plan',
              badge: 'ELITE ATHLETIC TIER',
              price: '₹19,999',
              originalPrice: '₹35,000',
              period: '/ yr',
              perDay: 'Only ₹55 / day',
              savings: 'Save ₹15,001 Every Year',
              color: const Color(0xFF059669),
              features: [
                'All Diamond Platinum benefits included',
                'Personal Clinical Fitness Trainer',
                'Sports Nutritionist consultations (4/Year)',
                'Bi-monthly VO2 Max / metabolic profiling',
                'Customized recovery & longevity protocol',
                'Personalized Fitness & Longevity Mapping',
                '24x7 Emergency Medical & Ambulance Support',
              ],
              buttonText: 'Get Pro Fitness Plan',
              priceNumeric: 19999,
            ),

            const SizedBox(height: 36),

            // Value comparison card
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Text('WHY CHOOSE A PLAN?', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.w800)),
                  ),
                  const SizedBox(height: 12),
                  const Text('Stop Paying Fragmented Bills', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w900)),
                  const SizedBox(height: 6),
                  const Text(
                    'Standalone doctor appointments and lab checks cost over ₹15,000/yr. Mission100 members bundle everything starting at ₹1,999.',
                    style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  _buildComparisonRow('Doctor Consultations (12x)', '₹6,000', 'INCLUDED'),
                  _buildComparisonRow('Full Body Blood Checkup', '₹3,500', 'INCLUDED'),
                  _buildComparisonRow('ECG Heart Checkup', '₹1,500', 'INCLUDED'),
                  _buildComparisonRow('Diet & Lifestyle Plan', '₹4,000', 'INCLUDED'),
                  const Divider(color: Color(0xFF334155), height: 24),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Estimated Savings', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w900, fontSize: 14)),
                      Text('Up to ₹12,000 / yr', style: TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w900, fontSize: 16)),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // FAQs
            const Text('Frequently Asked Questions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
            const SizedBox(height: 14),
            _buildFaqItem(
              0,
              'Can I buy this membership for my parents?',
              'Yes! You can purchase any individual or family tier explicitly for your parents. Our coordinator will record their details and assign home doorstep checkups directly to them.',
            ),
            _buildFaqItem(
              1,
              'How soon are doctor consultations active?',
              'Immediately. As soon as your plan is activated, your teleconsultation quota is credited to your account and you can book a doctor call or visit without wait times.',
            ),
            _buildFaqItem(
              2,
              'Are doorstep blood tests truly free with the plan?',
              'Yes. Silver Care, Gold Longevity, and Diamond Platinum include complete blood test packages with free doorstep sample collection.',
            ),
            _buildFaqItem(
              3,
              'What payment modes are accepted?',
              'We support UPI (GPay, PhonePe, Paytm), Net Banking, Debit/Credit Cards, and instant online activation powered securely by Razorpay.',
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required String badge,
    required String price,
    String? originalPrice,
    required String period,
    required String perDay,
    required String savings,
    required Color color,
    required List<String> features,
    required String buttonText,
    required int priceNumeric,
    bool isPopular = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: color.withOpacity(isPopular ? 0.6 : 0.2),
          width: isPopular ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isPopular ? 0.12 : 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Badge Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  badge,
                  style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.6),
                ),
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('MOST POPULAR', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w900)),
                  ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color)),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(price, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color)),
                    if (originalPrice != null && originalPrice.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Text(
                        originalPrice,
                        style: TextStyle(
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(width: 4),
                    Text(period, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(perDay, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: color)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(savings, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF10B981))),
                const SizedBox(height: 16),
                ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle_rounded, color: color, size: 16),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          f,
                          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                        ),
                      ),
                    ],
                  ),
                )),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () => _openSubscriptionModal(
                      planTitle: title,
                      priceNumeric: priceNumeric,
                      primaryColor: color,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: color,
                      elevation: 0,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    ),
                    child: Text(
                      buttonText,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildComparisonRow(String item, String regularPrice, String planBenefit) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(item, style: const TextStyle(color: Color(0xFFCBD5E1), fontSize: 12))),
          Text(regularPrice, style: const TextStyle(color: Color(0xFF64748B), decoration: TextDecoration.lineThrough, fontSize: 11)),
          const SizedBox(width: 12),
          Text(planBenefit, style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.w800, fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildFaqItem(int index, String q, String a) {
    final isExpanded = _expandedFaqIndex == index;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: InkWell(
        onTap: () {
          setState(() {
            _expandedFaqIndex = isExpanded ? null : index;
          });
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      q,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    color: Colors.grey.shade600,
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 8),
                Text(
                  a,
                  style: TextStyle(fontSize: 12, height: 1.4, color: Colors.grey.shade600),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
