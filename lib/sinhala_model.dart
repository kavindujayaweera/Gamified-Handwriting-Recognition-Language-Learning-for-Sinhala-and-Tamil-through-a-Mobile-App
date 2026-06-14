import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:image/image.dart' as img;
import 'dart:typed_data';
import 'package:tflite_flutter/tflite_flutter.dart';

class SinhalaModelPage extends StatelessWidget {
  const SinhalaModelPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const DrawingCanvasScreen();
  }
}

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AI Handwriting Recognition',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6366F1),
          brightness: Brightness.light,
        ),
        fontFamily: 'Roboto',
      ),
      home: const DrawingCanvasScreen(),
    );
  }
}

class DrawingCanvasScreen extends StatefulWidget {
  const DrawingCanvasScreen({super.key});

  @override
  State<DrawingCanvasScreen> createState() => _DrawingCanvasScreenState();
}

class _DrawingCanvasScreenState extends State<DrawingCanvasScreen>
    with TickerProviderStateMixin {
  final List<Offset?> _points = [];
  String _predictionResult = "✍️ Draw a letter to get started...";
  final GlobalKey _repaintBoundaryKey = GlobalKey();
  final GlobalKey _drawingGestureDetectorKey = GlobalKey();

  Interpreter? _interpreter;
  List<String>? _labels;
  bool _isRecognizing = false;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final int _inputSize = 224;
  final int _inputChannels = 3;

  int _marks = 0; // 🎯 Marks (0–100)
  String _predictedChar = ""; // 🎯 Recognized letter

  @override
  void initState() {
    super.initState();
    _loadModel();

    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _pulseController.repeat(reverse: true);
  }

  Future<void> _loadModel() async {
    try {
      _interpreter =
          await Interpreter.fromAsset('assets/sinhala_model_unquant.tflite');
      final String labelsData = await DefaultAssetBundle.of(context)
          .loadString('assets/sinhala_labels.txt');
      _labels = labelsData
          .split('\n')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      setState(() {
        _predictionResult = "🚀 Model loaded! Ready to recognize...";
      });
    } catch (e) {
      setState(() {
        _predictionResult = "❌ Failed to load the model.";
      });
    }
  }

  @override
  void dispose() {
    _interpreter?.close();
    _pulseController.dispose();
    super.dispose();
  }

  void _clearCanvas() {
    setState(() {
      _points.clear();
      _predictionResult = "✍️ Draw a letter to get started...";
      _marks = 0;
      _predictedChar = "";
    });
  }

  Future<void> _recognizeDrawing() async {
    if (_interpreter == null || _labels == null) {
      setState(() {
        _predictionResult = "❌ Model not loaded.";
      });
      return;
    }

    setState(() {
      _predictionResult = "🔍 Recognizing...";
      _isRecognizing = true;
    });

    await Future.delayed(const Duration(milliseconds: 500));

    RenderRepaintBoundary boundary = _repaintBoundaryKey.currentContext!
        .findRenderObject() as RenderRepaintBoundary;
    ui.Image image = await boundary.toImage(pixelRatio: 1.0);

    ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
    if (byteData == null) {
      setState(() {
        _predictionResult = "❌ Failed to capture the image.";
        _isRecognizing = false;
      });
      return;
    }

    Uint8List pngBytes = byteData.buffer.asUint8List();
    img.Image? originalImage = img.decodePng(pngBytes);

    if (originalImage == null) {
      setState(() {
        _predictionResult = "❌ Failed to decode the image.";
        _isRecognizing = false;
      });
      return;
    }

    img.Image resizedImage =
        img.copyResize(originalImage, width: _inputSize, height: _inputSize);

    img.Image processedImage = resizedImage;

    List<List<List<List<double>>>> input = List.generate(
      1,
      (batchIndex) => List.generate(
        _inputSize,
        (y) => List.generate(
          _inputSize,
          (x) => List.generate(
            _inputChannels,
            (c) {
              final p = processedImage.getPixel(x, y);
              double pixelValue;

              if (_inputChannels == 1) {
                pixelValue = p.r.toDouble();
              } else {
                if (c == 0) {
                  pixelValue = p.r.toDouble();
                } else if (c == 1) {
                  pixelValue = p.g.toDouble();
                } else {
                  pixelValue = p.b.toDouble();
                }
              }
              return (pixelValue / 127.5) - 1.0;
            },
          ),
        ),
      ),
    );

    List<List<double>> output =
        List.filled(1, List.filled(_labels!.length, 0.0));
    try {
      _interpreter?.run(input, output);
    } catch (e) {
      setState(() {
        _predictionResult = "❌ Recognition error.";
        _isRecognizing = false;
      });
      return;
    }

    int predictedIndex = 0;
    double maxConfidence = 0;
    for (int i = 0; i < output[0].length; i++) {
      if (output[0][i] > maxConfidence) {
        maxConfidence = output[0][i];
        predictedIndex = i;
      }
    }

    _predictedChar = _labels![predictedIndex];
    _marks = (maxConfidence * 100).round();

    setState(() {
      _predictionResult =
          "✨ Recognized: '$_predictedChar' | Marks: $_marks / 100";
      _isRecognizing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              colorScheme.primary.withOpacity(0.1),
              colorScheme.surface,
              colorScheme.secondary.withOpacity(0.05),
            ],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                // Header
                Container(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colorScheme.primary.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Icon(
                          Icons.edit_note,
                          size: 32,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'AI Handwriting Recognition',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      Text(
                        'Write any letter and let AI recognize it',
                        style: TextStyle(
                          fontSize: 14,
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Drawing Canvas
                Expanded(
                  flex: 3,
                  child: Center(
                    child: AnimatedBuilder(
                      animation: _pulseAnimation,
                      builder: (context, child) {
                        return Transform.scale(
                          scale: _points.isEmpty ? _pulseAnimation.value : 1.0,
                          child: Container(
                            width: 320,
                            height: 320,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white,
                                  Colors.grey.shade50,
                                ],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: colorScheme.primary.withOpacity(0.1),
                                  blurRadius: 20,
                                  offset: const Offset(0, 10),
                                ),
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                              border: Border.all(
                                color: colorScheme.outline.withOpacity(0.2),
                                width: 2,
                              ),
                            ),
                            child: RepaintBoundary(
                              key: _repaintBoundaryKey,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(22),
                                child: Container(
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                  ),
                                  child: GestureDetector(
                                    key: _drawingGestureDetectorKey,
                                    onPanUpdate: (details) {
                                      setState(() {
                                        RenderBox renderBox =
                                            _drawingGestureDetectorKey
                                                    .currentContext!
                                                    .findRenderObject()
                                                as RenderBox;
                                        Offset localPosition =
                                            renderBox.globalToLocal(
                                                details.globalPosition);

                                        if (localPosition.dx >= 0 &&
                                            localPosition.dy >= 0 &&
                                            localPosition.dx <=
                                                renderBox.size.width &&
                                            localPosition.dy <=
                                                renderBox.size.height) {
                                          _points.add(localPosition);
                                        }
                                      });
                                    },
                                    onPanStart: (details) {
                                      setState(() {
                                        RenderBox renderBox =
                                            _drawingGestureDetectorKey
                                                    .currentContext!
                                                    .findRenderObject()
                                                as RenderBox;
                                        Offset localPosition =
                                            renderBox.globalToLocal(
                                                details.globalPosition);

                                        if (localPosition.dx >= 0 &&
                                            localPosition.dy >= 0 &&
                                            localPosition.dx <=
                                                renderBox.size.width &&
                                            localPosition.dy <=
                                                renderBox.size.height) {
                                          _points.add(localPosition);
                                        }
                                      });
                                    },
                                    onPanEnd: (details) {
                                      _points.add(null);
                                    },
                                    child: SizedBox(
                                      width: double.infinity,
                                      height: double.infinity,
                                      child: CustomPaint(
                                        painter: EnhancedDrawingPainter(
                                          points: _points,
                                          primaryColor: colorScheme.primary,
                                        ),
                                        size: Size.infinite,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                // Result Display with Marks Circle
                Expanded(
                  flex: 2,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_marks > 0)
                        SizedBox(
                          width: 120,
                          height: 120,
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              CircularProgressIndicator(
                                value: _marks / 100,
                                strokeWidth: 10,
                                backgroundColor:
                                    colorScheme.primary.withOpacity(0.2),
                                valueColor: AlwaysStoppedAnimation<Color>(
                                    colorScheme.primary),
                              ),
                              Center(
                                child: Text(
                                  "$_marks%",
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 16),
                      Text(
                        _isRecognizing ? "⏳ Processing..." : _predictionResult,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Action Buttons
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [
                              Colors.red.shade400,
                              Colors.red.shade500,
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.red.withOpacity(0.3),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _clearCanvas,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.clear_all, color: Colors.white),
                              SizedBox(width: 8),
                              Text(
                                'Clear',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Container(
                        height: 56,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [
                              colorScheme.primary,
                              colorScheme.primary.withOpacity(0.8),
                            ],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: colorScheme.primary.withOpacity(0.4),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed: _points.isNotEmpty && !_isRecognizing
                              ? _recognizeDrawing
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                _isRecognizing
                                    ? Icons.hourglass_empty
                                    : Icons.psychology,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                _isRecognizing ? 'Processing...' : 'Recognize',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ],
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
      ),
    );
  }
}

class EnhancedDrawingPainter extends CustomPainter {
  final List<Offset?> points;
  final Color primaryColor;

  EnhancedDrawingPainter({
    required this.points,
    required this.primaryColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()
      ..color = primaryColor
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 5.0
      ..style = PaintingStyle.stroke;

    Path path = Path();
    for (int i = 0; i < points.length; i++) {
      if (points[i] != null) {
        if (i == 0 || (i > 0 && points[i - 1] == null)) {
          path.moveTo(points[i]!.dx, points[i]!.dy);
        } else {
          path.lineTo(points[i]!.dx, points[i]!.dy);
        }
      } else {
        canvas.drawPath(path, paint);
        path = Path();
      }
    }

    if (path.getBounds().width > 0 || path.getBounds().height > 0) {
      canvas.drawPath(path, paint);
    }

    if (points.isEmpty) {
      final textPainter = TextPainter(
        text: TextSpan(
          text: '✍️ Draw a letter here',
          style: TextStyle(
            color: Colors.grey.shade400,
            fontSize: 16,
            fontWeight: FontWeight.w400,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout();
      textPainter.paint(
        canvas,
        Offset(
          (size.width - textPainter.width) / 2,
          (size.height - textPainter.height) / 2,
        ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}
