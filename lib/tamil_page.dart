import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'tamil_model.dart';

class TamilPage extends StatefulWidget {
  const TamilPage({super.key});

  @override
  State<TamilPage> createState() => _TamilPageState();
}

class _TamilPageState extends State<TamilPage> with TickerProviderStateMixin {
  static const List<String> tamilLetters = ['அ', 'இ', 'உ', 'எ', 'ஓ'];

  // Audio file names corresponding to each Tamil letter
  static const List<String> audioFiles = [
    'sounds/1.mp3', // Sound for 'அ'
    'sounds/2.mp3', // Sound for 'இ'
    'sounds/3.mp3', // Sound for 'உ'
    'sounds/4.mp3', // Sound for 'எ'
    'sounds/5.mp3', // Sound for 'ஓ'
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

  // Different colors for each letter
  final List<Color> letterColors = [
    Colors.red, // For 'அ'
    Colors.blue, // For 'இ'
    Colors.green, // For 'உ'
    Colors.orange, // For 'எ'
    Colors.purple, // For 'ஓ'
  ];

  // Letter descriptions
  final List<String> letterDescriptions = [
    'This is the first vowel "அ" (A) in Tamil alphabet. It is the foundation of Tamil script.',
    'This is the vowel "இ" (I) in Tamil alphabet. Used in many common Tamil words.',
    'This is the vowel "உ" (U) in Tamil alphabet. An essential vowel in Tamil language.',
    'This is the vowel "எ" (E) in Tamil alphabet. Found in numerous Tamil expressions.',
    'This is the vowel "ஓ" (O) in Tamil alphabet. Completes the basic vowel series.',
  ];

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
      begin: const Offset(1.0, 0.0),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeInOut,
    ));

    _scaleAnimation = Tween<double>(
      begin: 0.5,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _scaleController,
      curve: Curves.elasticOut,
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
    _slideController.forward();
    _scaleController.forward();
  }

  void _hideLetterDetail() {
    _slideController.reverse().then((_) {
      setState(() {
        showLetterDetail = false;
        selectedLetterIndex = null;
      });
    });
    _scaleController.reset();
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
              // Main Tamil Letters Screen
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
              'Tamil',
              style: TextStyle(
                fontSize: 80,
                color: Colors.white,
                fontFamily: 'Lobster',
              ),
            ),
          ),
        ),
        const SizedBox(height: 40),
        Wrap(
          spacing: 30,
          runSpacing: 30,
          alignment: WrapAlignment.center,
          children: List.generate(
            tamilLetters.length,
            (index) => _buildLetterButton(
                context, tamilLetters[index], audioFiles[index], index),
          ),
        ),
        // --- අලුතින් එකතු කළ බොත්තම ---
        const SizedBox(height: 40), // බොත්තමට ඉහළින් ඉඩක්
        ElevatedButton(
          onPressed: () {
            // ⭐️ මෙන්න නිවැරදි Navigation කේතය: TamilModelPage වෙත යන්න
            Navigator.push(
              context,
              MaterialPageRoute(
                // TamilModelPage යනු tamil_model.dart ගොනුවේ ඔබ විසින් සාදන ලද wrapper class එකයි.
                builder: (context) => const TamilModelPage(),
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor:
                Colors.indigo.withOpacity(0.8), // බොත්තමේ පසුබිම් වර්ණය
            foregroundColor: Colors.white, // බොත්තමේ අකුරු වර්ණය
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            elevation: 10, // බොත්තමේ සෙවනැල්ල
          ),
          child: const Text(
            'Letters Drawing', // බොත්තමේ පෙන්වන අකුරු
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(height: 20), // බොත්තමට පහළින් ඉඩක්
        // --- අලුතින් එකතු කළ බොත්තම අවසන් ---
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
                    'Tamil Letter: ${tamilLetters[selectedLetterIndex!]}',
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
                                tamilLetters[selectedLetterIndex!],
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

                    // Sound Play Button - FIXED VERSION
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
      duration: Duration(milliseconds: 500 + (index * 100)),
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

// Custom Animated Button Widget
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
                              color: Colors.white,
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
