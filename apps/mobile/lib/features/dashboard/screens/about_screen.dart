import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _makePhoneCall(String phoneNumber) async {
    final uri = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _downloadBrochure() async {
    final uri = Uri.parse('https://mission100hospital.com/assets/mission100-brochure.pdf');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0F172A),
        title: const Text('About Mission100 Hospital', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Hero Section ──
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF064E3B), Color(0xFF065F46), Color(0xFF047857)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.18),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.stars_rounded, color: Color(0xFFFDE047), size: 16),
                        SizedBox(width: 6),
                        Text(
                          'PREVENTIVE LONGEVITY MEDICINE',
                          style: TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Live 100 Years,\nLive 100% Better',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 32,
                      fontWeight: FontWeight.w900,
                      height: 1.15,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Mission100 is dedicated to shifting healthcare from reactive disease treatment to proactive, personalized longevity science.',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.85),
                      fontSize: 14,
                      height: 1.5,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ],
              ),
            ),

            // ── Mission & Vision Statement ──
            Padding(
              padding: const EdgeInsets.all(20),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 14, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Redefining Healthcare', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    const SizedBox(height: 10),
                    const Text(
                      'At Mission100 Hospital, our mission is to empower every individual to live 100 vibrant, healthy, disease-free years. We blend ancient Ayurvedic holistic wisdom with cutting-edge Western longevity science, continuous vital telemetry, and early diagnostic screening.',
                      style: TextStyle(fontSize: 13.5, color: Color(0xFF475569), height: 1.6),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFF1F5F9)),
                    const SizedBox(height: 16),
                    _buildVisionPoint('🎯', 'Preventive Paradigm', 'Catch health aberrations decades before they materialize into symptoms.'),
                    const SizedBox(height: 12),
                    _buildVisionPoint('🔬', 'Precision Diagnostics', '69+ biomarker surveillance, 12-lead portable ECG, and advanced telemetry.'),
                    const SizedBox(height: 12),
                    _buildVisionPoint('🌿', 'Hybrid Longevity Care', 'Harmonizing Ayurvedic lifestyle medicine with clinical modern pharmacology.'),
                  ],
                ),
              ),
            ),

            // ── Four Core Clinical Pillars ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Four Core Clinical Pillars', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                  const SizedBox(height: 12),
                  GridView.count(
                    crossAxisCount: 2,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.95,
                    children: [
                      _buildPillarCard(
                        '❤️',
                        'Heart Attack Prevention',
                        '98% Cardiac Score',
                        'Early arrhythmia detection and plaque vulnerability mapping.',
                        const Color(0xFFDC2626),
                      ),
                      _buildPillarCard(
                        '🧠',
                        'Mental Health & Stress',
                        '92% Resilience',
                        'Cortisol regulation, sleep architecture restoration & mindfulness.',
                        const Color(0xFF7C3AED),
                      ),
                      _buildPillarCard(
                        '🦴',
                        'Body & Bone Strength',
                        '+1.2 T-Score',
                        'Osteoporosis defense, joint preservation & mobility maintenance.',
                        const Color(0xFF0284C7),
                      ),
                      _buildPillarCard(
                        '⏳',
                        'Anti-Aging Science',
                        '-5.2Y Bio-Age',
                        'Biological age scoring, telomere care & mitochondrial energy.',
                        const Color(0xFF059669),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // ── Advisory Board & Clinical Leadership ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.workspace_premium_rounded, color: Color(0xFF059669), size: 24),
                        SizedBox(width: 10),
                        Text('Clinical Leadership', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Our multidisciplinary advisory council brings together senior cardiologists, critical care specialists, pharmacologists, clinical dietitians, and fitness coaches from top medical institutions.',
                      style: TextStyle(fontSize: 13, color: Color(0xFF475569), height: 1.5),
                    ),
                    const SizedBox(height: 16),
                    _buildDoctorPill('Dr. Souvik Mahapatra', 'MBBS, MD', 'General Physician & Longevity Specialist'),
                    const SizedBox(height: 8),
                    _buildDoctorPill('Dr. Ritwika Saha', 'MBBS, MD (Pharmacology)', 'Emergency, Critical Care & Clinical Pharmacology'),
                    const SizedBox(height: 8),
                    _buildDoctorPill('Dr. Ujjwal Kumar', 'BHMS', 'Homeopathic Medicine & Holistic Care'),
                    const SizedBox(height: 8),
                    _buildDoctorPill('Ayushi Gangwar & Shikha Sharma', 'M.Sc Nutrition', 'Clinical Dietetics & Metabolic Planning'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // ── Hospital Contact, Location & Trust ──
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.local_hospital_rounded, color: Color(0xFF16A34A), size: 22),
                        SizedBox(width: 8),
                        Text('Hospital & Contact Details', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: Color(0xFF166534))),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildContactItem(
                      Icons.location_on_rounded,
                      'Hospital Location',
                      'Mission100 Hospital, Barasat, Kolkata, West Bengal\n(HQ: Metroplex East Tower, Laxmi Nagar, New Delhi 110092)',
                      null,
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      Icons.phone_in_talk_rounded,
                      'Helpline & Appointments',
                      '+91 87964 71583',
                      () => _makePhoneCall('+918796471583'),
                    ),
                    const SizedBox(height: 12),
                    _buildContactItem(
                      Icons.email_rounded,
                      'Email Support',
                      'appmission100hospital@gmail.com\ninfo@mission100hospital.com',
                      () => _sendEmail('appmission100hospital@gmail.com'),
                    ),
                    const SizedBox(height: 16),
                    const Divider(height: 1, color: Color(0xFFBBF7D0)),
                    const SizedBox(height: 12),
                    const Row(
                      children: [
                        Icon(Icons.shield_rounded, color: Color(0xFF16A34A), size: 16),
                        SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Verified Healthcare Provider • Digital Health Registry Compliant',
                            style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF15803D)),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Official Hospital Brochure Download Card
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF0F172A), Color(0xFF1E293B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 16, offset: Offset(0, 4))],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFF10B981).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: const Icon(Icons.picture_as_pdf_rounded, color: Color(0xFF10B981), size: 30),
                    ),
                    const SizedBox(width: 14),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Hospital Brochure', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 15)),
                          SizedBox(height: 4),
                          Text('Download complete PDF on clinical philosophy & longevity tiers.', style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11, height: 1.3)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: _downloadBrochure,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF10B981),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      ),
                      child: const Text('Download', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildVisionPoint(String icon, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(icon, style: const TextStyle(fontSize: 20)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPillarCard(String icon, String title, String score, String desc, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: const [BoxShadow(color: Color(0x04000000), blurRadius: 8, offset: Offset(0, 2))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(icon, style: const TextStyle(fontSize: 22)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(6)),
                child: Text(score, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: Color(0xFF0F172A))),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              desc,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 11, color: Colors.grey.shade600, height: 1.3),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoctorPill(String name, String degree, String role) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.verified_user_rounded, color: Color(0xFF059669), size: 16),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('$name ($degree)', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 12.5, color: Color(0xFF1E293B))),
                Text(role, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactItem(IconData icon, String title, String content, VoidCallback? onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, color: const Color(0xFF16A34A), size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, color: Color(0xFF166534), fontWeight: FontWeight.bold)),
                  const SizedBox(height: 2),
                  Text(
                    content,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: onTap != null ? const Color(0xFF047857) : const Color(0xFF1E293B),
                      decoration: onTap != null ? TextDecoration.underline : TextDecoration.none,
                      height: 1.3,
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
}
