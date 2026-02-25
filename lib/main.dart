import 'package:flutter/material.dart';

void main() {
  runApp(const ResQConnectApp());
}

// ─────────────────────────────────────────────
// App Root
// ─────────────────────────────────────────────
class ResQConnectApp extends StatelessWidget {
  const ResQConnectApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ResQ Connect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF0A0A0A),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFC5A5F),
          surface: Color(0xFF141414),
        ),
        fontFamily: 'sans-serif',
      ),
      home: const HomeScreen(),
    );
  }
}

// ─────────────────────────────────────────────
// Mock Data
// ─────────────────────────────────────────────
class EmergencyReport {
  final String category;
  final String title;
  final String description;
  final String location;
  final String distance;
  final String imageUrl;
  final bool isVerified;
  final int respondCount;
  final int boostCount;

  const EmergencyReport({
    required this.category,
    required this.title,
    required this.description,
    required this.location,
    required this.distance,
    required this.imageUrl,
    required this.isVerified,
    required this.respondCount,
    required this.boostCount,
  });
}

final List<EmergencyReport> mockReports = [
  const EmergencyReport(
    category: 'Flood Alert',
    title: 'Urgent: Rising Water Level',
    description:
        'Need rescue boat, water level rising fast. 3 families stranded on rooftops.',
    location: 'Brgy. San Roque',
    distance: 'Within 2km',
    imageUrl:
        'https://images.unsplash.com/photo-1547683905-f686c993aae5?w=600&q=80',
    isVerified: true,
    respondCount: 14,
    boostCount: 38,
  ),
  const EmergencyReport(
    category: 'Fire Hazard',
    title: 'Structure Fire – 3-Storey Building',
    description:
        'Smoke spotted on 2nd and 3rd floor. Residents evacuating. Fire truck requested.',
    location: 'Brgy. Poblacion',
    distance: 'Within 1.4km',
    imageUrl:
        'https://images.unsplash.com/photo-1598520106830-8c45c2035460?w=600&q=80',
    isVerified: false,
    respondCount: 7,
    boostCount: 21,
  ),
  const EmergencyReport(
    category: 'Medical',
    title: 'Elderly Woman Collapsed – No Response',
    description:
        'Elderly woman unresponsive near the market. CPR in progress. Need ambulance ASAP.',
    location: 'Brgy. Dela Paz',
    distance: 'Within 3.2km',
    imageUrl:
        'https://images.unsplash.com/photo-1584820927498-cfe5211fd8bf?w=600&q=80',
    isVerified: true,
    respondCount: 5,
    boostCount: 12,
  ),
];

// ─────────────────────────────────────────────
// Home Screen (Main Shell)
// ─────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // ── Always show the Home Feed ──
          const HomeFeed(),

          // ── Bottom Nav ──
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: _BottomNav(
              onReportTap: () => _showReportSheet(context),
            ),
          ),
        ],
      ),
    );
  }

  void _showReportSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A1A1A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const _ReportSheet(),
    );
  }
}

// ─────────────────────────────────────────────
// Home Feed – PageView
// ─────────────────────────────────────────────
class HomeFeed extends StatefulWidget {
  const HomeFeed({super.key});

  @override
  State<HomeFeed> createState() => _HomeFeedState();
}

class _HomeFeedState extends State<HomeFeed> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PageView.builder(
      controller: _pageController,
      scrollDirection: Axis.vertical,
      itemCount: mockReports.length,
      itemBuilder: (context, index) {
        return _ReportPage(report: mockReports[index]);
      },
    );
  }
}

// ─────────────────────────────────────────────
// Single Report Page (full-screen card)
// ─────────────────────────────────────────────
class _ReportPage extends StatefulWidget {
  final EmergencyReport report;

  const _ReportPage({required this.report});

