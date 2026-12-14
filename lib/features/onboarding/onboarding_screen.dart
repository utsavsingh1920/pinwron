import 'package:flutter/material.dart';

import '../../core/theme/pinwron_style.dart';

class OnboardingScreen extends StatefulWidget {
  final VoidCallback onFinish;

  const OnboardingScreen({super.key, required this.onFinish});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController controller = PageController();
  int page = 0;

  final List<({String title, String subtitle, IconData icon, String image})>
  data = const [
    (
      title: 'Discover Endless Inspiration',
      subtitle: 'Explore captivating art, stories, trends, and visual ideas.',
      icon: Icons.explore_rounded,
      image: 'assets/images/onboarding/onboarding_1.jpg',
    ),
    (
      title: 'Create & Share',
      subtitle: 'Upload your creativity and connect with like-minded creators.',
      icon: Icons.palette_rounded,
      image: 'assets/images/onboarding/onboarding_3.webp',
    ),
    (
      title: 'Save What You Love',
      subtitle: 'Keep your favorite ideas and inspiration in one place.',
      icon: Icons.bookmark_rounded,
      image: 'assets/images/onboarding/onboarding_2.jpg',
    ),
  ];

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvas,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 18, 0),
              child: Row(
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onFinish,
                    child: const Text(
                      'Skip',
                      style: TextStyle(
                        color: brand,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: controller,
                itemCount: data.length,
                onPageChanged: (value) => setState(() => page = value),
                itemBuilder: (context, index) {
                  final item = data[index];
                  return Padding(
                    padding: const EdgeInsets.fromLTRB(24, 4, 24, 18),
                    child: Column(
                      children: [
                        Expanded(
                          flex: 6,
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9F6FF),
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(color: line),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(22),
                              child: Image.asset(
                                item.image,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) {
                                  return Center(
                                    child: Icon(
                                      item.icon,
                                      size: 112,
                                      color: brand,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 25),
                        Text(
                          item.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: ink,
                            fontSize: 26,
                            height: 1.15,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                        const SizedBox(height: 11),
                        Text(
                          item.subtitle,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            color: muted,
                            fontSize: 14,
                            height: 1.5,
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(
                            data.length,
                            (dot) => AnimatedContainer(
                              duration: const Duration(milliseconds: 220),
                              margin: const EdgeInsets.symmetric(horizontal: 4),
                              width: page == dot ? 25 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: page == dot
                                    ? brand
                                    : const Color(0xFFDCCFEA),
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 22),
                        SizedBox(
                          width: double.infinity,
                          height: 54,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brand,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shadowColor: brand.withValues(alpha: .22),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(17),
                              ),
                            ),
                            onPressed: () {
                              if (page == data.length - 1) {
                                widget.onFinish();
                              } else {
                                controller.nextPage(
                                  duration: const Duration(milliseconds: 320),
                                  curve: Curves.easeInOut,
                                );
                              }
                            },
                            child: Text(
                              page == data.length - 1
                                  ? 'Get Started'
                                  : 'Continue',
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
