import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/dashboard/screens/service_detail_screen.dart';
import 'package:mobile/features/dashboard/screens/test_detail_screen.dart';
import 'package:mobile/features/consultations/screens/doctor_detail_screen.dart';

void main() {
  group('Parity and Deep Link Fallbacks', () {
    testWidgets('ServiceDetailScreen resolves slug fallback for yoga-ayurveda', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: ServiceDetailScreen(
            service: null,
            querySlug: 'yoga-ayurveda',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Cellular Nutrition, Yoga & Ayurveda'), findsWidgets);
      expect(find.text('Vedic Longevity, Dosha Nutrition & Mind-Body Harmony'), findsOneWidget);
    });

    testWidgets('TestDetailScreen resolves slug fallback for complete-health-checkup', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: TestDetailScreen(
            package: null,
            querySlug: 'complete-health-checkup',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Complete Health Check'), findsWidgets);
      expect(find.text('₹1999'), findsWidgets);
      expect(find.text('₹3499'), findsWidgets); // Original strikethrough price
    });

    testWidgets('DoctorDetailScreen resolves static fallback doctor for laxmi', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DoctorDetailScreen(
            doctor: null,
            doctorId: 'laxmi',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dr. Laxmi Singh'), findsWidgets);
      expect(find.textContaining('Yoga & Wellness Expert'), findsWidgets);
    });

    testWidgets('DoctorDetailScreen resolves static fallback doctor for souvik', (WidgetTester tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: DoctorDetailScreen(
            doctor: null,
            doctorId: 'souvik',
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Dr. Souvik Mahapatra'), findsWidgets);
      expect(find.textContaining('General Physician (MBBS)'), findsWidgets);
    });
  });
}
