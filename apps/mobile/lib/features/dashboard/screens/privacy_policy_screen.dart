import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Privacy Policy', style: TextStyle(color: Color(0xFF1E293B), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF1E293B)),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Patient Privacy & Data Protection',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: Color(0xFF1E293B)),
            ),
            const SizedBox(height: 6),
            const Text(
              'Mission100 Hospital • Last Updated: November 2026',
              style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 24),
            _buildSection(
              title: '1. Information We Collect',
              content: 'Mission100 Hospital collects necessary patient information to deliver healthcare services, including full name, phone number, email address, age, gender, home collection address, and medical consultation history. All medical data is treated with strict confidentiality.',
            ),
            _buildSection(
              title: '2. Health Data & Vitals Storage',
              content: 'Vitals and health logs (such as blood pressure, heart rate, steps, and water intake) are securely stored in encrypted databases to help you track your wellness and facilitate consultations with our healthcare providers.',
            ),
            _buildSection(
              title: '3. Data Security & Encryption',
              content: 'We implement industry-standard AES-256 and TLS/SSL encryption for data in transit and at rest. We never sell or license your personal or clinical health data to third-party advertisers.',
            ),
            _buildSection(
              title: '4. User Rights & Account Deletion',
              content: 'Patients retain full ownership of their health information. You can request complete deletion of your account and archived records at any time directly through the app settings or by writing to support@mission100hospital.com.',
            ),
            _buildSection(
              title: '5. Contact Privacy Officer',
              content: 'For questions regarding this policy or data protection, please reach out to our compliance officer at privacy@mission100hospital.com or visit Mission100 Hospital, New Delhi, India.',
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required String content}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
          const SizedBox(height: 8),
          Text(content, style: const TextStyle(fontSize: 13, height: 1.5, color: Color(0xFF475569))),
        ],
      ),
    );
  }
}
