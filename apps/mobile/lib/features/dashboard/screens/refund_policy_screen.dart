import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class RefundPolicyScreen extends StatelessWidget {
  const RefundPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Refund & Cancellation Policy',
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
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF059669),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF059669).withValues(alpha: 0.2),
                    blurRadius: 16,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Refund & Cancellation Policy',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Official terms governing cancellations, reschedules, and refunds for all bookings at Mission 100 Hospital.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.9),
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Last Updated: August 2026',
                      style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            _buildSection(
              title: '1. Overview',
              content:
                  'Mission 100 Hospital operates as a premier diagnostics, wellness coaching, and clinical care coordinator. Because of the immediate resources allocated, scheduling configurations, and healthcare technician dispatching, we maintain a strict refund and cancellation policy. By scheduling any service on our platform, you acknowledge and agree to these terms.',
            ),
            _buildSection(
              title: '2. Appointment Cancellation',
              content:
                  'Appointments booked with doctors, consultants, or therapists cannot be cancelled for a refund. Once a booking is confirmed, the slot is reserved, and the payment is non-refundable. In the case of a "no-show" (failing to attend your scheduled consult), the full fee is forfeited.',
            ),
            _buildSection(
              title: '3. Appointment Rescheduling',
              content:
                  'While refunds are not permitted, you may request to reschedule your consultation. Rescheduling requests must be submitted to our coordinates at least 24 hours prior to the scheduled slot and are subject strictly to the availability of the healthcare practitioner.',
            ),
            _buildSection(
              title: '4. Diagnostic Test Cancellation',
              content:
                  'Pathology and diagnostic health checkups (including the Heart Attack Prevention Test and Full Body Checkups) cannot be cancelled for a refund once booked. The booking amount remains final.',
            ),
            _buildSection(
              title: '5. Sample Collection Cancellation',
              content:
                  'Cancellations of home sample collection services do not qualify for any refund. If the diagnostic technician is already dispatched or has arrived at the collection address, the booking remains completely non-refundable and cannot be rescheduled.',
            ),
            _buildSection(
              title: '6. Membership Cancellation',
              content:
                  'Individual wellness memberships (Silver Care, Gold Care, Platinum Care, Pro Fitness Plan) and Corporate Wellness memberships are registered for a fixed duration. Memberships cannot be cancelled mid-term, and no refunds or pro-rated credits will be issued under any circumstances.',
            ),
            _buildSection(
              title: '7. Membership Refunds',
              content:
                  'All membership registration fees are strictly non-refundable. Benefits not utilized during the validity period will expire and cannot be redeemed for cash, discounts, or refunds.',
            ),

            // Highlighted Auto-Refund Box
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.payment_rounded, color: Color(0xFFB45309), size: 20),
                      SizedBox(width: 8),
                      Text(
                        '8. Failed Payments & Gateway Settlement',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF92400E)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'In the event that funds are deducted from your account but the booking fails to generate a confirmation order (due to network disruption, gateway failure, or checkout timeout), the transaction is tracked as failed. The payment gateway provider, Razorpay, automatically initiates a refund to your original payment source. This auto-refund settles within 3 to 5 working days depending on your bank.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF78350F), height: 1.5),
                  ),
                ],
              ),
            ),

            _buildSection(
              title: '9. Duplicate Payments',
              content:
                  'If a technical error causes a duplicate transaction for the same booking or package, please report both transaction details to our support desk immediately. Upon verification of the double charge, the duplicate payment will be processed for a manual refund.',
            ),
            _buildSection(
              title: '10. Cancellation by Mission100 / Provider',
              content:
                  'In highly exceptional cases where Mission 100 Hospital or our practitioner must cancel your appointment or diagnostic collection (due to medical emergencies, clinical closures, or equipment failure), we will coordinate with you to reschedule immediately. If rescheduling is not viable, a full refund will be processed.',
            ),

            // Processing Timeframe Card
            Container(
              margin: const EdgeInsets.only(bottom: 16),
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
                      Icon(Icons.history_rounded, color: Color(0xFF16A34A), size: 20),
                      SizedBox(width: 8),
                      Text(
                        '11. Refund Processing Timeframe',
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13, color: Color(0xFF166534)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'For any manual refunds approved under highly exceptional circumstances or duplicate transactions, the refund process will require verification. Approved refunds will be credited back to your original source account and take 7 to 10 business days to reflect in your bank statement.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF14532D), height: 1.5),
                  ),
                ],
              ),
            ),

            _buildSection(
              title: '12. Non-Refundable Services',
              content:
                  'All services listed on the Mission 100 platform, including pathology profiles, doctor consultations, Ayurveda packages, and digital health tools membership access fees, are strictly classified as non-refundable.',
            ),
            _buildSection(
              title: '13. How to Request a Refund Review',
              content:
                  'To query a payment or request a duplicate transaction review, send an email to info@mission100hospital.com with your full name, contact number, Razorpay Payment ID & Order ID, transaction date, and screenshot of the payment receipt.',
            ),
            _buildSection(
              title: '14. Payment Gateway',
              content:
                  'All refund transactions are processed through the official APIs of our payment gateway provider, Razorpay. No cash refunds will be issued under any circumstances.',
            ),
            _buildSection(
              title: '15. Policy Changes',
              content:
                  'Mission 100 Hospital reserves the right to modify this Refund and Cancellation Policy at any time without prior individual notice. Any updates will be published directly on this screen and on mission100hospital.com.',
            ),

            // Contact Desk Card
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '16. Billing Desk Coordinates',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  const Text('Mission 100 Hospital Billing Desk', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF334155))),
                  const SizedBox(height: 2),
                  const Text('Metroplex East Tower, Office No. 147, Laxmi Nagar, Delhi - 110092', style: TextStyle(fontSize: 12.5, color: Color(0xFF64748B))),
                  const SizedBox(height: 4),
                  const Text('Email: info@mission100hospital.com  •  Phone: +91 87964 71583', style: TextStyle(fontSize: 12.5, color: Color(0xFF059669), fontWeight: FontWeight.w600)),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: () => launchUrl(Uri.parse('mailto:info@mission100hospital.com?subject=Billing / Refund Query'), mode: LaunchMode.externalApplication),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF059669)),
                            foregroundColor: const Color(0xFF059669),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text('Email Billing Desk', style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: Color(0xFF059669),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            content,
            style: const TextStyle(
              fontSize: 13,
              color: Color(0xFF334155),
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}
