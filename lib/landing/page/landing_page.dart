import 'package:flutter/material.dart';
import 'package:logon/instructions/page/instructions_page.dart';
import 'package:logon/login/page/login_page.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  static const _green900 = Color(0xFF0D3B2E);
  static const _green700 = Color(0xFF146C4E);
  static const _green500 = Color(0xFF2E9D75);
  static const _mint100 = Color(0xFFEFF8F3);
  static const _textDark = Color(0xFF12372A);
  static const _footer = Color(0xFF0B2A21);

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isDesktop = width >= 1000;
    final maxWidth = isDesktop ? 1180.0 : 620.0;

    return Scaffold(
      backgroundColor: _mint100,
      body: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _HeroSection(maxWidth: maxWidth, isDesktop: isDesktop),
            _FeaturesSection(maxWidth: maxWidth, isDesktop: isDesktop),
            _HowItWorksSection(maxWidth: maxWidth, isDesktop: isDesktop),
            _MobileExperienceSection(maxWidth: maxWidth, isDesktop: isDesktop),
            _AboutSection(maxWidth: maxWidth, isDesktop: isDesktop),
            _FooterSection(maxWidth: maxWidth),
          ],
        ),
      ),
    );
  }
}

class _HeroSection extends StatelessWidget {
  const _HeroSection({required this.maxWidth, required this.isDesktop});

  final double maxWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [LandingPage._green900, LandingPage._green700],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop ? 24 : 16,
              vertical: isDesktop ? 40 : 28,
            ),
            child: isDesktop
                ? Row(
                    children: const [
                      Expanded(child: _HeroCopy()),
                      SizedBox(width: 30),
                      _HeroBadge(),
                    ],
                  )
                : const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _HeroCopy(),
                      SizedBox(height: 18),
                      Center(child: _HeroBadge(size: 220)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;
    final titleSize = isMobile ? 38.0 : 54.0;
    final bodySize = isMobile ? 18.0 : 24.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Smart Guidance\nfor Safer\nMobility',
          style: TextStyle(
            color: Colors.white,
            fontSize: titleSize,
            height: 1.05,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: isMobile ? 12 : 16),
        Text(
          'GabayTech helps visually impaired users navigate safely using intelligent cane technology.',
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontSize: bodySize,
            height: 1.4,
          ),
        ),
        SizedBox(height: isMobile ? 18 : 24),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const InstructionsPage()),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: LandingPage._green900,
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 18 : 24,
                  vertical: isMobile ? 14 : 16,
                ),
              ),
              child: const Text(
                'Get Started',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            OutlinedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                );
              },
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.white,
                side: BorderSide(color: Colors.white.withValues(alpha: 0.8)),
                padding: EdgeInsets.symmetric(
                  horizontal: isMobile ? 18 : 24,
                  vertical: isMobile ? 14 : 16,
                ),
              ),
              child: const Text(
                'Learn More',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _HeroBadge extends StatelessWidget {
  const _HeroBadge({this.size = 300});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF3CB182), Color(0xFF1D7E5D)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Image.asset(
          'assets/images/logogbaytech.png',
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => const Icon(
            Icons.assist_walker,
            color: Colors.white,
            size: 120,
          ),
        ),
      ),
    );
  }
}

class _FeaturesSection extends StatelessWidget {
  const _FeaturesSection({required this.maxWidth, required this.isDesktop});

  final double maxWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;
    final cards = [
      _FeatureCardData(
        icon: Icons.radar,
        title: 'Obstacle Detection',
        body: 'Advanced sensors detect obstacles in your path and provide real-time feedback for safer navigation.',
      ),
      _FeatureCardData(
        icon: Icons.notifications_active_outlined,
        title: 'Real-Time Alerts',
        body: 'Instant notifications about nearby hazards, changes in terrain, and important environmental updates.',
      ),
      _FeatureCardData(
        icon: Icons.location_on_outlined,
        title: 'GPS Navigation',
        body: 'Precise location tracking and turn-by-turn directions to help you reach your destination confidently.',
      ),
      _FeatureCardData(
        icon: Icons.warning_amber_rounded,
        title: 'Emergency Assistance',
        body: 'Quick access to emergency contacts and location sharing for peace of mind and safety.',
      ),
    ];

