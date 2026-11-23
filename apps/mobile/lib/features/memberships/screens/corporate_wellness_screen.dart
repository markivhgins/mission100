import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

class CorporateWellnessScreen extends StatelessWidget {
  const CorporateWellnessScreen({super.key});

  Future<void> _openWhatsAppCoordinator(BuildContext context) async {
    const phone = '918796471583';
    const message = 'Hello Mission100 Corporate Team, I would like to inquire about Corporate Wellness & Employee Health plans for our organization.';
    final uri = Uri.parse('https://wa.me/$phone?text=${Uri.encodeComponent(message)}');
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
        await launchUrl(uri);
      }
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open WhatsApp. Reach out at +91 87964 71583.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text('Corporate Wellness', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: isDark ? const Color(0xFF0F172A) : Colors.white,
        foregroundColor: isDark ? Colors.white : const Color(0xFF0F172A),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).canPop() ? Navigator.of(context).pop() : context.go('/memberships'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.support_agent_rounded, color: Color(0xFF4F46E5)),
            tooltip: 'Contact Coordinator',
            onPressed: () => _openWhatsAppCoordinator(context),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Colors.grey.shade200)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('CUSTOM PACKAGES', style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Color(0xFF4F46E5), letterSpacing: 0.6)),
                    const SizedBox(height: 2),
                    Text('From ₹0 / employee', style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: Colors.grey.shade900)),
                  ],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => context.push('/corporate_inquiry'),
                icon: const Icon(Icons.mail_outline_rounded, size: 18, color: Colors.white),
                label: const Text('Request Proposal', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.white)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Hero Header
            Container(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                    decoration: BoxDecoration(
                      color: const Color(0xFF4F46E5).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.workspace_premium_rounded, color: Color(0xFF4F46E5), size: 16),
                        SizedBox(width: 6),
                        Text(
                          'ENTERPRISE HEALTH SOLUTIONS',
                          style: TextStyle(color: Color(0xFF4F46E5), fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.6),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Empower Your Workforce\nWith Proactive Health',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w900, height: 1.25, color: Color(0xFF0F172A)),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Prevent chronic conditions, reduce sick absenteeism, and build a high-energy workplace culture with comprehensive onsite diagnostics and 24/7 doctor access.',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.45),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Clinical Overview Banner
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF1E1B4B), Color(0xFF312E81)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF4F46E5).withOpacity(0.2),
                    blurRadius: 20,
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
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.analytics_rounded, color: Color(0xFF818CF8), size: 22),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('CLINICAL OVERVIEW', style: TextStyle(color: Color(0xFFA5B4FC), fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.8)),
                            Text('Preventive Healthcare ROI', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w900)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Preventable chronic diseases (Hypertension, Diabetes, Cardiac anomalies, Sedentary ergonomics) cause over 65% of workforce sick leaves. Mission100 brings the clinic to your office, identifying health risks 18 months before acute hospitalizations.',
                    style: TextStyle(color: Color(0xFFE0E7FF), fontSize: 12.5, height: 1.45),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildMetricTile('32%', 'Absenteeism Drop'),
                      Container(width: 1, height: 32, color: Colors.white24),
                      _buildMetricTile('4.2x', 'Healthcare ROI'),
                      Container(width: 1, height: 32, color: Colors.white24),
                      _buildMetricTile('98%', 'Employee Satisfaction'),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // 3 Corporate Wellness Tiers
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Corporate Wellness Tiers',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Select an employee wellness package calibrated for team scale and clinical depth.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),

            // Tier 1: Free Starter (₹0/employee)
            _buildCorporateTierCard(
              context: context,
              tierName: 'Free Wellness Starter',
              badge: 'STARTUP TIER',
              price: '₹0',
              period: '/ employee',
              color: const Color(0xFF059669),
              subtitle: 'Essential wellness tools and resources for early-stage startups.',
              features: [
                'Annual online health risk assessment (HRA) for all staff',
                'Monthly Office Health Checkups (12 onsite visits/year)',
                'Blood Pressure (BP) & Blood Sugar monitoring',
                'SpO2 and body weight regular tracking logs',
                'Digital Health Record storage for all staff',
                'Doctor referral and priority appointment line',
                'Quarterly corporate health education webinar',
              ],
              buttonText: 'Book Free Starter Plan',
              planSlug: 'Free Starter',
            ),

            const SizedBox(height: 20),

            // Tier 2: Silver Corporate (₹999/employee/yr)
            _buildCorporateTierCard(
              context: context,
              tierName: 'Silver Corporate Care',
              badge: 'BEST VALUE',
              price: '₹999',
              period: '/ employee / yr',
              color: const Color(0xFF4F46E5),
              subtitle: 'Standard diagnostics & home screenings for growing companies.',
              features: [
                '1 Full Body Blood Checkup (Once a year, doorstep or office)',
                'Annual onsite ECG & diagnostic screening camp at office',
                'Monthly Office Health Checkups (12 visits per year)',
                'Dedicated doctor video consultation line for staff',
                'Digital records & employee vitals trend dashboard',
                'Special discounts on additional tests & medicines',
                'Family healthcare discounts for employee dependents',
              ],
              buttonText: 'Request Silver Corporate',
              planSlug: 'Silver Corporate',
            ),

            const SizedBox(height: 20),

            // Tier 3: Gold Corporate (₹1,999/employee/yr)
            _buildCorporateTierCard(
              context: context,
              tierName: 'Gold Corporate Care',
              badge: 'MOST PREMIUM',
              price: '₹1,999',
              period: '/ employee / yr',
              color: const Color(0xFFD97706),
              isPopular: true,
              subtitle: 'Comprehensive onsite executive health checkup, mental health counseling & 24/7 concierge.',
              features: [
                '1 Comprehensive Heart Checkup (ECG) per employee',
                '1 Comprehensive Executive Blood Panel (60+ biomarkers)',
                'Monthly onsite office health checkups with doctor & nurse',
                'Mental health counseling & workplace stress management',
                'Occupational ergonomic posture & fitness sessions',
                'Personalized diet & nutrition planning consultations',
                'Corporate Health Dashboard for HR (HIPAA/DISHA compliant)',
                '24/7 dedicated employee emergency medical concierge',
                'Doorstep sample collection for employees & families',
              ],
              buttonText: 'Request Gold Corporate',
              planSlug: 'Gold Corporate',
            ),

            const SizedBox(height: 36),

            // Corporate Features Grid
            Row(
              children: [
                Container(
                  width: 4,
                  height: 20,
                  decoration: BoxDecoration(
                    color: const Color(0xFF4F46E5),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 10),
                const Text(
                  'Enterprise Infrastructure',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Designed for strict organizational compliance, data privacy, and administrative ease.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),

            // Grid
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 14,
              mainAxisSpacing: 14,
              childAspectRatio: 1.05,
              children: [
                _buildEnterpriseFeature(
                  icon: Icons.local_hospital_rounded,
                  iconColor: const Color(0xFFEF4444),
                  title: 'Onsite Diagnostics Camp',
                  desc: 'Full-fledged medical team, ECG machines, and certified phlebotomists brought to your campus.',
                ),
                _buildEnterpriseFeature(
                  icon: Icons.dashboard_customize_rounded,
                  iconColor: const Color(0xFF4F46E5),
                  title: 'Executive Dashboard',
                  desc: 'Aggregate analytics, workforce risk profiling, and lifestyle trends without violating privacy.',
                ),
                _buildEnterpriseFeature(
                  icon: Icons.security_rounded,
                  iconColor: const Color(0xFF059669),
                  title: 'HIPAA & DISHA Compliant',
                  desc: 'Strict end-to-end data encryption. Personal medical records remain private to the employee.',
                ),
                _buildEnterpriseFeature(
                  icon: Icons.receipt_long_rounded,
                  iconColor: const Color(0xFFD97706),
                  title: 'Section 80D Tax Benefits',
                  desc: 'Corporate preventive checkup expenses qualify for business expense deductions & tax credits.',
                ),
              ],
            ),

            const SizedBox(height: 32),

            // Direct Contact Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 14,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFF10B981).withOpacity(0.12),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.support_agent_rounded, color: Color(0xFF10B981), size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Speak with Corporate Coordinator', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
                            Text('+91 87964 71583 · 24/7 Dedicated Line', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Have customized headcount requirements or multi-city office campuses? Our senior coordinator will design an on-demand deployment plan.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF475569), height: 1.4),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openWhatsAppCoordinator(context),
                          icon: const Icon(Icons.chat_bubble_outline_rounded, size: 16, color: Color(0xFF059669)),
                          label: const Text('WhatsApp Us', style: TextStyle(color: Color(0xFF059669), fontWeight: FontWeight.bold, fontSize: 13)),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF059669)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => context.push('/corporate_inquiry'),
                          icon: const Icon(Icons.edit_note_rounded, size: 18, color: Colors.white),
                          label: const Text('Inquiry Form', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4F46E5),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 36),
          ],
        ),
      ),
    );
  }

  Widget _buildMetricTile(String val, String label) {
    return Column(
      children: [
        Text(val, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.w900)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: Color(0xFFC7D2FE), fontSize: 10.5, fontWeight: FontWeight.bold)),
      ],
    );
  }

  Widget _buildCorporateTierCard({
    required BuildContext context,
    required String tierName,
    required String badge,
    required String price,
    required String period,
    required Color color,
    required String subtitle,
    required List<String> features,
    required String buttonText,
    required String planSlug,
    bool isPopular = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: color.withOpacity(isPopular ? 0.7 : 0.2),
          width: isPopular ? 2 : 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(isPopular ? 0.14 : 0.04),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Banner
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(badge, style: TextStyle(color: color, fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.6)),
                if (isPopular)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(10)),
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
                Text(tierName, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w900, color: color)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(fontSize: 12, color: Colors.grey.shade600, height: 1.35)),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(price, style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: color)),
                    const SizedBox(width: 4),
                    Text(period, style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey.shade500)),
                  ],
                ),
                const SizedBox(height: 16),
                ...features.map((f) => Padding(
                  padding: const EdgeInsets.only(bottom: 7),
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
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      context.push(
                        '/corporate_inquiry?plan=${Uri.encodeComponent(planSlug)}',
                      );
                    },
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

  Widget _buildEnterpriseFeature({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String desc,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A)),
          ),
          const SizedBox(height: 4),
          Text(
            desc,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 10.5, height: 1.3, color: Colors.grey.shade600),
          ),
        ],
      ),
    );
  }
}
