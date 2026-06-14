import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'sinhala_model.dart';

class SinhalaPage extends StatefulWidget {
  const SinhalaPage({super.key});

  @override
  State<SinhalaPage> createState() => _SinhalaPageState();
}

class _SinhalaPageState extends State<SinhalaPage>
    with TickerProviderStateMixin {
  static const List<String> sinhalaLetters = ['අ', 'ඉ', 'උ', 'එ', 'ඔ'];

  // Audio file names corresponding to each Sinhala letter
  static const List<String> audioFiles = [
    'sounds/1.mp3', // Sound for 'අ'
    'sounds/2.mp3', // Sound for 'ඉ'
    'sounds/3.mp3', // Sound for 'උ'
    'sounds/4.mp3', // Sound for 'එ'
    'sounds/5.mp3', // Sound for 'ඔ'
  ];

  // Different colors for each letter (customized for Sinhala letters)
  final List<Color> letterColors = [
    Colors.red.shade700, // For 'අ'
    Colors.blue.shade700, // For 'ඉ'
    Colors.green.shade700, // For 'උ'
    Colors.orange.shade700, // For 'එ'
    Colors.purple.shade700, // For 'ඔ'
  ];

  // Letter descriptions (PLACEHOLDER - PLEASE CUSTOMIZE THESE!)
  final List<String> letterDescriptions = [
    'This is the first vowel "අ" (A) in the Sinhala alphabet. It is a fundamental sound.',
    'This is the vowel "ඉ" (I) in the Sinhala alphabet. Used in many common Sinhala words.',
    'This is the vowel "උ" (U) in the Sinhala alphabet. An essential vowel sound.',
    'This is the vowel "එ" (E) in the Sinhala alphabet. Found in numerous Sinhala expressions.',
    'This is the vowel "ඔ" (O) in the Sinhala alphabet. A significant vowel in the language.',
  ];

  final AudioPlayer _audioPlayer = AudioPlayer();

  // Screen state management
  int? selectedLetterIndex;
  bool showLetterDetail = false;
  bool _isPlayingSound = false; // New variable to track sound playing state

  // Animation controllers
  late AnimationController _slideController;
  late AnimationController _scaleController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(1.0, 0.0), // Starts off-screen to the right
      end: Offset.zero, // Slides to its original position
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5, // Starts smaller
      end: 1.0, // Grows to full size
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut, // Gives a bouncy effect
    ));
  }

  @override
  void dispose() {
    _audioPlayer.dispose();
    _slideController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _playSound(String audioPath) async {
    try {
      setState(() {
        _isPlayingSound = true;
      });
      await _audioPlayer.play(AssetSource(audioPath));

      // Add a small delay to let the sound play before transitioning
      await Future.delayed(const Duration(milliseconds: 800));

      setState(() {
        _isPlayingSound = false;
      });
    } catch (e) {
      print('Error playing sound: $e');
      setState(() {
        _isPlayingSound = false;
      });
    }
  }

  // Modified function to handle sound and navigation
  Future<void> _handleLetterTap(int index) async {
    if (_isPlayingSound) return; // Prevent multiple taps while sound is playing

    // Play sound first
    await _playSound(audioFiles[index]);

    // Then show detail page
    _showLetterDetail(index);
  }

  void _showLetterDetail(int index) {
    setState(() {
      selectedLetterIndex = index;
      showLetterDetail = true;
    });
    _slideController.forward(); // Start slide-in animation
    _scaleController.forward(); // Start scale-in animation
  }

  void _hideLetterDetail() {
    _slideController.reverse().then((_) {
      setState(() {
        showLetterDetail = false;
        selectedLetterIndex = null;
      });
    });
    _scaleController.reset(); // Reset scale animation for next time
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/writebot1.png'), // background image
            fit: BoxFit.cover,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Main Sinhala Letters Screen
              if (!showLetterDetail) _buildMainScreen(),

              // Letter Detail Screen (slides in from right)
              if (showLetterDetail) _buildDetailScreen(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMainScreen() {
    return Column(
      children: [
        const SizedBox(height: 20),
        Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.8),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Text(
              'Sinhala',
              style: TextStyle(
                fontSize: 80,
                color: Colors.white,
                fontFamily: 'Lobster',
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Expanded(
          // Use Expanded to allow the Wrap to take available space
          child: SingleChildScrollView(
            // Add SingleChildScrollView for long lists
            child: Wrap(
              spacing: 30,
              runSpacing: 30,
              alignment: WrapAlignment.center,
              children: List.generate(
                sinhalaLetters.length,
                (index) => _buildLetterButton(
                    context, sinhalaLetters[index], audioFiles[index], index),
              ),
            ),
          ),
        ),
        const SizedBox(height: 40), // Add some space above the new button
        ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) =>
                    const SinhalaModelPage(), // sinhala_model.dart page එකට යයි
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 5,
            shadowColor: Colors.black54,
          ),
          child: const Text(
            'Letters Drawing',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              fontFamily: 'Lobster',
            ),
          ),
        ),

        const SizedBox(height: 20), // Space at the bottom
      ],
    );
  }

  Widget _buildDetailScreen() {
    if (selectedLetterIndex == null) return const SizedBox();

    return SlideTransition(
      position: _slideAnimation,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              letterColors[selectedLetterIndex!].withOpacity(0.1),
              letterColors[selectedLetterIndex!].withOpacity(0.3),
            ],
          ),
        ),
        child: Column(
          children: [
            // Back Button
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  ElevatedButton(
                    onPressed: _hideLetterDetail,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Colors.black,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(
                      'Back',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Text(
                    'Sinhala Letter: ${sinhalaLetters[selectedLetterIndex!]}',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: letterColors[selectedLetterIndex!],
                    ),
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Animated Letter Display
                    AnimatedBuilder(
                      animation: _scaleAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _scaleAnimation.value,
                          child: Container(
                            width: 200,
                            height: 200,
                            decoration: BoxDecoration(
                              color: letterColors[selectedLetterIndex!],
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: letterColors[selectedLetterIndex!]
                                      .withOpacity(0.5),
                                  blurRadius: 20,
                                  spreadRadius: 5,
                                ),
                              ],
                            ),
                            child: Center(
                              child: Text(
                                sinhalaLetters[selectedLetterIndex!],
                                style: const TextStyle(
                                  fontSize: 100,
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Lobster',
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 40),

                    // Letter Description
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 32),
                      child: Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.9),
                          borderRadius: BorderRadius.circular(15),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Text(
                          letterDescriptions[selectedLetterIndex!],
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.black87,
                            height: 1.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),

                    const SizedBox(height: 40),

                    // Sound Play Button
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            letterColors[selectedLetterIndex!],
                            letterColors[selectedLetterIndex!].withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(25),
                        boxShadow: [
                          BoxShadow(
                            color: letterColors[selectedLetterIndex!]
                                .withOpacity(0.4),
                            blurRadius: 12,
                            spreadRadius: 1,
                            offset: const Offset(0, 4),
                          ),
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 8,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () =>
                              _playSound(audioFiles[selectedLetterIndex!]),
                          borderRadius: BorderRadius.circular(25),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 12,
                            ),
                            child: const Text(
                              'Play Sound',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLetterButton(
      BuildContext context, String letter, String audioPath, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: 1),
      duration: Duration(milliseconds: 500 + (index * 100)), // Staggered entry
      curve: Curves.elasticOut,
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            child: AnimatedButton(
              letter: letter,
              audioPath: audioPath,
              index: index,
              color: letterColors[index],
              isPlayingSound: _isPlayingSound, // Pass the playing state
              onPressed: () => _handleLetterTap(index), // Use new handler
            ),
          ),
        );
      },
    );
  }
}

