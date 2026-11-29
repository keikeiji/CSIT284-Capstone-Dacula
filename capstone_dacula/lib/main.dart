import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';

import 'firebase_options.dart';
import 'models/clinic_visit.dart';
import 'screens/student_visit_screen.dart';
import 'screens/nurse_queue_screen.dart';
import 'services/clinic_visit_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await FirebaseAuth.instance.signInAnonymously();

  final visitService = ClinicVisitService();
  await visitService.addInitialVisitsIfMissing();

  runApp(const ClinicVisitApp());
}

class AppColors {
  static const Color maroon = Color(0xFF742C42);
  static const Color ivory = Color(0xFFF8F5F0);
  static const Color darkBrown = Color(0xFF3D3030);
  static const Color beige = Color(0xFFE8E2DC);
  static const Color mutedBeige = Color(0xFFE8E2DC);
  static const Color dustyRose = Color(0xFFA66B78);
  static const Color paleRose = Color(0xFFEFE5E6);
}

class ClinicVisitApp extends StatelessWidget {
  const ClinicVisitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CareTrack',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.ivory,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.maroon,
          primary: AppColors.maroon,
          secondary: AppColors.dustyRose,
          surface: AppColors.ivory,
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.maroon,
          foregroundColor: Colors.white,
          centerTitle: true,
          titleTextStyle: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.health_and_safety_rounded, size: 25),
            const SizedBox(width: 9),
            Text(
              'CareTrack',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w700,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 30),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildWelcomeSection(),

              const SizedBox(height: 30),

              _buildAccessSection(context),

              const SizedBox(height: 30),

              _buildOverviewSection(),

              const SizedBox(height: 30),

              _buildHowItWorksSection(),

              const SizedBox(height: 25),

              Center(
                child: Text(
                  'CareTrack • CIT-U Student Clinic',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: AppColors.darkBrown.withValues(alpha: 0.6),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CLINIC DASHBOARD',
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.5,
            color: AppColors.maroon,
          ),
        ),

        const SizedBox(height: 10),

        Text(
          'Welcome to CareTrack.',
          style: GoogleFonts.poppins(
            fontSize: 34,
            fontWeight: FontWeight.w700,
            color: AppColors.darkBrown,
          ),
        ),

        const SizedBox(height: 6),

        Text(
          'Keeping track of student clinic visits.',
          style: GoogleFonts.inter(fontSize: 16, color: AppColors.darkBrown),
        ),
      ],
    );
  }

  Widget _buildAccessSection(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 650;

        final studentCard = _buildAccessCard(
          title: 'Student Check-in',
          description: 'Submit your clinic visit information.',
          icon: Icons.person_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => const StudentVisitScreen(),
              ),
            );
          },
        );

        final nurseCard = _buildAccessCard(
          title: 'Nurse Dashboard',
          description: 'View and manage the clinic queue.',
          icon: Icons.medical_services_rounded,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => const NurseQueueScreen()),
            );
          },
        );

        if (isWide) {
          return Row(
            children: [
              Expanded(child: studentCard),
              const SizedBox(width: 18),
              Expanded(child: nurseCard),
            ],
          );
        }

        return Column(
          children: [studentCard, const SizedBox(height: 16), nurseCard],
        );
      },
    );
  }

  Widget _buildAccessCard({
    required String title,
    required String description,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: AppColors.paleRose,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: AppColors.maroon, size: 29),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.maroon,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      description,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.darkBrown,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColors.maroon,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Today's Overview",
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.darkBrown,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          'A summary of student clinic visits.',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.darkBrown),
        ),

        const SizedBox(height: 16),

        StreamBuilder<List<ClinicVisit>>(
          stream: ClinicVisitService().getVisits(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Text(
                'Unable to load clinic visit summary.',
                style: TextStyle(color: Colors.red),
              );
            }

            if (!snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.maroon),
              );
            }

            final visits = snapshot.data!;
            final total = visits.length;
            final pending = visits.where((visit) => !visit.attended).length;
            final attended = visits.where((visit) => visit.attended).length;

            return LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;

                final cards = [
                  _buildSummaryCard(
                    title: 'Total Visits',
                    count: total,
                    icon: Icons.groups_rounded,
                  ),
                  _buildSummaryCard(
                    title: 'Pending',
                    count: pending,
                    icon: Icons.pending_actions_rounded,
                  ),
                  _buildSummaryCard(
                    title: 'Attended',
                    count: attended,
                    icon: Icons.check_circle_outline_rounded,
                  ),
                ];

                if (isWide) {
                  return Row(
                    children: [
                      for (int i = 0; i < cards.length; i++) ...[
                        Expanded(child: cards[i]),
                        if (i != cards.length - 1) const SizedBox(width: 14),
                      ],
                    ],
                  );
                }

                return Column(
                  children: [
                    for (int i = 0; i < cards.length; i++) ...[
                      cards[i],
                      if (i != cards.length - 1) const SizedBox(height: 12),
                    ],
                  ],
                );
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String title,
    required int count,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.darkBrown,
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '$count',
                    style: GoogleFonts.poppins(
                      fontSize: 29,
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                ],
              ),
            ),

            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppColors.paleRose,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: AppColors.maroon, size: 23),
            ),
          ],
        ),
      ),
    );
  }

  // HOW CARETRACK WORKS SECTION

  Widget _buildHowItWorksSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'How CareTrack Works',
          style: GoogleFonts.poppins(
            fontSize: 21,
            fontWeight: FontWeight.w700,
            color: AppColors.darkBrown,
          ),
        ),

        const SizedBox(height: 5),

        Text(
          'Three simple steps to manage clinic visits.',
          style: GoogleFonts.inter(fontSize: 14, color: AppColors.darkBrown),
        ),

        const SizedBox(height: 16),

        LayoutBuilder(
          builder: (context, constraints) {
            final isWide = constraints.maxWidth >= 650;

            final steps = [
              _buildStepCard(
                number: '01',
                title: 'Submit',
                description: 'Students enter their ID and reason for visiting.',
                icon: Icons.assignment_add,
              ),
              _buildStepCard(
                number: '02',
                title: 'Review',
                description:
                    'Nurses view submitted visits in the clinic queue.',
                icon: Icons.medical_services_rounded,
              ),
              _buildStepCard(
                number: '03',
                title: 'Complete',
                description: 'Nurses mark visits as attended.',
                icon: Icons.check_circle_outline_rounded,
              ),
            ];

            if (isWide) {
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (int i = 0; i < steps.length; i++) ...[
                    Expanded(child: steps[i]),
                    if (i != steps.length - 1) const SizedBox(width: 16),
                  ],
                ],
              );
            }

            return Column(
              children: [
                for (int i = 0; i < steps.length; i++) ...[
                  steps[i],
                  if (i != steps.length - 1) const SizedBox(height: 12),
                ],
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildStepCard({
    required String number,
    required String title,
    required String description,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: const BorderSide(color: AppColors.beige),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  width: 46,
                  height: 46,
                  decoration: BoxDecoration(
                    color: AppColors.paleRose,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: Icon(icon, color: AppColors.maroon, size: 25),
                ),
                Text(
                  number,
                  style: GoogleFonts.poppins(
                    fontSize: 22,
                    fontWeight: FontWeight.w700,
                    color: AppColors.dustyRose,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.maroon,
              ),
            ),

            const SizedBox(height: 6),

            Text(
              description,
              style: GoogleFonts.inter(
                fontSize: 14,
                height: 1.5,
                color: AppColors.darkBrown,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
