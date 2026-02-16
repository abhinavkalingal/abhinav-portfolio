import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme.dart';
import '../features/portfolio/presentation/providers/portfolio_provider.dart';
import '../features/portfolio/domain/entities/skill_entity.dart';

class SkillsSection extends StatefulWidget {
  final bool isDarkMode;
  const SkillsSection({Key? key, required this.isDarkMode}) : super(key: key);

  @override
  State<SkillsSection> createState() => _SkillsSectionState();
}

class _SkillsSectionState extends State<SkillsSection>
    with TickerProviderStateMixin {
  late Map<String, AnimationController> _controllers = {};
  late Map<String, Animation<double>> _animations = {};

  @override
  void dispose() {
    for (var c in _controllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  void _updateAnimations(List<SkillCategoryEntity> categories) {
    for (var category in categories) {
      for (var skill in category.skills) {
        final key = '${category.title}_${skill.name}';
        if (!_controllers.containsKey(key)) {
          final controller = AnimationController(
            duration: const Duration(milliseconds: 1000),
            vsync: this,
          );
          _controllers[key] = controller;
          _animations[key] = CurvedAnimation(
            parent: controller,
            curve: Curves.easeOutQuart,
          );

          Future.delayed(const Duration(milliseconds: 200), () {
            if (mounted) controller.forward();
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isMobile = size.width < 1024;

    return Consumer<PortfolioProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading && provider.skillCategories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }

        final categories = provider.skillCategories;
        _updateAnimations(categories);

        return Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: isMobile ? 24 : 80,
            vertical: isMobile ? 80 : 120,
          ),
          color: widget.isDarkMode
              ? AppTheme.darkBackground
              : AppTheme.lightBackground,
          child: Column(
            children: [
              _buildHeader(),
              const SizedBox(height: 80),
              if (categories.isEmpty && !provider.isLoading)
                const Text("No skills found.")
              else
                _buildLayout(isMobile, categories),
            ],
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        ShaderMask(
          shaderCallback: (bounds) =>
              AppTheme.primaryGradient.createShader(bounds),
          child: const Text(
            'Technical Proficiency',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: Colors.white,
              letterSpacing: -1,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Container(
          width: 80,
          height: 6,
          decoration: BoxDecoration(
            gradient: AppTheme.primaryGradient,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'A showcase of my technological stack and design toolkit.',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 18,
            color: AppTheme.textGrey,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildLayout(bool isMobile, List<SkillCategoryEntity> categories) {
    return Column(
      children: categories.map((category) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 60),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                category.title,
                style: const TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 30),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isMobile ? 1 : 2,
                  crossAxisSpacing: 30,
                  mainAxisSpacing: 30,
                  childAspectRatio: isMobile ? 2.5 : 2.8,
                ),
                itemCount: category.skills.length,
                itemBuilder: (context, index) {
                  final skill = category.skills[index];
                  final key = '${category.title}_${skill.name}';
                  return _SkillCard(
                    skill: skill,
                    animation: _animations[key] ?? AlwaysStoppedAnimation(1.0),
                    isDarkMode: widget.isDarkMode,
                  );
                },
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class _SkillCard extends StatefulWidget {
  final SkillEntity skill;
  final Animation<double> animation;
  final bool isDarkMode;

  const _SkillCard({
    required this.skill,
    required this.animation,
    required this.isDarkMode,
  });

  @override
  State<_SkillCard> createState() => _SkillCardState();
}

class _SkillCardState extends State<_SkillCard> {
  bool _isHovered = false;

  IconData _getIcon(String iconName) {
    switch (iconName.toLowerCase()) {
      case 'flutter':
        return Icons.flutter_dash;
      case 'dart':
        return Icons.code;
      case 'firebase':
        return Icons.local_fire_department;
      case 'api':
        return Icons.api;
      case 'git':
        return Icons.terminal;
      case 'design':
        return Icons.design_services;
      case 'architecture':
        return Icons.architecture;
      default:
        return Icons.bolt;
    }
  }

  @override
  Widget build(BuildContext context) {
    final Color accentColor = Color(
      int.parse(widget.skill.colorHex.replaceFirst('0x', 'FF'), radix: 16),
    );

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        decoration: BoxDecoration(
          color: widget.isDarkMode
              ? AppTheme.cardDark.withOpacity(_isHovered ? 0.6 : 0.4)
              : Colors.white.withOpacity(_isHovered ? 1.0 : 0.8),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: _isHovered
                ? accentColor.withOpacity(0.5)
                : Colors.white.withOpacity(0.05),
            width: 1.5,
          ),
          boxShadow: _isHovered
              ? AppTheme.glowShadow(accentColor)
              : AppTheme.premiumShadow,
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  height: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [accentColor, accentColor.withOpacity(0.3)],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Icon(
                            _getIcon(widget.skill.iconName),
                            color: accentColor,
                            size: 28,
                          ),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.skill.name,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const SizedBox(height: 8),
                              _buildProgressBar(accentColor),
                            ],
                          ),
                        ),
                        const SizedBox(width: 15),
                        Text(
                          '${(widget.skill.level * 100).toInt()}%',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w900,
                            color: accentColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressBar(Color color) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (context, child) {
        return Stack(
          children: [
            Container(
              height: 6,
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.isDarkMode
                    ? Colors.white.withOpacity(0.05)
                    : Colors.black.withOpacity(0.05),
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            FractionallySizedBox(
              widthFactor: widget.animation.value * widget.skill.level,
              child: Container(
                height: 6,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color, color.withOpacity(0.6)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    if (_isHovered)
                      BoxShadow(
                        color: color.withOpacity(0.4),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
