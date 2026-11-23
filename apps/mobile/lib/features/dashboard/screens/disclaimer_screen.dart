import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text(
          'Medical Disclaimer',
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
            // Header Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [
                  BoxShadow(color: Color(0x14000000), blurRadius: 16, offset: Offset(0, 6)),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Legal & Medical Disclaimer',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Important legal and medical disclosures regarding the website, diagnostic recommendations, and telemedicine services of Mission 100 Hospital.',
                    style: TextStyle(fontSize: 13, color: Colors.white.withValues(alpha: 0.9), height: 1.45),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Critical Healthcare Notice (Warning Amber Callout)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.warning_amber_rounded, color: Color(0xFFB45309), size: 22),
                      SizedBox(width: 8),
                      Text(
                        'CRITICAL HEALTHCARE NOTICE',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: Color(0xFF92400E)),
                      ),
                    ],
                  ),
                  SizedBox(height: 10),
                  Text(
                    'All diagnostic recommendations, online estimators, article contents, and scheduler utilities on this mobile application are designed for educational and informational purposes only. They must NOT be treated as a substitute for direct in-person clinical consultation, physical examination, or professional diagnosis by a licensed physician.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF78350F), height: 1.5, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Acute Emergency Warning (Red Callout)
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFECACA)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.emergency_rounded, color: Color(0xFFDC2626), size: 22),
                      SizedBox(width: 8),
                      Text(
                        '5. MEDICAL EMERGENCIES WARNING',
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800, letterSpacing: 0.5, color: Color(0xFF991B1B)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Our digital booking and telemedicine platform is NOT equipped to handle acute life-threatening emergencies. In the event of acute chest pain, sudden breathlessness, stroke symptoms, loss of consciousness, or severe trauma, please seek immediate emergency care by proceeding to the nearest hospital casualty ward or dialing emergency ambulance services immediately.',
                    style: TextStyle(fontSize: 12.5, color: Color(0xFF7F1D1D), height: 1.5),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => launchUrl(Uri.parse('tel:112'), mode: LaunchMode.externalApplication),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFDC2626),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        icon: const Icon(Icons.call_rounded, size: 16),
                        label: const Text('Dial National Emergency (112)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            _buildSection(
              title: '1. General Information',
              content:
                  'The content published on our mobile app and website, including text, graphics, and descriptions of wellness plans, is provided solely for general informational and service scheduling purposes. Mission 100 Hospital does not warrant the clinical completeness or absolute scientific accuracy of these educational materials.',
            ),
            _buildSection(
              title: '2. No Substitute for Medical Advice',
              content:
                  'You must not rely on the information on this application as an alternative to medical advice from your physician or other professional healthcare providers. If you think you may be suffering from any medical condition, seek immediate clinical attention. Never delay or disregard seeking medical advice because of information read in this app.',
            ),
            _buildSection(
              title: '3. Healthcare Professionals & Teleconsultation',
              content:
                  'Consultations booked through this portal connect you with independent doctors, wellness coaches, or therapists. While we verify licensing credentials and medical council registrations, Mission 100 Hospital does not formulate, dictate, or bear responsibility for specific prescriptions, clinical treatments, or advice formulated during your actual consultations.',
            ),
            _buildSection(
              title: '4. Diagnostic Information & Lab Tests',
              content:
                  'Pathology profiles (including full body and cardiovascular checkups) serve as support tools for physical diagnosis. Lab results must always be interpreted by a qualified medical professional in coordination with your physical clinical presentation and health history. Do not change your medical routine or start self-medicating based on test results without consulting your doctor.',
            ),
            _buildSection(
              title: '6. No Guarantee of Medical Outcomes',
              content:
                  'Prevention science and longevity modeling are long-term personal processes. Mission 100 Hospital does not make any promises, claims, or guarantees regarding specific health outcomes, disease reversal, or longevity extension resulting from utilizing our platform, diagnostic tests, or membership plans.',
            ),
            _buildSection(
              title: '7. Availability of Services',
              content:
                  'All appointments, consultation formats, pathology packages, and pricing details published on the app are subject to availability. We reserve the right to modify, cancel, or change practitioner line-ups or home collection coverages without prior notice.',
            ),
            _buildSection(
              title: '8. Third-Party Services & Payment Gateways',
              content:
                  'We integrate with payment gateways (Razorpay) and third-party logistics or lab collection partners. We do not control or take responsibility for software downtime, gateway timeouts, or external operational delays caused by these third-party integrations.',
            ),
            _buildSection(
              title: '9. Accuracy of Information',
              content:
                  'We make reasonable efforts to maintain the accuracy of healthcare terms, plan prices, and schedule slots. However, the app content is provided "as is" without warranty of any kind, either express or implied, including but not limited to correctness, reliability, or availability.',
            ),
            _buildSection(
              title: '10. Contact Details',
              content:
                  'Mission 100 Hospital Support Desk\nMetroplex East Tower, Office No. 147, Laxmi Nagar, Delhi - 110092\nEmail: info@mission100hospital.com  •  Phone: +91 87964 71583',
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
              color: Color(0xFF0F172A),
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
