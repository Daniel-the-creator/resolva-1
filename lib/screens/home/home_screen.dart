import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../widgets/shared/app_navigation.dart';
import '../../widgets/shared/app_footer.dart';
import '../../widgets/shared/common_widgets.dart';
import 'package:google_fonts/google_fonts.dart';

/// RESOLVA Homepage — hero, services, how it works, why choose us, FAQ, CTA.
class HomeScreen extends StatefulWidget {
  final Function(String) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final GlobalKey _servicesSectionKey = GlobalKey();

  void _scrollToServices() {
    final targetContext = _servicesSectionKey.currentContext;
    if (targetContext != null) {
      Scrollable.ensureVisible(
        targetContext,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    } else {
      widget.onNavigate('/social-media');
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobileView = isMobile(width);

    return Scaffold(
      backgroundColor: AppColors.background,
      drawer: ResolvaDrawer(onNavigate: widget.onNavigate),
      body: Column(
        children: [
          ResolvaAppBar(currentIndex: 0, onNavigate: widget.onNavigate),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                children: [
                  _HeroSection(
                    onNavigate: widget.onNavigate,
                    onExploreServices: _scrollToServices,
                    isMobile: isMobileView,
                  ),
                  _ServicesSection(
                    key: _servicesSectionKey,
                    onNavigate: widget.onNavigate,
                    isMobile: isMobileView,
                  ),
                  _HowItWorksSection(isMobile: isMobileView),
                  _WhyChooseSection(isMobile: isMobileView),
                  _FaqPreviewSection(isMobile: isMobileView),
                  _CtaSection(
                    onNavigate: widget.onNavigate,
                    isMobile: isMobileView,
                  ),
                  ResolvaFooter(onNavigate: widget.onNavigate),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ──────────────────── HERO ────────────────────

class _HeroSection extends StatelessWidget {
  final Function(String) onNavigate;
  final VoidCallback onExploreServices;
  final bool isMobile;

  const _HeroSection({
    required this.onNavigate,
    required this.onExploreServices,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(gradient: AppColors.heroGradient),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth + 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 20 : 24,
              vertical: isMobile ? 44 : 80,
            ),
            child: isMobile ? _buildMobileHero() : _buildDesktopHero(),
          ),
        ),
      ),
    );
  }

  Widget _buildDesktopHero() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(flex: 5, child: _buildHeroContent()),
        const SizedBox(width: 48),
        Expanded(flex: 4, child: _buildHeroVisual()),
      ],
    );
  }

  Widget _buildMobileHero() {
    return Column(
      children: [
        _buildHeroContent(),
        const SizedBox(height: 36),
        _buildHeroVisual(),
      ],
    );
  }

  Widget _buildHeroContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          decoration: BoxDecoration(
            color: AppColors.white.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppColors.white.withValues(alpha: 0.2)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.emeraldGreen,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  'Digital Services Platform',
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.white.withValues(alpha: 0.9),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Text(
          'Everyday Solutions.\nOne Platform.',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 34 : 52,
            fontWeight: FontWeight.w800,
            color: AppColors.white,
            height: 1.12,
            letterSpacing: -1.2,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 14),
        Text(
          'Get things done, the easier way.',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 19 : 23,
            fontWeight: FontWeight.w500,
            color: AppColors.white.withValues(alpha: 0.95),
            height: 1.35,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 14),
        Text(
          'Access digital services, educational products and everyday solutions — all from one convenient platform.',
          style: GoogleFonts.inter(
            fontSize: isMobile ? 15 : 17,
            color: AppColors.white.withValues(alpha: 0.85),
            height: 1.6,
          ),
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 28),
        SizedBox(
          width: isMobile ? double.infinity : null,
          child: ElevatedButton(
            onPressed: onExploreServices,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.white,
              foregroundColor: AppColors.primaryNavy,
              elevation: 0,
              padding: EdgeInsets.symmetric(
                horizontal: isMobile ? 20 : 34,
                vertical: 16,
              ),
              shape: const StadiumBorder(),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Explore Services',
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryNavy,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeroVisual() {
    return Container(
      padding: EdgeInsets.all(isMobile ? 16 : 24),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.white.withValues(alpha: 0.14)),
      ),
      child: Column(
        children: [
          _buildMiniServiceCard(
            Icons.trending_up_rounded,
            'Social Media Boosting',
            'Instagram, TikTok, YouTube, X & Facebook',
            AppColors.emeraldGreen,
            badgeText: 'POPULAR',
            isHighlighted: true,
            onTap: () => onNavigate('/social-media'),
          ),
          const SizedBox(height: 12),
          _buildMiniServiceCard(
            Icons.school_rounded,
            'Examination E-Pins',
            'Instant WAEC, NECO & NABTEB pins',
            AppColors.royalBlue,
            onTap: () => onNavigate('/exam-pins'),
          ),
          const SizedBox(height: 12),
          _buildMiniServiceCard(
            Icons.business_rounded,
            'CAC Registration',
            'Coming Soon',
            AppColors.warning,
            onTap: () => onNavigate('/cac'),
          ),
        ],
      ),
    );
  }

  Widget _buildMiniServiceCard(
    IconData icon,
    String title,
    String sub,
    Color color, {
    String? badgeText,
    bool isHighlighted = false,
    VoidCallback? onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isHighlighted
                ? AppColors.white.withValues(alpha: 0.16)
                : AppColors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isHighlighted
                  ? AppColors.emeraldGreen.withValues(alpha: 0.55)
                  : AppColors.white.withValues(alpha: 0.12),
              width: isHighlighted ? 1.4 : 1,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: AppColors.white, size: 22),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          title,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.white,
                          ),
                        ),
                        if (badgeText != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 7,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.emeraldGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              badgeText,
                              style: GoogleFonts.inter(
                                fontSize: 9.5,
                                fontWeight: FontWeight.w800,
                                color: AppColors.white,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      sub,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.white.withValues(alpha: 0.72),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: AppColors.white.withValues(alpha: 0.55),
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ──────────────────── SERVICES ────────────────────

class _ServicesSection extends StatelessWidget {
  final Function(String) onNavigate;
  final bool isMobile;

  const _ServicesSection({
    super.key,
    required this.onNavigate,
    required this.isMobile,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth + 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 16 : 24,
              vertical: isMobile ? 48 : 80,
            ),
            child: Column(
              children: [
                const SectionHeading(
                  title: 'Our Services',
                  subtitle:
                      'Explore the digital products and everyday solutions available on RESOLVA.',
                ),
                const SizedBox(height: 36),
                // Prominent Featured Spotlight for Social Media Boosting
                _buildSocialMediaSpotlight(),
                const SizedBox(height: 20),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 700) {
                      return Column(children: _buildSecondaryCards());
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: _buildSecondaryCards()
                          .map((c) => Expanded(child: c))
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialMediaSpotlight() {
    const platforms = ['Instagram', 'TikTok', 'YouTube', 'X', 'Facebook'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isMobile ? 20 : 32),
        decoration: BoxDecoration(
          gradient: AppColors.heroGradient,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: AppColors.brandBlue.withValues(alpha: 0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 680;
            final details = Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.emeraldGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'POPULAR SERVICE',
                        style: GoogleFonts.inter(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppColors.white.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Text(
                        'Live Order Tracking',
                        style: GoogleFonts.inter(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Social Media Boosting',
                  style: GoogleFonts.inter(
                    fontSize: isMobile ? 24 : 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.white,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Grow your Instagram, TikTok, YouTube, X, & Facebook accounts with fast delivery, transparent pricing, and real-time order tracking.',
                  style: GoogleFonts.inter(
                    fontSize: isMobile ? 14 : 15.5,
                    color: AppColors.white.withValues(alpha: 0.85),
                    height: 1.55,
                  ),
                ),
                const SizedBox(height: 18),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: platforms
                      .map(
                        (platform) => Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: AppColors.white.withValues(alpha: 0.18),
                            ),
                          ),
                          child: Text(
                            platform,
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.white,
                            ),
                          ),
                        ),
                      )
                      .toList(),
                ),
              ],
            );

            final ctaButton = SizedBox(
              width: isCompact ? double.infinity : null,
              child: ElevatedButton(
                onPressed: () => onNavigate('/social-media'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.white,
                  foregroundColor: AppColors.primaryNavy,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 26,
                    vertical: 16,
                  ),
                  shape: const StadiumBorder(),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Boost Social Media',
                        style: GoogleFonts.inter(
                          fontSize: 14.5,
                          fontWeight: FontWeight.w700,
                          color: AppColors.primaryNavy,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.trending_up_rounded, size: 18),
                    ],
                  ),
                ),
              ),
            );

            if (isCompact) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [details, const SizedBox(height: 22), ctaButton],
              );
            }

            return Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(child: details),
                const SizedBox(width: 32),
                ctaButton,
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildSecondaryCards() {
    return [
      Padding(
        padding: const EdgeInsets.all(8),
        child: ServiceCard(
          icon: Icons.school_rounded,
          iconColor: AppColors.royalBlue,
          title: 'Examination E-Pins',
          description:
              'Find instant examination pins and result-checking products for your academic needs.',
          tags: const ['WAEC', 'NECO', 'NABTEB'],
          buttonText: 'Explore E-Pins',
          onTap: () => onNavigate('/exam-pins'),
        ),
      ),
      Padding(
        padding: const EdgeInsets.all(8),
        child: ServiceCard(
          icon: Icons.business_rounded,
          iconColor: AppColors.warning,
          title: 'CAC Registration',
          description:
              'Business registration services are coming soon to RESOLVA.',
          tags: const ['Business Name', 'Limited Company'],
          buttonText: 'Coming Soon',
          isComingSoon: true,
          onTap: () => onNavigate('/cac'),
        ),
      ),
    ];
  }
}

// ──────────────────── HOW IT WORKS ────────────────────

class _HowItWorksSection extends StatelessWidget {
  final bool isMobile;