  @override
  State<_ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<_ReportPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 0.7, end: 1.0).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final report = widget.report;
    final size = MediaQuery.of(context).size;

    return SizedBox(
      width: size.width,
      height: size.height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ── Background Image ──
          _BackgroundImage(imageUrl: report.imageUrl),

          // ── Dark Gradient Overlays ──
          _GradientOverlays(),

          // ── Top Right: ResQ Connect Logo ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 10,
            right: 14,
            child: const _ResQLogoWidget(),
          ),

          // ── Top: Radar Indicator ──
          Positioned(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16,
            child: _RadarChip(
              distance: report.distance,
              location: report.location,
              pulseAnimation: _pulseAnimation,
            ),
          ),

          // ── Right: Action Buttons ──
          Positioned(
            right: 12,
            bottom: 100 + MediaQuery.of(context).padding.bottom,
            child: _ActionButtons(
              respondCount: report.respondCount,
              boostCount: report.boostCount,
            ),
          ),

          // ── Bottom Left: Report Details ──
          Positioned(
            left: 16,
            right: 80,
            bottom: 96 + MediaQuery.of(context).padding.bottom,
            child: _ReportDetails(report: report),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Background Image with dark fallback gradient
// ─────────────────────────────────────────────
class _BackgroundImage extends StatelessWidget {
  final String imageUrl;

  const _BackgroundImage({required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Dark base
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF0D1117), Color(0xFF1A0A0A)],
            ),
          ),
        ),
        // Network image
        Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => const SizedBox(),
          loadingBuilder: (_, child, progress) =>
              progress == null ? child : const SizedBox(),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Gradient Overlays
