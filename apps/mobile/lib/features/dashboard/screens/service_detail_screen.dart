import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ServiceDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? service;
  final String? querySlug;

  const ServiceDetailScreen({super.key, this.service, this.querySlug});

  static const Map<String, String> _slugToServiceTitle = {
    'heart-attack-prevention': 'Cardiac Wellness',
    'anti-aging-science': 'Lifestyle Longevity',
    'body-preservation': 'Early Detection',
    'bone-strength': 'Rehabilitation & Bone Strength',
    'metabolic-sugar-control': 'Metabolic & Sugar Control',
    'vitamins': 'Vitamins & Cellular Defense',
    'happiness-emotional-vitality': 'Happiness, Emotional Vitality & Mental Health',
    'mental-health-stress': 'Happiness, Emotional Vitality & Mental Health',
    'longevity-modeling': 'Longevity Modeling',
    'behavioral-analysis': 'Behavioral Analysis',
    'vital-monitoring': 'Vital Monitoring',
    'yoga-ayurveda': 'Cellular Nutrition, Yoga & Ayurveda',
    'cellular-nutrition': 'Cellular Nutrition, Yoga & Ayurveda',
  };

  // Master details database for all 11 clinical services
  static final Map<String, Map<String, dynamic>> _serviceDetails = {
    'Cardiac Wellness': {
      'tagline': 'Stop Heart Attacks Before They Happen with Advanced Telemetry',
      'icon': '❤️',
      'accentColor': const Color(0xFFDC2626),
      'overview':
          'Cardiac Wellness at Mission100 represents a revolutionary shift from emergency intervention to proactive cardiac protection. Through 12-lead portable ECG monitoring, atherogenic index screening, and high-sensitivity inflammation biomarkers, we identify micro-ischemic changes and plaque vulnerability years before symptoms appear.',
      'benefits': [
        'Early identification of silent ischemic events & arrhythmia patterns',
        'Continuous pulse rhythm variability & ambulatory BP tracking',
        'Advanced lipid & atherogenic risk stratification (hs-CRP, Apo-B, Lp-a)',
        'Personalized cardioprotective nutrition, stress-reduction & exercise protocols',
      ],
      'recommendedTests': [
        '12-Lead Portable Home ECG',
        'Lipid Profile Advanced (10 parameters)',
        'High Sensitivity C-Reactive Protein (hs-CRP)',
        'Apolipoprotein A1 & B Assessment',
        'Resting Heart Rate & Pulse Variability Mapping',
      ],
    },
    'Lifestyle Longevity': {
      'tagline': 'Cellular Repair Science & Biological Age Optimization',
      'icon': '⏳',
      'accentColor': const Color(0xFF059669),
      'overview':
          'Longevity medicine isn’t about just adding years to life—it’s about preserving peak physical, metabolic, and cognitive vigor. We leverage cellular autophagy, mitochondrial bioenergetics, and epigenetic clocks to reverse biological aging and protect cellular longevity.',
      'benefits': [
        'Epigenetic bio-age determination vs chronological calendar age',
        'Mitochondrial ATP production & cellular oxidative stress mitigation',
        'Telomere length preservation through targeted nutraceuticals',
        'DNA damage repair and longevity protocol customization',
      ],
      'recommendedTests': [
        'Biological Age & Epigenetic Biomarker Panel',
        'DNA Damage & Oxidative Stress Index',
        'Telomere Length Analysis',
        'NAD+ & CoQ10 Mitochondrial Efficiency Profile',
      ],
    },
    'Early Detection': {
      'tagline': 'Multi-Organ Preventative Surveillance for Silent Diseases',
      'icon': '🛡️',
      'accentColor': const Color(0xFF0284C7),
      'overview':
          'Over 80% of chronic illnesses—including type 2 diabetes, cardiovascular disease, and neoplastic conditions—develop silently over a decade. Our early detection framework screens 69+ vital biomarkers to catch aberrations at stage zero.',
      'benefits': [
        'Multi-organ screening across liver, kidneys, pancreas, and endocrine system',
        'Sub-clinical inflammation detection before organ damage occurs',
        'Comprehensive baseline establishment for long-term telemetry comparison',
        'Non-invasive early biomarker diagnostics with home collection convenience',
      ],
      'recommendedTests': [
        'Full Body & Complete Health Checkup (69 Parameters)',
        'Kidney & Liver Extended Function Profiling',
        'Thyroid Ultrasonography & Biomarkers',
        'Comprehensive Serum Protein Electrophoresis',
      ],
    },
    'Vital Monitoring': {
      'tagline': 'Continuous 24/7 Remote Patient Telemetry & Anomaly Alerts',
      'icon': '📊',
      'accentColor': const Color(0xFF7C3AED),
      'overview':
          'Continuous vital monitoring bridges the gap between periodic doctor visits. Using wearable integrations, ambulatory blood pressure cuffs, and continuous glucose telemetry, our medical team tracks vital drift and flags critical anomalies in real time.',
      'benefits': [
        'Real-time automated alerting for hypertensive spikes or tachyarrhythmias',
        'Nocturnal oxygen saturation and sleep disturbance monitoring',
        'Continuous glycemic variability tracking without finger pricks',
        'Direct doctor dashboard telemetry with personalized clinical review',
      ],
      'recommendedTests': [
        'Continuous Ambulatory Blood Pressure Monitoring (ABPM)',
        'Continuous Glucose Monitoring (CGM) 14-day Telemetry',
        '24-Hour Digital Holter Monitoring',
        'Nocturnal Pulse Oximetry & Sleep Apnea Screening',
      ],
    },
    'Rehabilitation & Bone Strength': {
      'tagline': 'Preserve Bone Mineral Density, Posture & Lifetime Mobility',
      'icon': '🦴',
      'accentColor': const Color(0xFFD97706),
      'overview':
          'Bone health and joint mobility are the foundation of independent longevity in senior years. Our Rehabilitation & Bone Strength focus combines clinical DXA bone mineral density profiling, sarcopenia prevention, joint preservation, and neuromuscular physical therapy to ensure agile movement into your 90s and 100s.',
      'benefits': [
        'Early osteoporosis & osteopenia detection with bone micro-architecture assessment',
        'Targeted muscle mass retention and sarcopenia resistance therapy',
        'Joint cartilage preservation and synovial fluid optimization',
        'Neuromuscular balance training to eradicate fall risks in senior years',
      ],
      'recommendedTests': [
        'DXA Bone Mineral Density (BMD) Scan',
        'Serum Calcium, Phosphorus & Alkaline Phosphatase Panel',
        'Vitamin D3 (25-Hydroxy) Quantitative Test',
        'Musculoskeletal Range of Motion & Gait Analysis',
      ],
    },
    'Rehabilitation': {
      'tagline': 'Preserve Mobility, Posture, Bone Density & Muscular Strength',
      'icon': '🦴',
      'accentColor': const Color(0xFFD97706),
      'overview':
          'Mobility is the single strongest clinical predictor of independent longevity in seniors. Our Rehabilitation focus combines DXA bone density screening, sarcopenia defense, joint preservation, and personalized physical therapy to ensure agile movement into your 90s and 100s.',
      'benefits': [
        'Early osteoporosis & osteopenia detection with bone micro-architecture assessment',
        'Targeted muscle mass retention and sarcopenia resistance therapy',
        'Joint cartilage preservation and synovial fluid optimization',
        'Neuromuscular balance training to eradicate fall risks in senior years',
      ],
      'recommendedTests': [
        'DXA Bone Mineral Density (BMD) Scan',
        'Serum Calcium, Phosphorus & Alkaline Phosphatase Panel',
        'Vitamin D3 (25-Hydroxy) Quantitative Test',
        'Musculoskeletal Range of Motion & Gait Analysis',
      ],
    },
    'Cellular Nutrition, Yoga & Ayurveda': {
      'tagline': 'Vedic Longevity, Dosha Nutrition & Mind-Body Harmony',
      'icon': '🌿',
      'accentColor': const Color(0xFF047857),
      'overview':
          'Integrates 5,000 years of Ayurvedic wisdom with modern cellular biology and clinical nutrition. Explore dosha-specific metabolic nutrition (Vata, Pitta, Kapha), panchakarma detoxification principles, pranayama bio-feedback, microbiome restoration, and personalized circadian seasonal alignment for holistic, disease-free longevity.',
      'benefits': [
        'Dosha-specific metabolic & anti-inflammatory dietary customization',
        'Restoration of gut mucosal barrier and alleviation of systemic dysbiosis',
        'Pranayama breathing protocols for heart-rate variability (HRV) optimization',
        'Herbal adaptogen formulation (Ashwagandha, Brahmi, Amla) for mitochondrial resilience',
      ],
      'recommendedTests': [
        'Ayurvedic Dosha & Prakriti Assessment',
        'Comprehensive Gut Microbiome Metagenomic Sequencing',
        'Food Intolerance (IgG antibody panel)',
        'Autonomic Nervous System & HRV Stress Telemetry',
      ],
    },
    'Cellular Nutrition': {
      'tagline': 'Microbiome Restoration & Precision Anti-Inflammatory Fuel',
      'icon': '🥗',
      'accentColor': const Color(0xFF10B981),
      'overview':
          'Food is biological information that commands your genetic expression. Our clinical dietitians and nutritionists build personalized meal protocols based on your gut microbiome, food sensitivities, and glycemic response to eradicate systemic cellular inflammation.',
      'benefits': [
        'Restoration of gut mucosal barrier and alleviation of dysbiosis',
        'Customized anti-inflammatory dietary strategies for metabolic longevity',
        'Elimination of silent food sensitivities causing bloating and brain fog',
        'Optimized macronutrient and micronutrient balance for steady cellular energy',
      ],
      'recommendedTests': [
        'Comprehensive Gut Microbiome Metagenomic Sequencing',
        'Food Intolerance (IgG antibody panel)',
        'Organic Acids Metabolic Profile (OAT)',
        'Serum Ferritin, Iron Binding & Micronutrient Screen',
      ],
    },
    'Metabolic & Sugar Control': {
      'tagline': 'Reverse Insulin Resistance & Protect Vital Microvasculature',
      'icon': '🩸',
      'accentColor': const Color(0xFFE11D48),
      'overview':
          'Insulin resistance is the underlying catalyst for cardiovascular disease, neurodegeneration, and renal failure. Our endocrinological approach focuses on reversing prediabetes, stabilizing glycemic swings, and shielding vital organs from glycation damage.',
      'benefits': [
        'Normalization of HbA1c and reduction of insulin resistance (HOMA-IR)',
        'Protection of renal glomeruli and retinal microvasculature from sugar damage',
        'Prevention and reversal of non-alcoholic fatty liver disease (NAFLD)',
        'Sustainable weight loss and visceral fat reduction protocols',
      ],
      'recommendedTests': [
        'HbA1c & Fasting Insulin (HOMA-IR calculation)',
        'Fasting Blood Sugar & Postprandial Glucose Curve',
        'Microalbuminuria (Kidney sugar damage marker)',
        'Liver Enzymes & FibroScan Assessment',
      ],
    },
    'Vitamins & Cellular Defense': {
      'tagline': 'Replenish Essential Micronutrients & Fortify Immune Resilience',
      'icon': '💊',
      'accentColor': const Color(0xFFEA580C),
      'overview':
          'Sub-optimal micronutrient levels impair enzymatic reactions across every cellular system, leading to chronic fatigue, weak immunity, and cognitive decline. We diagnose hidden vitamin deficiencies and administer precise therapeutic repletion.',
      'benefits': [
        'Immediate eradication of chronic exhaustion, fatigue & brain fog',
        'Fortification of innate and adaptive immune cell defense mechanisms',
        'Protection of myelin sheath and peripheral nerve conduction',
        'Optimization of calcium absorption for bone remodeling',
      ],
      'recommendedTests': [
        'Active Vitamin B12 (Holotranscobalamin) & Total B12',
        '25-Hydroxy Vitamin D Total (D2 + D3)',
        'Serum Zinc, Magnesium & Trace Minerals Panel',
        'Serum Folate (Vitamin B9) & Homocysteine Level',
      ],
    },
    'Happiness, Emotional Vitality & Mental Health': {
      'tagline': 'Neuro-Resilience, Stress Regulation & Peaceful Longevity',
      'icon': '🧠',
      'accentColor': const Color(0xFF6366F1),
      'overview':
          'Chronic stress, burnout, and emotional fatigue elevate systemic cortisol, accelerating biological aging and impairing cardiovascular health. Our mental health program combines clinical psychology, neuro-wellness guidance, circadian regulation, mindfulness, and cognitive health consultations for peaceful longevity.',
      'benefits': [
        'Significant reduction of baseline cortisol and physiological stress markers',
        'Restoration of restorative deep sleep phases and REM sleep architecture',
        'Management of chronic burnout, anxiety, panic symptoms, and emotional fatigue',
        'Cultivation of positive neural neuroplasticity and emotional resilience',
      ],
      'recommendedTests': [
        'Salivary Cortisol Awakening Response (CAR) Rhythm',
        'Sleep Architecture & Heart Rate Variability (HRV) Analysis',
        'Neurotransmitter Balance Assessment',
        'Psychological Wellness & Stress Resilience Index',
      ],
    },
    'Happiness & Emotional Vitality': {
      'tagline': 'Neuro-Resilience, Stress Regulation & Peaceful Longevity',
      'icon': '🧠',
      'accentColor': const Color(0xFF6366F1),
      'overview':
          'Chronic stress and emotional turbulence elevate systemic cortisol, accelerating biological aging and impairing cardiovascular health. Our mental vitality program combines evidence-based psychological support, circadian regulation, and mindfulness practices.',
      'benefits': [
        'Significant reduction of baseline cortisol and physiological stress markers',
        'Restoration of restorative deep sleep phases and REM sleep architecture',
        'Management of chronic burnout, anxiety, panic symptoms, and emotional fatigue',
        'Cultivation of positive neural neuroplasticity and emotional resilience',
      ],
      'recommendedTests': [
        'Salivary Cortisol Awakening Response (CAR) Rhythm',
        'Sleep Architecture & Heart Rate Variability (HRV) Analysis',
        'Neurotransmitter Balance Assessment',
        'Psychological Wellness & Stress Resilience Index',
      ],
    },
    'Longevity Modeling': {
      'tagline': 'Predictive Health Analytics for a Complete Century of Life',
      'icon': '📈',
      'accentColor': const Color(0xFF0F766E),
      'overview':
          'Longevity Modeling combines actuarial health algorithms, clinical multi-omics, and predictive longevity software to forecast your health trajectory over 10, 20, and 30 years, enabling proactive lifestyle corrections before disease strikes.',
      'benefits': [
        'Detailed 10-year cardiovascular, diabetic, and mortality risk mapping',
        'Identification of individual high-leverage health interventions',
        'Dynamic recalculation of health score as lifestyle improvements occur',
        'Scientific pathway design for achieving a disease-free 100-year life',
      ],
      'recommendedTests': [
        'Cardiovascular Framingham 10-Year Risk Mapping',
        'Mission100 Proprietary 100-Year Life Longevity Score',
        'Comprehensive Metabolic Risk Index',
        'All-Cause Mortality Biomarker Matrix',
      ],
    },
    'Behavioral Analysis': {
      'tagline': 'Habit Transformation & Circadian Lifestyle Synchronization',
      'icon': '👤',
      'accentColor': const Color(0xFF475569),
      'overview':
          'Lasting health is the cumulative result of daily micro-habits. Our Behavioral Analysis service utilizes habit loop restructuring, behavioral psychology, and circadian sync coaching to turn longevity protocols into effortless, lifelong daily routines.',
      'benefits': [
        'Cognitive behavioral coaching for smoking cessation, alcohol moderation, and dietary discipline',
        'Circadian light, eating, and sleep synchronization for peak daytime focus',
        'Sustainable adherence strategies designed for busy working professionals',
        'Overcoming lifestyle inertia and procrastination around physical exercise',
      ],
      'recommendedTests': [
        'Circadian Chronotype & Sleep Timing Evaluation',
        'Lifestyle Habit & Behavioral Risk Inventory',
        'Digital Screen & Melatonin Disruption Profile',
        'Adherence & Habit Health Index',
      ],
    },
  };

  Map<String, dynamic> _resolveServiceDetails(String title, String? rawSlug) {
    if (_serviceDetails.containsKey(title)) {
      return _serviceDetails[title]!;
    }
    final normalized = (rawSlug ?? title).toLowerCase().replaceAll('/', '').replaceAll('_', '-').trim();
    if (_slugToServiceTitle.containsKey(normalized)) {
      final canonical = _slugToServiceTitle[normalized]!;
      if (_serviceDetails.containsKey(canonical)) {
        return _serviceDetails[canonical]!;
      }
    }
    for (final entry in _serviceDetails.entries) {
      if (entry.key.toLowerCase().contains(normalized) || normalized.contains(entry.key.toLowerCase())) {
        return entry.value;
      }
    }
    return _serviceDetails['Early Detection']!;
  }

  @override
  Widget build(BuildContext context) {
    String title = service?['title'] ?? '';
    final rawSlug = (querySlug ?? service?['slug'] ?? '').toString();
    if (title.isEmpty && rawSlug.isNotEmpty) {
      final normalized = rawSlug.toLowerCase().replaceAll('/', '').replaceAll('_', '-').trim();
      title = _slugToServiceTitle[normalized] ?? 'Clinical Focus Service';
    }
    if (title.isEmpty) title = 'Clinical Focus Service';

    final details = _resolveServiceDetails(title, rawSlug);

    final String tagline = details['tagline'] as String;
    final String icon = details['icon'] as String;
    final Color accentColor = details['accentColor'] as Color;
    final String overview = details['overview'] as String;
    final List<String> benefits = List<String>.from(details['benefits'] as List);
    final List<String> tests = List<String>.from(details['recommendedTests'] as List);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: const Color(0xFF0F172A),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 17)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Hero Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [accentColor.withOpacity(0.12), Colors.white],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
                border: const Border(bottom: BorderSide(color: Color(0xFFE2E8F0))),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                      boxShadow: const [BoxShadow(color: Color(0x10000000), blurRadius: 12, offset: Offset(0, 4))],
                      border: Border.all(color: accentColor.withOpacity(0.3), width: 2),
                    ),
                    child: Text(icon, style: const TextStyle(fontSize: 32)),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: accentColor.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      'MISSION100 CLINICAL EXCELLENCE',
                      style: TextStyle(color: accentColor, fontSize: 10, fontWeight: FontWeight.w900, letterSpacing: 0.5),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    title,
                    style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: Color(0xFF0F172A), height: 1.2),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    tagline,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey.shade700, height: 1.4),
                  ),
                ],
              ),
            ),

            // Clinical Overview Card
            Padding(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.menu_book_rounded, color: accentColor, size: 20),
                        const SizedBox(width: 8),
                        const Text('Clinical Overview', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      overview,
                      style: const TextStyle(fontSize: 13.5, color: Color(0xFF334155), height: 1.6, fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              ),
            ),

            // Key Clinical Benefits
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: const [BoxShadow(color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 4))],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.stars_rounded, color: accentColor, size: 22),
                        const SizedBox(width: 8),
                        const Text('Key Clinical Benefits', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...benefits.map((b) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 2),
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.12),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(Icons.check_rounded, color: accentColor, size: 14),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              b,
                              style: const TextStyle(fontSize: 13, color: Color(0xFF334155), height: 1.4, fontWeight: FontWeight.w500),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Recommended Tests & Interventions
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.biotech_rounded, color: Color(0xFF16A34A), size: 22),
                        SizedBox(width: 8),
                        Text('Recommended Diagnostics & Interventions', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: Color(0xFF166534))),
                      ],
                    ),
                    const SizedBox(height: 14),
                    ...tests.map((t) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(Icons.arrow_forward_ios_rounded, color: Color(0xFF16A34A), size: 12),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              t,
                              style: const TextStyle(fontSize: 12.5, color: Color(0xFF166534), fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                    )),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // How it Works Pathway
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Your Care Journey', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: Color(0xFF0F172A))),
                    const SizedBox(height: 14),
                    _buildStepRow('1', 'Comprehensive Evaluation', 'Book consultation with a specialized doctor for deep baseline assessment.'),
                    const SizedBox(height: 12),
                    _buildStepRow('2', 'Targeted Diagnostics', 'Phlebotomist collects samples at home; certified telemetry reports verified.'),
                    const SizedBox(height: 12),
                    _buildStepRow('3', 'Personalized Longevity Protocol', 'Receive tailored dietary, medical, and therapeutic intervention plans.'),
                    const SizedBox(height: 12),
                    _buildStepRow('4', 'Continuous Telemetry & Follow-up', 'Track biomarkers continuously to optimize your path toward a 100-year life.'),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 100), // spacing for sticky bar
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
                child: OutlinedButton(
                  onPressed: () => context.push('/checkups'),
                  style: OutlinedButton.styleFrom(
                    side: BorderSide(color: accentColor, width: 1.5),
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  child: Text('View Tests', style: TextStyle(color: accentColor, fontWeight: FontWeight.bold, fontSize: 13)),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: () => context.push('/doctors'),
                  icon: const Icon(Icons.person_outline_rounded, size: 18),
                  label: const Text('Consult Specialist', style: TextStyle(fontWeight: FontWeight.w900, fontSize: 14)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: accentColor,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    elevation: 0,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepRow(String number, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 26,
          height: 26,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: Color(0xFF065F46),
            shape: BoxShape.circle,
          ),
          child: Text(number, style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: Color(0xFF0F172A))),
              const SizedBox(height: 2),
              Text(desc, style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B), height: 1.3)),
            ],
          ),
        ),
      ],
    );
  }
}
