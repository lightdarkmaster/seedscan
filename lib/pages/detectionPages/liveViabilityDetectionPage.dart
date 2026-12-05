import 'dart:async';
import 'dart:convert';
import 'package:camera/camera.dart';
import 'package:flutter_vision/flutter_vision.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:seedscan2/data/database_helper.dart';
import 'package:seedscan2/pages/detectionPages/historyPage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:screenshot/screenshot.dart';
import 'package:seedscan2/settings/app_settings.dart';
import 'package:seedscan2/theme/app_theme.dart';
import 'package:seedscan2/widgets/app_ui.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({super.key});

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage> {
  late List<CameraDescription> cameras;
  ScreenshotController screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    return const Placeholder();
  }
}

class YoloVideo extends StatefulWidget {
  const YoloVideo({super.key});

  @override
  State<YoloVideo> createState() => _YoloVideoState();
}

class _YoloVideoState extends State<YoloVideo> with WidgetsBindingObserver {
  late CameraController controller;
  late FlutterVision vision;
  late List<Map<String, dynamic>> yoloResults;
  final DatabaseHelper dbHelper = DatabaseHelper();

  CameraImage? cameraImage;
  bool isLoaded = false;
  bool isDetecting = false;
  late final AppSettings _settings;

  List<ModelReading> history = [];