// ─────────────────────────────────────────────
class _GradientOverlays extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Top vignette
        Align(
          alignment: Alignment.topCenter,
          child: Container(
            height: 200,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xCC000000), Colors.transparent],
              ),
            ),
          ),
        ),
        // Bottom vignette
        Align(
          alignment: Alignment.bottomCenter,
          child: Container(
            height: 360,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [Color(0xF2000000), Colors.transparent],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Radar Chip (top-left indicator)
// ─────────────────────────────────────────────
class _RadarChip extends StatelessWidget {
  final String distance;
  final String location;
  final Animation<double> pulseAnimation;

  const _RadarChip({
    required this.distance,
    required this.location,
    required this.pulseAnimation,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.55),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 8,
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedBuilder(
            animation: pulseAnimation,
            builder: (_, __) => Opacity(
              opacity: pulseAnimation.value,
              child: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFFFC5A5F),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0xAAFC5A5F),
                      blurRadius: 6,
                      spreadRadius: 2,
                    )
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Text(
            '$distance · $location',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
              letterSpacing: 0.2,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Right-side Action Buttons
// ─────────────────────────────────────────────
class _ActionButtons extends StatelessWidget {
  final int respondCount;
  final int boostCount;

  const _ActionButtons({
    required this.respondCount,
    required this.boostCount,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Respond (solid orange – visual only)
        _ActionBtn(
          icon: Icons.back_hand_rounded,
          label: 'Respond',
          solid: true,
        ),
        const SizedBox(height: 20),
        // Boost (outlined – visual only)
        _ActionBtn(
          icon: Icons.campaign_rounded,
          label: 'Boost',
          solid: false,
        ),
        const SizedBox(height: 20),
        // Map (outlined – visual only)
        _ActionBtn(
          icon: Icons.location_on_rounded,
          label: 'Map',
          solid: false,
        ),
      ],
    );
  }
}

class _ActionBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool solid;

  const _ActionBtn({
    required this.icon,
    required this.label,
    required this.solid,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFC5A5F);
    return Column(
      children: [
        Container(
          width: 52,
          height: 52,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: solid ? accent : Colors.black.withOpacity(0.45),
            border: solid
                ? null
                : Border.all(
                    color: Colors.white.withOpacity(0.65),
                    width: 1.8,
                  ),
            boxShadow: solid
                ? [
                    BoxShadow(
                      color: accent.withOpacity(0.45),
                      blurRadius: 16,
                      spreadRadius: 2,
                    )
                  ]
                : [],
          ),
          child: Icon(
            icon,
            color: Colors.white,
            size: 24,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withOpacity(0.88),
            fontSize: 11,
            fontWeight: FontWeight.w600,
            shadows: const [Shadow(color: Colors.black, blurRadius: 6)],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Report Details (bottom-left overlay)
// ─────────────────────────────────────────────
class _ReportDetails extends StatelessWidget {
  final EmergencyReport report;

  const _ReportDetails({required this.report});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Category chip
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFFC5A5F),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Text(
            report.category,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.5,
            ),
          ),
        ),
        const SizedBox(height: 8),
        // Title
        Text(
          report.title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w800,
            height: 1.2,
            shadows: [
              Shadow(color: Colors.black, blurRadius: 8),
              Shadow(color: Colors.black, blurRadius: 20),
            ],
          ),
        ),
        const SizedBox(height: 6),
        // Description
        Text(
          report.description,
          style: TextStyle(
            color: Colors.white.withOpacity(0.82),
            fontSize: 13,
            height: 1.45,
            shadows: const [Shadow(color: Colors.black, blurRadius: 10)],
          ),
        ),
        const SizedBox(height: 10),
        // Verified badge
        if (report.isVerified)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: const Color(0xFF1565C0).withOpacity(0.85),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFF42A5F5).withOpacity(0.6),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: const [
                    Icon(Icons.verified, color: Color(0xFF42A5F5), size: 13),
                    SizedBox(width: 4),
                    Text(
                      'Verified Report',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
      ],
    );
  }
}

// ─────────────────────────────────────────────
// Bottom Navigation Bar
// ─────────────────────────────────────────────
class _BottomNav extends StatelessWidget {
  final VoidCallback onReportTap;

  const _BottomNav({required this.onReportTap});

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFC5A5F);
    const navBg = Color(0xFF111111);
    final bottom = MediaQuery.of(context).padding.bottom;

    return Container(
      height: 62 + bottom,
      padding: EdgeInsets.only(bottom: bottom),
      decoration: BoxDecoration(
        color: navBg,
        border: Border(
          top: BorderSide(color: Colors.white.withOpacity(0.08)),
        ),
      ),
      child: Row(
        children: [
          // Home – always active/highlighted
          const _NavItem(
            icon: Icons.home_rounded,
            label: 'Home',
            active: true,
          ),
          // Hotlines – visual only
          const _NavItem(
            icon: Icons.phone_rounded,
            label: 'Hotlines',
            active: false,
          ),
          // Central FAB Report button
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  top: -20,
                  child: GestureDetector(
                    onTap: onReportTap,
                    child: Container(
                      width: 58,
                      height: 58,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: accent,
                        boxShadow: [
                          BoxShadow(
                            color: Color(0xAAFC5A5F),
                            blurRadius: 18,
                            spreadRadius: 2,
                          )
                        ],
                      ),
                      child: const Icon(Icons.add_rounded,
                          color: Colors.white, size: 32),
                    ),
                  ),
                ),
                // "Report" label below FAB
                Positioned(
                  bottom: 4,
                  child: Text(
                    'Report',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.45),
                      fontSize: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Map – visual only
          const _NavItem(
            icon: Icons.map_rounded,
            label: 'Map',
            active: false,
          ),
          // Profile – visual only
          const _NavItem(
            icon: Icons.person_rounded,
            label: 'Profile',
            active: false,
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.active,
  });

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFC5A5F);
    final color = active ? accent : Colors.white.withOpacity(0.45);

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 10,
              fontWeight: active ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}



// ─────────────────────────────────────────────
// Report Bottom Sheet
// ─────────────────────────────────────────────
class _CategoryItem {
  final String emoji;
  final String label;
  const _CategoryItem(this.emoji, this.label);
}

class _ReportSheet extends StatelessWidget {
  const _ReportSheet();

  static const List<_CategoryItem> _categories = [
    _CategoryItem('🌊', 'Flood'),
    _CategoryItem('🔥', 'Fire'),
    _CategoryItem('🏥', 'Medical'),
    _CategoryItem('⚡', 'Power Outage'),
    _CategoryItem('🚗', 'Accident'),
    _CategoryItem('🚨', 'Other'),
  ];

