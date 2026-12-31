import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/auth/screens/signup_screen.dart';
import '../features/auth/screens/otp_screen.dart';
import '../features/auth/screens/phone_login_screen.dart';
import '../features/auth/screens/phone_otp_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/dashboard/screens/profile_screen.dart';
import '../features/dashboard/screens/support_screen.dart';
import '../features/dashboard/screens/terms_screen.dart';
import '../features/dashboard/screens/privacy_policy_screen.dart';
import '../features/consultations/screens/doctors_list_screen.dart';
import '../features/consultations/screens/appointments_list_screen.dart';
import '../features/consultations/screens/doctor_detail_screen.dart';
import '../features/consultations/screens/booking_screen.dart';
import '../features/records/screens/medical_records_screen.dart';
import '../features/records/screens/prescription_screen.dart';
import '../features/records/screens/wellness_dashboard_screen.dart';
import '../features/fitness/screens/fitness_hub_screen.dart';
import '../features/dashboard/screens/checkups_screen.dart';
import '../features/dashboard/screens/test_detail_screen.dart';
import '../features/dashboard/screens/service_detail_screen.dart';
import '../features/dashboard/screens/about_screen.dart';
import '../features/dashboard/screens/plans_screen.dart';
import '../features/memberships/screens/memberships_hub_screen.dart';
import '../features/memberships/screens/corporate_wellness_screen.dart';
import '../features/memberships/screens/corporate_inquiry_screen.dart';
import '../features/consultations/screens/video_call_screen.dart';
import '../features/consultations/screens/ai_chat_screen.dart';
import '../features/landing/screens/landing_screen.dart';
import '../features/feed/screens/health_feed_screen.dart';
import '../features/pharmacy/screens/medicine_screen.dart';
import '../features/dashboard/screens/faq_screen.dart';
import '../features/dashboard/screens/refund_policy_screen.dart';
import '../features/dashboard/screens/disclaimer_screen.dart';
import '../features/dashboard/screens/careers_screen.dart';
import '../features/dashboard/screens/partnerships_screen.dart';
import '../features/feed/screens/article_detail_screen.dart';
import '../features/feed/data/medical_articles.dart';
import 'main_layout.dart';

// Public routes that don't require authentication
const _publicRoutes = [
  '/',
  '/login',
  '/signup',
  '/otp',
  '/phone-login',
  '/phone-otp',
  '/about',
  '/memberships',
  '/plans',
  '/corporate_wellness',
  '/corporate_inquiry',
  '/terms',
  '/privacy_policy',
  '/support',
  '/faq',
  '/refund_policy',
  '/disclaimer',
  '/careers',
  '/partnerships',
  '/article_detail',
  '/checkups',
  '/test_detail',
  '/service_detail',
  '/doctor_detail',
  '/fitness',
];

SharedPreferences? _cachedPrefs;