// Custom Animated Button Widget (Copied from your TamilPage, adapted for reusability)
class AnimatedButton extends StatefulWidget {
  final String letter;
  final String audioPath;
  final int index;
  final Color color;
  final bool isPlayingSound; // New parameter
  final VoidCallback onPressed;

  const AnimatedButton({
    super.key,
    required this.letter,
    required this.audioPath,
    required this.index,
    required this.color,
    required this.isPlayingSound,
    required this.onPressed,
  });

  @override
  State<AnimatedButton> createState() => _AnimatedButtonState();
}

class _AnimatedButtonState extends State<AnimatedButton>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _rippleController;
  late AnimationController _glowController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _rippleAnimation;
  late Animation<double> _glowAnimation;

  bool _isHovered = false;
  bool _isPressed = false;

  @override
  void initState() {
    super.initState();

    // Pulse animation (continuous)
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(
      begin: 1.0,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));

    // Ripple animation (on tap)
    _rippleController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _rippleAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _rippleController,
      curve: Curves.easeOut,
    ));

    // Glow animation (on hover/press)
    _glowController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _glowAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _glowController,
      curve: Curves.easeOut,
    ));

    // Start continuous pulse
    _pulseController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _rippleController.dispose();
    _glowController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) {
    if (widget.isPlayingSound) return; // Don't respond if sound is playing

    setState(() {
      _isPressed = true;
    });
    _glowController.forward();
    _rippleController.forward();
  }

  void _onTapUp(TapUpDetails details) {
    if (widget.isPlayingSound) return; // Don't respond if sound is playing

    setState(() {
      _isPressed = false;
    });
    _glowController.reverse();

    // Call the actual onPressed callback
    widget.onPressed();
  }

  void _onTapCancel() {
    setState(() {
      _isPressed = false;
    });
    _glowController.reverse();
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) {
        if (widget.isPlayingSound) return;
        setState(() {
          _isHovered = true;
        });
        _glowController.forward();
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
        if (!_isPressed) {
          _glowController.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: Listenable.merge(
            [_pulseAnimation, _rippleAnimation, _glowAnimation]),
        builder: (context, child) {
          return Transform.scale(
            scale: _pulseAnimation.value * (_isPressed ? 0.95 : 1.0),
            child: GestureDetector(
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    // Base shadow
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                    // Glow effect
                    if (_glowAnimation.value > 0)
                      BoxShadow(
                        color: widget.color
                            .withOpacity(0.6 * _glowAnimation.value),
                        blurRadius: 20 * _glowAnimation.value,
                        spreadRadius: 3 * _glowAnimation.value,
                      ),
                    // Special glow when sound is playing
                    if (widget.isPlayingSound)
                      BoxShadow(
                        color: widget.color.withOpacity(0.8),
                        blurRadius: 25,
                        spreadRadius: 5,
                      ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Main button
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Colors.black.withOpacity(0.9),
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: widget.color.withOpacity(widget.isPlayingSound
                              ? 1.0
                              : 0.3 + (0.7 * _glowAnimation.value)),
                          width: widget.isPlayingSound
                              ? 3
                              : 1 + (2 * _glowAnimation.value),
                        ),
                      ),
                      child: Center(
                        child: ShaderMask(
                          shaderCallback: (bounds) => LinearGradient(
                            colors: [
                              Colors.white,
                              widget.color.withOpacity(0.8),
                            ],
                          ).createShader(bounds),
                          child: Text(
                            widget.letter,
                            style: TextStyle(
                              fontSize: 40 + (5 * _glowAnimation.value),
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Lobster',
                              color: Colors.white, // Color from ShaderMask
                            ),
                          ),
                        ),
                      ),
                    ),

                    // Ripple effect
                    if (_rippleAnimation.value > 0)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: widget.color.withOpacity(
                                (1 - _rippleAnimation.value) * 0.8,
                              ),
                              width: 2,
                            ),
                          ),
                          transform: Matrix4.identity()
                            ..scale(1 + (_rippleAnimation.value * 0.3)),
                        ),
                      ),

                    // Shine effect
                    if (_isHovered || _isPressed || widget.isPlayingSound)
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            gradient: LinearGradient(
                              begin: const Alignment(-1, -1),
                              end: const Alignment(1, 1),
                              colors: [
                                Colors.white.withOpacity(widget.isPlayingSound
                                    ? 0.3
                                    : 0.1 * _glowAnimation.value),
                                Colors.transparent,
                                widget.color.withOpacity(widget.isPlayingSound
                                    ? 0.3
                                    : 0.1 * _glowAnimation.value),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
