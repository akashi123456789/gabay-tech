import 'package:flutter/material.dart';
import 'package:logon/register/page/register_page.dart';

class InstructionsPage extends StatefulWidget {
  const InstructionsPage({super.key});

  @override
  State<InstructionsPage> createState() => _InstructionsPageState();
}

class _InstructionsPageState extends State<InstructionsPage> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  static const List<_InstructionSlide> _slides = [
    _InstructionSlide(
      imageAsset: 'assets/images/log.jpg',
      imageHeight: 250,
      title: 'Step 1: Registration and Login',
      description:
          'Step 1: Create a new account or log in to your existing account.',
    ),
    _InstructionSlide(
      imageAsset: 'assets/images/home.jpg',
      imageHeight: 250,
      title: 'Step 2: Home Page',
      description:
          'Step 2: Once logged in, navigate to the cane profile and choose the preferences that best suit the cane user.',
    ),
    _InstructionSlide(
      imageAsset: 'assets/images/gps.jpg',
      imageHeight: 260,
      title: 'Track with GPS Map',
      description:
          'Step 3: Access the map to track the cane users current location',
    ),
  ];

  bool get _isLastSlide => _currentIndex == _slides.length - 1;
  bool get _isFirstSlide => _currentIndex == 0;

  void _handleNext() {
    if (_isLastSlide) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const RegisterPage()),
      );
      return;
    }

    _pageController.nextPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  void _handlePrevious() {
    if (_isFirstSlide) return;
    _pageController.previousPage(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0B5D3B);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F9F6),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: darkGreen,
        elevation: 0,
        title: const Text(
          'Instructions Guide',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            children: [
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _slides.length,
                  onPageChanged: (index) {
                    setState(() => _currentIndex = index);
                  },
                  itemBuilder: (context, index) {
                    return _InstructionCard(slide: _slides[index]);
                  },
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(_slides.length, (index) {
                  final active = index == _currentIndex;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: active ? 22 : 8,
                    height: 8,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(
                      color: active ? darkGreen : darkGreen.withOpacity(0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isFirstSlide ? null : _handlePrevious,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: darkGreen,
                        side: BorderSide(
                          color: _isFirstSlide
                              ? darkGreen.withOpacity(0.25)
                              : darkGreen,
                        ),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Previous',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _handleNext,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: darkGreen,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: Text(
                        _isLastSlide ? 'Done' : 'Next',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InstructionCard extends StatelessWidget {
  const _InstructionCard({required this.slide});

  final _InstructionSlide slide;

  @override
  Widget build(BuildContext context) {
    const darkGreen = Color(0xFF0B5D3B);

    return Card(
      elevation: 1.5,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (slide.imageAsset != null)
              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.asset(
                  slide.imageAsset!,
                  width: slide.imageWidth ?? double.infinity,
                  height: slide.imageHeight ?? 190,
                  fit: slide.imageFit,
                ),
              )
            else
              Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: darkGreen.withOpacity(0.10),
                ),
                child: Icon(slide.icon, size: 42, color: darkGreen),
              ),
            const SizedBox(height: 24),
            Text(
              slide.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: darkGreen,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              slide.description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InstructionSlide {
  const _InstructionSlide({
    this.icon = Icons.info_outline,
    this.imageAsset,
    this.imageWidth,
    this.imageHeight,
    this.imageFit = BoxFit.cover,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String? imageAsset;
  final double? imageWidth;
  final double? imageHeight;
  final BoxFit imageFit;
  final String title;
  final String description;
}