  const _HowItWorksSection({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final steps = [
      _StepData(
        Icons.search_rounded,
        'Browse Services',
        'Explore our examination e-pins, social media services, and upcoming offerings.',
      ),
      _StepData(
        Icons.shopping_cart_rounded,
        'Place Your Order',
        'Select the product or service you need and complete the order form.',
      ),
      _StepData(
        Icons.payment_rounded,
        'Make Payment',
        'Pay securely using your preferred payment method.',
      ),
      _StepData(
        Icons.check_circle_rounded,
        'Get Delivered',
        'Receive your e-pin or service delivery directly to your dashboard.',
      ),
    ];

    return Container(
      color: AppColors.background,
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth + 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: isMobile ? 48 : 80,
            ),
            child: Column(
              children: [
                const SectionHeading(
                  title: 'How It Works',
                  subtitle: 'Get started with RESOLVA in four simple steps.',
                ),
                const SizedBox(height: 48),
                LayoutBuilder(
                  builder: (context, constraints) {
                    if (constraints.maxWidth < 700) {
                      return Column(
                        children: steps
                            .asMap()
                            .entries
                            .map(
                              (e) => Padding(
                                padding: const EdgeInsets.only(bottom: 20),
                                child: _buildStep(e.key + 1, e.value),
                              ),
                            )
                            .toList(),
                      );
                    }
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: steps
                          .asMap()
                          .entries
                          .map(
                            (e) => Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                ),
                                child: _buildStep(e.key + 1, e.value),
                              ),
                            ),
                          )
                          .toList(),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStep(int number, _StepData step) {
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Center(
            child: Text(
              '$number',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w800,
                color: AppColors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Icon(step.icon, size: 28, color: AppColors.royalBlue),
        const SizedBox(height: 12),
        Text(
          step.title,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 8),
        Text(
          step.description,
          style: GoogleFonts.inter(
            fontSize: 14,
            color: AppColors.textSecondary,
            height: 1.5,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _StepData {
  final IconData icon;
  final String title;
  final String description;
  const _StepData(this.icon, this.title, this.description);
}

// ──────────────────── WHY CHOOSE ────────────────────

class _WhyChooseSection extends StatelessWidget {
  final bool isMobile;

  const _WhyChooseSection({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final reasons = [
      _ReasonData(
        Icons.verified_rounded,
        'Trusted Products',
        'All examination e-pins are sourced from authorised channels.',
      ),
      _ReasonData(
        Icons.flash_on_rounded,
        'Instant Delivery',
        'Receive your products quickly after payment confirmation.',
      ),
      _ReasonData(
        Icons.support_agent_rounded,
        'Customer Support',
        'Get help whenever you need it from our support team.',
      ),
      _ReasonData(
        Icons.lock_rounded,
        'Secure Platform',
        'Your information and transactions are handled securely.',
      ),
      _ReasonData(
        Icons.devices_rounded,
        'Access Anywhere',
        'Use RESOLVA on your phone, tablet, or computer.',
      ),
      _ReasonData(
        Icons.price_check_rounded,
        'Competitive Pricing',
        'Get fair, transparent pricing across all services.',
      ),
    ];

    return Container(
      color: AppColors.white,
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth + 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: isMobile ? 48 : 80,
            ),
            child: Column(
              children: [
                const SectionHeading(
                  title: 'Why Choose RESOLVA?',
                  subtitle:
                      'A platform built around convenience, trust, and quality.',
                ),
                const SizedBox(height: 48),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final crossCount = constraints.maxWidth < 600
                        ? 1
                        : (constraints.maxWidth < 900 ? 2 : 3);
                    return GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: crossCount,
                        mainAxisSpacing: 16,
                        crossAxisSpacing: 16,
                        mainAxisExtent: crossCount == 1 ? 165 : 190,
                      ),
                      itemCount: reasons.length,
                      itemBuilder: (context, index) =>
                          _buildReasonCard(reasons[index]),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildReasonCard(_ReasonData reason) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppColors.royalBlue.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(reason.icon, color: AppColors.royalBlue, size: 22),
          ),
          const SizedBox(height: 14),
          Text(
            reason.title,
            style: GoogleFonts.inter(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Flexible(
            child: Text(
              reason.description,
              style: GoogleFonts.inter(
                fontSize: 13,
                color: AppColors.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonData {
  final IconData icon;
  final String title;
  final String description;
  const _ReasonData(this.icon, this.title, this.description);
}

// ──────────────────── FAQ PREVIEW ────────────────────

class _FaqPreviewSection extends StatelessWidget {
  final bool isMobile;

  const _FaqPreviewSection({required this.isMobile});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      (
        'How do I purchase an examination e-pin?',
        'Browse our Examination E-Pins section, select the product you need, choose the quantity, and proceed to checkout.',
      ),
      (
        'How long does delivery take for social media services?',
        'Delivery times vary by service. Most services begin within a few hours, with full delivery ranging from hours to several days.',
      ),
      (
        'What payment methods are accepted?',
        'RESOLVA will support bank transfers and card payments. Payment options will be available at checkout once payment integration is complete.',
      ),
      (
        'Is it safe to use social media engagement services?',
        'We use methods designed to appear natural. However, please review the terms of service for each social media platform.',
      ),
    ];

    return Container(
      color: AppColors.background,
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: isMobile ? 48 : 80,
            ),
            child: Column(
              children: [
                const SectionHeading(
                  title: 'Frequently Asked Questions',
                  subtitle: 'Quick answers to common questions about RESOLVA.',
                ),
                const SizedBox(height: 40),
                ...faqs.map(
                  (faq) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Theme(
                        data: Theme.of(
                          context,
                        ).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          tilePadding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 4,
                          ),
                          childrenPadding: const EdgeInsets.fromLTRB(
                            20,
                            0,
                            20,
                            16,
                          ),
                          title: Text(
                            faq.$1,
                            style: GoogleFonts.inter(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          children: [
                            Text(
                              faq.$2,
                              style: GoogleFonts.inter(
                                fontSize: 14,
                                color: AppColors.textSecondary,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ──────────────────── CTA ────────────────────

class _CtaSection extends StatelessWidget {
  final Function(String) onNavigate;
  final bool isMobile;

  const _CtaSection({required this.onNavigate, required this.isMobile});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.white,
      width: double.infinity,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppConstants.maxContentWidth + 48,
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: 24,
              vertical: isMobile ? 48 : 80,
            ),
            child: Container(
              padding: EdgeInsets.all(isMobile ? 32 : 56),
              decoration: BoxDecoration(
                gradient: AppColors.primaryGradient,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                children: [
                  Text(
                    'Ready to Get Started?',
                    style: GoogleFonts.inter(
                      fontSize: isMobile ? 28 : 36,
                      fontWeight: FontWeight.w800,
                      color: AppColors.white,
                      letterSpacing: -0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Join RESOLVA and access examination e-pins, social media services, and more from one convenient platform.',
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      color: AppColors.white.withValues(alpha: 0.8),
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    alignment: WrapAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: () => onNavigate('/register'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.white,
                          foregroundColor: AppColors.primaryNavy,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          'Create Account',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w700),
                        ),
                      ),
                      OutlinedButton(
                        onPressed: () => onNavigate('/exam-pins'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.white,
                          side: BorderSide(
                            color: AppColors.white.withValues(alpha: 0.4),
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 16,
                          ),
                        ),
                        child: Text(
                          'Browse Services',
                          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