  Future<void> saveHistoryToStorage() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String> jsonList =
        history.map((entry) => jsonEncode(entry.toJson())).toList();
    await prefs.setStringList('history', jsonList);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings = context.read<AppSettings>();
    //loadHistoryFromStorage(); // Load saved history
    loadHistory();
    init();
  }

  Future<void> loadHistoryFromStorage() async {
    final fetchedHistory = await dbHelper.fetchReadings();
    setState(() {
      history = fetchedHistory;
    });
  }

  Future<void> loadHistory() async {
    List<ModelReading> savedReadings = await DatabaseHelper().fetchReadings();
    setState(() {
      history = savedReadings;
    });
  }

  Future<void> init() async {
    List<CameraDescription> cameras = await availableCameras();
    vision = FlutterVision();
    controller = CameraController(cameras[0], ResolutionPreset.high);
    await controller.initialize();

    // Load YOLO model
    await loadYoloModel();

    setState(() {
      isLoaded = true;
      isDetecting = false;
      yoloResults = [];
    });
  }

  Future<void> loadYoloModel() async {
    await vision.loadYoloModel(
      labels: 'assets/models/vLabels.txt',
      modelPath:
          'assets/models/cornViabilityFinal32.tflite', //V-Final103M.tflite
      modelVersion: "yolov8",
      numThreads: 1,
      useGpu: false,
    );
  }

  Future<void> startDetection() async {
    if (isDetecting) return;
    setState(() {
      isDetecting = true;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            SizedBox(width: 10),
            Expanded(child: Text("Detection Starting!")),
          ],
        ),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.transparent,
      ),
    );

    await controller.startImageStream((image) async {
      if (!isDetecting) return;
      cameraImage = image;
      await yoloOnFrame(image);
    });
  }

  Future<void> stopDetection() async {
    setState(() {
      isDetecting = false;
      yoloResults.clear();
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: const [
            SizedBox(width: 10),
            Expanded(child: Text("Detection Finished!")),
          ],
        ),
        duration: const Duration(seconds: 3),
        backgroundColor: Colors.transparent,
      ),
    );
    await controller.stopImageStream();
  }

  void handleButtonPress() async {
    if (isDetecting) {
      await stopDetection();
    } else {
      await startDetection();
      // Schedule automatic stop after the duration chosen in Settings.
      Timer(Duration(seconds: _settings.scanDurationSeconds), () async {
        if (isDetecting) {
          await stopDetection();
        }
      });
    }
  }

  Future<void> yoloOnFrame(CameraImage cameraImage) async {
    final threshold = _settings.confidenceThreshold;
    final result = await vision.yoloOnFrame(
      bytesList: cameraImage.planes.map((plane) => plane.bytes).toList(),
      imageHeight: cameraImage.height,
      imageWidth: cameraImage.width,
      iouThreshold: 0.5,
      confThreshold: threshold,
      classThreshold: threshold,
    );
    if (result.isNotEmpty) {
      setState(() {
        yoloResults = result;
      });
    }
  }

  Future<void> saveDetectionResults() async {
    Map<String, int> labelCounts = getLabelCounts();

    // Create a new ModelReading object (id is not needed yet)
    final reading = ModelReading(
      id: 0, // Temporary id, will be updated after inserting into DB
      labelCounts: labelCounts,
      timestamp: DateTime.now(),
    );

    // Save to history (memory)
    setState(() {
      history.add(reading); // This is storing in-memory, without the id
    });

    // Save to SQLite and get the inserted id
    final insertedId = await dbHelper
        .insertReading(reading); // Assume insertReading returns the id

    // Update the reading object with the assigned id
    setState(() {
      reading.id = insertedId;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Image.asset(
              'assets/images/success.gif',
              height: 40,
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text("Detection results saved to history!"),
            ),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: Colors.green,
      ),
    );
  }

  Map<String, int> getLabelCounts() {
    Map<String, int> labelCounts = {};
    for (var result in yoloResults) {
      String label = result['tag'];
      labelCounts[label] = (labelCounts[label] ?? 0) + 1;
    }
    return labelCounts;
  }

  int getEstimatedHarvest() {
    int viableCount = 0;

    for (var result in yoloResults) {
      String label = result['tag'];
      if (label == 'Viable') {
        viableCount++;
      }
    }

    return viableCount * 2; // Each viable seed counts as 2
  }

  @override
  void dispose() async {
    await saveHistoryToStorage(); // Save history before exiting
    if (isDetecting) {
      await stopDetection();
    }
    WidgetsBinding.instance.removeObserver(this);
    await controller.dispose();
    await vision.closeYoloModel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Size screenSize = MediaQuery.of(context).size;

    if (!isLoaded) {
      return Scaffold(
        body: AppBackground(
          child: const Center(
            child: GlassPanel(
              padding: EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading detection model...'),
                ],
              ),
            ),
          ),
        ),
      );
    }

    Map<String, int> labelCounts = getLabelCounts();
    int estimatedHarvest = getEstimatedHarvest();

    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          AspectRatio(
            aspectRatio: controller.value.aspectRatio,
            child: CameraPreview(controller),
          ),
          ...displayBoxesAroundRecognizedObjects(screenSize),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * 0.6,
                  ),
                  child: SingleChildScrollView(
                    child: GlassPanel(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 22,
                      child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.maybePop(context),
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Back',
                          ),
                          const SizedBox(width: 4),
                          const Expanded(
                            child: Text(
                              'Corn Viability Detection',
                              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: (isDetecting ? Colors.red : AppColors.leafGreen).withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              isDetecting ? 'LIVE' : 'READY',
                              style: TextStyle(
                                color: isDetecting ? Colors.red : AppColors.leafGreen,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _StatChip(label: 'Viable', value: '${labelCounts['Viable'] ?? 0}', color: AppColors.success),
                          _StatChip(label: 'Less viable', value: '${labelCounts['Less-Viable'] ?? 0}', color: AppColors.warning),
                          _StatChip(label: 'Non-viable', value: '${labelCounts['Non-Viable'] ?? 0}', color: AppColors.danger),
                          _StatChip(label: 'Est. harvest', value: '$estimatedHarvest', color: AppColors.leafGreen),
                        ],
                      ),
                      const SizedBox(height: 12),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final textScale =
                              MediaQuery.textScalerOf(context).scale(1);
                          final stacked = textScale > 1.3 ||
                              constraints.maxWidth < 300;
                          final buttonWidth = stacked
                              ? constraints.maxWidth
                              : (constraints.maxWidth - 10) / 2;
                          return Wrap(
                            spacing: 10,
                            runSpacing: 10,
                            children: [
                              SizedBox(
                                width: buttonWidth,
                                child: ElevatedButton.icon(
                                  onPressed: saveDetectionResults,
                                  icon: const Icon(Icons.save_outlined),
                                  label: const Text('Save'),
                                ),
                              ),
                              SizedBox(
                                width: buttonWidth,
                                child: OutlinedButton.icon(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            const HistoryPage(),
                                      ),
                                    );
                                  },
                                  icon: const Icon(Icons.history_rounded),
                                  label: const Text('History'),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                    ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: SafeArea(
              top: false,
              child: Center(
              child: GestureDetector(
                onTap: handleButtonPress,
                child: Container(
                  height: 72,
                  width: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: LinearGradient(
                      colors: isDetecting
                          ? [const Color(0xFFE05A5A), const Color(0xFFB83A3A)]
                          : [const Color(0xFF9BE15D), const Color(0xFF4CAF50)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: (isDetecting ? Colors.red : AppColors.leafGreen).withValues(alpha: 0.35),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                  child: Icon(
                    isDetecting ? Icons.stop_rounded : Icons.play_arrow_rounded,
                    color: Colors.white,
                    size: 34,
                  ),
                ),
              ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> displayBoxesAroundRecognizedObjects(Size screen) {
    if (yoloResults.isEmpty || cameraImage == null) return [];

    double factorX = screen.width / cameraImage!.height;
    double factorY = screen.height / cameraImage!.width;

    Map<String, Color> labelColors = {
      'viable': Colors.green,
      'less-viable': Colors.blue,
      'non-viable': Colors.red,
    };

    return yoloResults.map((result) {
      double objectX = result["box"][0] * factorX;
      double objectY = result["box"][1] * factorY;
      double objectWidth = (result["box"][2] - result["box"][0]) * factorX;
      double objectHeight = (result["box"][3] - result["box"][1]) * factorY;

      String label = result['tag'];
      Color boxColor = labelColors[label.toLowerCase()] ?? Colors.grey;

      return Stack(
        children: [
          Positioned(
            left: objectX,
            top: objectY - 20,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4.0, vertical: 2.0),
              color: boxColor.withValues(alpha: 0.7),
              child: Text(
                "$label ${(result['box'][4] * 100).toStringAsFixed(1)}%",
                style: const TextStyle(color: Colors.white, fontSize: 10.0),
              ),
            ),
          ),
          Positioned(
            left: objectX,
            top: objectY,
            width: objectWidth,
            height: objectHeight,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: const BorderRadius.all(Radius.circular(2.0)),
                border: Border.all(color: boxColor, width: 1.0),
              ),
            ),
          ),
        ],
      );
    }).toList();
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.label, required this.value, required this.color});
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 11, color: color, fontWeight: FontWeight.w600)),
          const SizedBox(height: 2),
          Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class ModelReading {
  int id;
  final Map<String, int> labelCounts;
  final DateTime timestamp;

  ModelReading({
    required this.id,
    required this.labelCounts,
    required this.timestamp,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id, // Include id in the JSON serialization
      'labelCounts': jsonEncode(labelCounts), // Convert map to JSON string
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory ModelReading.fromJson(Map<String, dynamic> json) {
    try {
      final decodedLabelCounts =
          jsonDecode(json['labelCounts']) as Map<String, dynamic>;
      final labelCountsMap = decodedLabelCounts.map(
        (key, value) => MapEntry(key, int.parse(value.toString())),
      );

      return ModelReading(
        id: json['id'], // Extract the id from the database
        labelCounts: labelCountsMap,
        timestamp: DateTime.parse(json['timestamp']),
      );
    } catch (e) {
      print("Error decoding labelCounts: $e");
      final fallback = <String, int>{};
      final rawLabelCounts = json['labelCounts'] as String;
      rawLabelCounts
          .substring(1, rawLabelCounts.length - 1) // Remove surrounding braces
          .split(',') // Split by commas
          .forEach((entry) {
        final keyValue = entry.split('=');
        if (keyValue.length == 2) {
          fallback[keyValue[0].trim()] = int.tryParse(keyValue[1].trim()) ?? 0;
        }
      });

      return ModelReading(
        id: json['id'], // Extract the id from the database
        labelCounts: fallback,
        timestamp: DateTime.parse(json['timestamp']),
      );
    }
  }

  // Safely calculate estimated harvest
  int calculateEstimatedHarvest() {
    final viableCount =
        labelCounts['Viable'] ?? 0; // Default to 0 if 'Viable' is null
    return viableCount * 2;
  }
}