final router = GoRouter(
  initialLocation: '/',
  redirect: (context, state) async {
    _cachedPrefs ??= await SharedPreferences.getInstance();
    final token = _cachedPrefs?.getString('accessToken');
    final isLoggedIn = token != null && token.isNotEmpty && token != 'mock-jwt-token';
    final isPublicRoute = _publicRoutes.contains(state.matchedLocation);

    // If not logged in and trying to access a protected route, redirect to login
    if (!isLoggedIn && !isPublicRoute) {
      return '/';
    }

    // If logged in and on the login page, redirect to dashboard
    if (isLoggedIn && (state.matchedLocation == '/login' || state.matchedLocation == '/')) {
      return '/dashboard';
    }

    return null; // No redirect
  },
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const LandingScreen(),
    ),
    GoRoute(
      path: '/login',
      builder: (context, state) => const LoginScreen(),
    ),
    GoRoute(
      path: '/signup',
      builder: (context, state) => const SignupScreen(),
    ),
    GoRoute(
      path: '/otp',
      builder: (context, state) {
        final phone = state.extra as String? ?? '';
        return OtpVerificationScreen(phone: phone);
      },
    ),
    GoRoute(
      path: '/phone-login',
      builder: (context, state) => const PhoneLoginScreen(),
    ),
    GoRoute(
      path: '/phone-otp',
      builder: (context, state) {
        final verificationId = state.uri.queryParameters['verificationId'] ?? '';
        final phone = state.uri.queryParameters['phone'] ?? '';
        return PhoneOtpScreen(verificationId: verificationId, phone: phone);
      },
    ),
    GoRoute(
      path: '/appointments',
      builder: (context, state) => const AppointmentsListScreen(),
    ),
    GoRoute(
      path: '/ai_assistant',
      builder: (context, state) => const AIChatScreen(),
    ),
    GoRoute(
      path: '/doctor_detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final queryId = state.uri.queryParameters['id'] ?? state.uri.queryParameters['doctorId'] ?? state.uri.queryParameters['slug'] ?? '';
        final doctorId = (extra['doctorId']?.toString().isNotEmpty == true) ? extra['doctorId'].toString() : queryId;
        return DoctorDetailScreen(
          doctorId: doctorId,
          doctor: extra['doctor'],
        );
      },
    ),
    GoRoute(
      path: '/booking',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return BookingScreen(
          doctorId: extra['doctorId'] ?? '',
          name: extra['name'] ?? '',
          specialty: extra['specialty'] ?? '',
          doctor: extra['doctor'],
        );
      },
    ),
    GoRoute(
      path: '/prescription',
      builder: (context, state) => const PrescriptionScreen(),
    ),
    GoRoute(
      path: '/wellness',
      builder: (context, state) => const WellnessDashboardScreen(),
    ),
    GoRoute(
      path: '/fitness',
      builder: (context, state) => const FitnessHubScreen(),
    ),
    GoRoute(
      path: '/medicine',
      builder: (context, state) => const MedicineScreen(),
    ),
    GoRoute(
      path: '/checkups',
      builder: (context, state) => const CheckupsScreen(),
    ),
    GoRoute(
      path: '/test_detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final querySlug = state.uri.queryParameters['slug'] ?? state.uri.queryParameters['id'] ?? '';
        return TestDetailScreen(package: extra, querySlug: querySlug);
      },
    ),
    GoRoute(
      path: '/service_detail',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        final querySlug = state.uri.queryParameters['slug'] ?? state.uri.queryParameters['id'] ?? '';
        return ServiceDetailScreen(service: extra, querySlug: querySlug);
      },
    ),
    GoRoute(
      path: '/about',
      builder: (context, state) => const AboutScreen(),
    ),
    GoRoute(
      path: '/support',
      builder: (context, state) => const SupportScreen(),
    ),
    GoRoute(
      path: '/terms',
      builder: (context, state) => const TermsScreen(),
    ),
    GoRoute(
      path: '/privacy_policy',
      builder: (context, state) => const PrivacyPolicyScreen(),
    ),
    GoRoute(
      path: '/faq',
      builder: (context, state) => const FaqScreen(),
    ),
    GoRoute(
      path: '/refund_policy',
      builder: (context, state) => const RefundPolicyScreen(),
    ),
    GoRoute(
      path: '/disclaimer',
      builder: (context, state) => const DisclaimerScreen(),
    ),
    GoRoute(
      path: '/careers',
      builder: (context, state) => const CareersScreen(),
    ),
    GoRoute(
      path: '/partnerships',
      builder: (context, state) => const PartnershipsScreen(),
    ),
    GoRoute(
      path: '/article_detail',
      builder: (context, state) {
        if (state.extra is MedicalArticle) {
          return ArticleDetailScreen(article: state.extra as MedicalArticle);
        }
        final slug = state.uri.queryParameters['slug'] ?? state.uri.queryParameters['id'] ?? '';
        final article = medicalArticles.firstWhere(
          (a) => a.slug == slug || a.id == slug,
          orElse: () => medicalArticles.first,
        );
        return ArticleDetailScreen(article: article);
      },
    ),
    GoRoute(
      path: '/memberships',
      builder: (context, state) => const MembershipsHubScreen(),
    ),
    GoRoute(
      path: '/plans',
      builder: (context, state) => const PlansScreen(),
    ),
    GoRoute(
      path: '/corporate_wellness',
      builder: (context, state) => const CorporateWellnessScreen(),
    ),
    GoRoute(
      path: '/corporate_inquiry',
      builder: (context, state) {
        final plan = state.uri.queryParameters['plan'];
        return CorporateInquiryScreen(initialPlan: plan);
      },
    ),
    GoRoute(
      path: '/video_call',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>? ?? {};
        return VideoCallScreen(
          appointmentId: extra['appointmentId'] ?? '',
          doctorId: extra['doctorId'] ?? '',
          patientId: extra['patientId'] ?? '',
          doctorName: extra['doctorName'] ?? 'Doctor',
          meetingNumber: extra['meetingNumber'] ?? '',
          meetingPassword: extra['meetingPassword'] ?? '',
          signature: extra['signature'] ?? '',
          sdkKey: extra['sdkKey'] ?? '',
        );
      },
    ),
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) {
        return MainLayout(navigationShell: navigationShell);
      },
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/dashboard',
              builder: (context, state) => const DashboardScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/doctors',
              builder: (context, state) => const DoctorsListScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/health_feed',
              builder: (context, state) => const HealthFeedScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/records',
              builder: (context, state) => const MedicalRecordsScreen(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: '/profile',
              builder: (context, state) => const ProfileScreen(),
            ),
          ],
        ),
      ],
    ),
  ],
);