  @override
  Widget build(BuildContext context) {
    const accent = Color(0xFFFC5A5F);

    return Padding(
      padding: EdgeInsets.fromLTRB(
          20, 20, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle bar
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Submit Emergency Report',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Select an emergency type to report',
            style: TextStyle(
                color: Colors.white.withOpacity(0.5), fontSize: 13),
          ),
          const SizedBox(height: 20),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _categories.map((cat) {
              return GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252525),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cat.emoji,
                          style: const TextStyle(fontSize: 16)),
                      const SizedBox(width: 8),
                      Text(
                        cat.label,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => Navigator.pop(context),
              icon: const Icon(Icons.send_rounded, size: 18),
              label: const Text(
                'Submit Report',
                style:
                    TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: accent,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// ResQ Connect Logo Widget (top-right overlay)
// ─────────────────────────────────────────────
class _ResQLogoWidget extends StatelessWidget {
  const _ResQLogoWidget();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.50),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.12)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Shield + signal icon (custom painted)
          SizedBox(
            width: 26,
            height: 26,
            child: CustomPaint(
              painter: _ShieldSignalPainter(),
            ),
          ),
          const SizedBox(width: 7),
          const Text(
            'ResQ Connect',
            style: TextStyle(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
// Shield + Signal Custom Painter
// Faithfully recreates the uploaded logo:
//  - Solid shield silhouette in Safety Orange
//  - Dark inner shield outline cut-out
//  - Concentric WiFi/radar arcs on right side
// ─────────────────────────────────────────────
class _ShieldSignalPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    const accent = Color(0xFFFC5A5F);
    const dark = Color(0xFF1A1A1A);

    final fillPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.fill;

    final darkPaint = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.09
      ..strokeCap = StrokeCap.round;

    final arcPaint = Paint()
      ..color = accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    final darkArcPaint = Paint()
      ..color = dark
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.085
      ..strokeCap = StrokeCap.round;

    // ── Draw Shield Shape ──
    final shieldPath = _buildShieldPath(w, h);
    canvas.drawPath(shieldPath, fillPaint);

    // ── Inner shield outline (dark stroke to create the cut-out ring) ──
    final innerShieldPath = _buildShieldPath(w * 0.72, h * 0.72)
      ..shift(Offset(w * 0.14, h * 0.1));
    canvas.drawPath(innerShieldPath, darkPaint);

    // ── Signal arcs (right side, center-right of shield) ──
    // Origin point for arcs: center-right of shield
    final arcOrigin = Offset(w * 0.50, h * 0.62);
    const startAngle = -2.2; // radians, sweeping upper-right quadrant
    const sweepAngle = 1.35;

    // Smallest arc
    canvas.drawArc(
      Rect.fromCircle(center: arcOrigin, radius: w * 0.13),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    // Separator dark arc (gap illusion)
    canvas.drawArc(
      Rect.fromCircle(center: arcOrigin, radius: w * 0.21),
      startAngle,
      sweepAngle,
      false,
      darkArcPaint,
    );

    // Medium arc
    canvas.drawArc(
      Rect.fromCircle(center: arcOrigin, radius: w * 0.29),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    // Separator dark arc
    canvas.drawArc(
      Rect.fromCircle(center: arcOrigin, radius: w * 0.38),
      startAngle,
      sweepAngle,
      false,
      darkArcPaint,
    );

    // Large outer arc
    canvas.drawArc(
      Rect.fromCircle(center: arcOrigin, radius: w * 0.46),
      startAngle,
      sweepAngle,
      false,
      arcPaint,
    );

    // ── Tiny filled center dot at arc origin ──
    canvas.drawCircle(arcOrigin, w * 0.045, fillPaint);
    canvas.drawCircle(arcOrigin, w * 0.028, darkPaint..style = PaintingStyle.fill);
  }

  Path _buildShieldPath(double w, double h) {
    final path = Path();
    // Shield: round top corners, pointed bottom
    path.moveTo(w * 0.5, 0);
    path.lineTo(w * 0.08, h * 0.12);
    path.quadraticBezierTo(0, h * 0.12, 0, h * 0.28);
    path.lineTo(0, h * 0.52);
    path.quadraticBezierTo(0, h * 0.82, w * 0.5, h);
    path.quadraticBezierTo(w, h * 0.82, w, h * 0.52);
    path.lineTo(w, h * 0.28);
    path.quadraticBezierTo(w, h * 0.12, w * 0.92, h * 0.12);
    path.close();
    return path;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}