    return _SectionShell(
      maxWidth: maxWidth,
      child: Column(
        children: [
          const SizedBox(height: 18),
          Text(
            'Powerful Features',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingPage._textDark,
              fontSize: isMobile ? 30 : 38,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'GabayTech combines cutting-edge technology with intuitive design to enhance mobility and independence.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.78),
              fontSize: isMobile ? 17 : 20,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 30),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cards.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: isDesktop ? 4 : 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: isDesktop ? 0.82 : 1.2,
            ),
            itemBuilder: (_, i) => _FeatureCard(data: cards[i]),
          ),
        ],
      ),
    );
  }
}

class _FeatureCardData {
  const _FeatureCardData({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _FeatureCard extends StatelessWidget {
  const _FeatureCard({required this.data});

  final _FeatureCardData data;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;

    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: isMobile ? 50 : 58,
            height: isMobile ? 50 : 58,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              gradient: const LinearGradient(
                colors: [LandingPage._green500, LandingPage._green700],
              ),
            ),
            child: Icon(data.icon, color: Colors.white, size: isMobile ? 24 : 30),
          ),
          SizedBox(height: isMobile ? 12 : 16),
          Text(
            data.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: LandingPage._textDark,
              fontSize: isMobile ? 18 : 21,
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: isMobile ? 8 : 10),
          Text(
            data.body,
            maxLines: 4,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.78),
              fontSize: isMobile ? 14 : 16,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _HowItWorksSection extends StatelessWidget {
  const _HowItWorksSection({required this.maxWidth, required this.isDesktop});

  final double maxWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;
    final steps = [
      _StepData(
        icon: Icons.phone_android,
        title: 'Connect your smart cane',
        body: 'Pair your GabayTech cane with the mobile app via Bluetooth in seconds.',
      ),
      _StepData(
        icon: Icons.radar,
        title: 'Detect surroundings',
        body: 'Advanced sensors scan your environment and identify obstacles in real-time.',
      ),
      _StepData(
        icon: Icons.navigation_outlined,
        title: 'Navigate safely',
        body: 'Receive audio guidance and haptic feedback for confident, independent mobility.',
      ),
    ];

    return _SectionShell(
      maxWidth: maxWidth,
      child: Column(
        children: [
          const SizedBox(height: 8),
          Text(
            'How It Works',
            style: TextStyle(
              color: LandingPage._textDark,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Get started with GabayTech in three simple steps',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.75),
              fontSize: isMobile ? 17 : 22,
            ),
          ),
          const SizedBox(height: 28),
          if (isDesktop)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: List.generate(steps.length, (i) {
                return Expanded(child: _StepCard(index: i + 1, data: steps[i]));
              }),
            )
          else
            Column(
              children: List.generate(
                steps.length,
                (i) => Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: _StepCard(index: i + 1, data: steps[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _StepData {
  const _StepData({required this.icon, required this.title, required this.body});

  final IconData icon;
  final String title;
  final String body;
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.index, required this.data});

  final int index;
  final _StepData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: LandingPage._green700,
              child: Text('$index', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 12),
            Container(
              width: 86,
              height: 86,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [LandingPage._green500, LandingPage._green700],
                ),
              ),
              child: Icon(data.icon, color: Colors.white, size: 42),
            ),
            const SizedBox(height: 14),
            Text(
              data.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: LandingPage._textDark,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              data.body,
              textAlign: TextAlign.center,
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: LandingPage._textDark.withValues(alpha: 0.75),
                fontSize: 16,
                height: 1.45,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MobileExperienceSection extends StatelessWidget {
  const _MobileExperienceSection({required this.maxWidth, required this.isDesktop});

  final double maxWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobilePhoneHeight = width < 420 ? 360.0 : 420.0;

    return _SectionShell(
      maxWidth: maxWidth,
      child: isDesktop
          ? Row(
              children: const [
                Expanded(child: _MobileCopy()),
                SizedBox(width: 24),
                _PhoneMock(),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _MobileCopy(),
                const SizedBox(height: 18),
                Center(child: _PhoneMock(height: mobilePhoneHeight)),
              ],
            ),
    );
  }
}

class _MobileCopy extends StatelessWidget {
  const _MobileCopy();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;
    const bullets = [
      'Voice-guided navigation with clear audio instructions',
      'Customizable alerts and notification preferences',
      'Emergency contact integration for quick assistance',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Intuitive Mobile Experience',
          style: TextStyle(
            color: LandingPage._textDark,
            fontSize: isMobile ? 32 : 44,
            fontWeight: FontWeight.w800,
          ),
        ),
        SizedBox(height: isMobile ? 10 : 14),
        Text(
          'Our mobile app provides a clean, accessible interface designed specifically for visually impaired users with voice commands, haptic feedback, and large touch targets.',
          style: TextStyle(
            color: LandingPage._textDark.withValues(alpha: 0.78),
            fontSize: isMobile ? 17 : 22,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        ...bullets.map(
          (b) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: isMobile ? 24 : 30,
                  height: isMobile ? 24 : 30,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: LandingPage._green500,
                  ),
                  child: Icon(Icons.check, color: Colors.white, size: isMobile ? 14 : 18),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    b,
                    style: TextStyle(
                      color: LandingPage._textDark.withValues(alpha: 0.86),
                      fontSize: isMobile ? 15 : 19,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _PhoneMock extends StatelessWidget {
  const _PhoneMock({this.height = 520});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: height * 0.48,
      height: height,
      decoration: BoxDecoration(
        color: const Color(0xFF1B3D2F),
        borderRadius: BorderRadius.circular(48),
        border: Border.all(color: Colors.black.withValues(alpha: 0.35), width: 6),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(34),
          child: Container(
            color: Colors.white,
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [LandingPage._green700, LandingPage._green500],
                    ),
                  ),
                  child: Row(
                    children: const [
                      Expanded(
                        child: Text(
                          'GabayTech',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.notifications_none, color: Colors.white, size: 20),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: _MockTile(title: 'Navigation', subtitle: 'Active Route', icon: Icons.location_on_outlined),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 12),
                  child: _MockTile(title: 'Detection', subtitle: 'Scanning...', icon: Icons.radar),
                ),
                const Padding(
                  padding: EdgeInsets.all(12),
                  child: _MockAlert(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MockTile extends StatelessWidget {
  const _MockTile({required this.title, required this.subtitle, required this.icon});

  final String title;
  final String subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 130;
        final iconSize = compact ? 36.0 : 46.0;
        final horizontalGap = compact ? 6.0 : 10.0;
        final tilePadding = compact ? 8.0 : 10.0;

        return Container(
          padding: EdgeInsets.all(tilePadding),
          decoration: BoxDecoration(
            color: const Color(0xFFF2F7F4),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              Container(
                width: iconSize,
                height: iconSize,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  gradient: const LinearGradient(
                    colors: [LandingPage._green500, LandingPage._green700],
                  ),
                ),
                child: Icon(icon, color: Colors.white, size: compact ? 19 : 24),
              ),
              SizedBox(width: horizontalGap),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w500, fontSize: compact ? 11 : 14),
                    ),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontWeight: FontWeight.w700, fontSize: compact ? 12 : 15),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MockAlert extends StatelessWidget {
  const _MockAlert();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: LandingPage._green500, width: 1.5),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        children: [
          Icon(Icons.notifications_none),
          SizedBox(width: 10),
          Expanded(
            child: Text(
              'Obstacle detected 3 meters ahead',
              style: TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }
}

class _AboutSection extends StatelessWidget {
  const _AboutSection({required this.maxWidth, required this.isDesktop});

  final double maxWidth;
  final bool isDesktop;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;
    final stats = [
      const _StatData(value: '10K+', label: 'Active Users'),
      const _StatData(value: '99%', label: 'Accuracy Rate'),
      const _StatData(value: '24/7', label: 'Support Available'),
    ];

    return _SectionShell(
      maxWidth: maxWidth,
      child: Column(
        children: [
          Text(
            'About GabayTech',
            style: TextStyle(
              color: LandingPage._textDark,
              fontSize: isMobile ? 32 : 44,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'GabayTech is on a mission to revolutionize mobility for visually impaired individuals through innovative smart cane technology. We believe that everyone deserves the freedom to navigate the world with confidence and independence.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.8),
              fontSize: isMobile ? 17 : 22,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            'Our team of engineers, designers, and accessibility experts work tirelessly to create technology that makes a real difference in people\'s lives.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.76),
              fontSize: isMobile ? 16 : 20,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 26),
          Wrap(
            spacing: 16,
            runSpacing: 16,
            alignment: WrapAlignment.center,
            children: stats.map((s) => _StatCard(data: s, wide: isDesktop)).toList(),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  const _StatData({required this.value, required this.label});

  final String value;
  final String label;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data, required this.wide});

  final _StatData data;
  final bool wide;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: wide ? 220 : double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Text(
            data.value,
            style: const TextStyle(
              color: LandingPage._green700,
              fontSize: 46,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            data.label,
            style: TextStyle(
              color: LandingPage._textDark.withValues(alpha: 0.8),
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}

class _FooterSection extends StatelessWidget {
  const _FooterSection({required this.maxWidth});

  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final isMobile = width < 700;

    return Container(
      width: double.infinity,
      color: LandingPage._footer,
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 28),
            child: Column(
              children: [
                if (isMobile)
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'GabayTech',
                        style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      const Text(
                        'Empowering visually impaired individuals with smart navigation technology for safer, more independent mobility.',
                        style: TextStyle(color: Colors.white70, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      const Text('Quick Links', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 12,
                        runSpacing: 6,
                        children: [
                          _footerLink(context, 'Home'),
                          _footerLink(context, 'Features'),
                          _footerLink(context, 'About'),
                          _footerLink(context, 'Contact'),
                        ],
                      ),
                      const SizedBox(height: 16),
                      const Text('Connect', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      const Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _SocialDot(icon: Icons.facebook),
                          _SocialDot(icon: Icons.alternate_email),
                          _SocialDot(icon: Icons.camera_alt_outlined),
                          _SocialDot(icon: Icons.work_outline),
                        ],
                      ),
                    ],
                  )
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'GabayTech',
                              style: TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
                            ),
                            SizedBox(height: 10),
                            Text(
                              'Empowering visually impaired individuals with smart navigation technology for safer, more independent mobility.',
                              style: TextStyle(color: Colors.white70, height: 1.4),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 20),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Quick Links', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 10),
                          _footerLink(context, 'Home'),
                          _footerLink(context, 'Features'),
                          _footerLink(context, 'About'),
                          _footerLink(context, 'Contact'),
                        ],
                      ),
                      const SizedBox(width: 28),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Connect', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                          SizedBox(height: 10),
                          Row(
                            children: [
                              _SocialDot(icon: Icons.facebook),
                              SizedBox(width: 8),
                              _SocialDot(icon: Icons.alternate_email),
                              SizedBox(width: 8),
                              _SocialDot(icon: Icons.camera_alt_outlined),
                              SizedBox(width: 8),
                              _SocialDot(icon: Icons.work_outline),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                const SizedBox(height: 18),
                const Divider(color: Colors.white24),
                const SizedBox(height: 10),
                const Text(
                  '© 2026 GabayTech. All rights reserved.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _footerLink(BuildContext context, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white70),
      ),
    );
  }
}

class _SocialDot extends StatelessWidget {
  const _SocialDot({required this.icon});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 32,
      decoration: const BoxDecoration(
        color: Color(0x3341B08A),
        shape: BoxShape.circle,
      ),
      child: Icon(icon, color: Colors.white70, size: 16),
    );
  }
}

class _SectionShell extends StatelessWidget {
  const _SectionShell({required this.maxWidth, required this.child});

  final double maxWidth;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
          child: child,
        ),
      ),
    );
  }
}
