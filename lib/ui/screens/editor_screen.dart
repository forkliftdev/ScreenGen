import 'package:flutter/material.dart';
import '../../models/screenshot_config.dart';
import '../widgets/canvas_preview.dart';
import '../widgets/export_toolbar.dart';
import '../widgets/frame_controls.dart';
import '../widgets/gradient_controls.dart';
import '../widgets/template_controls.dart';
import '../widgets/text_controls.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  late ScreenshotConfig _config;
  final GlobalKey _boundaryKey = GlobalKey();
  int _selectedTab = 0;

  @override
  void initState() {
    super.initState();
    _config = ScreenshotConfig();
  }

  void _updateConfig(ScreenshotConfig newConfig) {
    setState(() => _config = newConfig);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Column(
        children: [
          // Top Bar
          ExportToolbar(
            config: _config,
            boundaryKey: _boundaryKey,
            onConfigChanged: _updateConfig,
          ),

          // Main Workspace
          Expanded(
            child: Row(
              children: [
                // Left Control Panel Sidebar
                Container(
                  width: 400,
                  decoration: const BoxDecoration(
                    color: Color(0xFF0F172A),
                    border: Border(
                      right: BorderSide(color: Colors.white10, width: 1),
                    ),
                  ),
                  child: Column(
                    children: [
                      // Sidebar Navigation Tabs
                      Container(
                        color: const Color(0xFF020617),
                        child: Row(
                          children: [
                            _buildTabButton(0, 'Presets', Icons.bookmark_outlined),
                            _buildTabButton(1, 'Background', Icons.gradient),
                            _buildTabButton(2, 'Text', Icons.text_fields),
                            _buildTabButton(3, 'Frame', Icons.crop_portrait),
                          ],
                        ),
                      ),

                      // Tab Contents
                      Expanded(
                        child: Material(
                          type: MaterialType.transparency,
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(20),
                            child: IndexedStack(
                              index: _selectedTab,
                              children: [
                                TemplateControls(
                                  config: _config,
                                  onConfigChanged: _updateConfig,
                                ),
                                GradientControls(
                                  config: _config,
                                  onConfigChanged: _updateConfig,
                                ),
                                TextControls(
                                  config: _config,
                                  onConfigChanged: _updateConfig,
                                ),
                                FrameControls(
                                  config: _config,
                                  onConfigChanged: _updateConfig,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // Center Live Studio Canvas
                Expanded(
                  child: Container(
                    color: const Color(0xFF020617),
                    child: CanvasPreview(
                      config: _config,
                      boundaryKey: _boundaryKey,
                      onConfigChanged: _updateConfig,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, String title, IconData icon) {
    final isSelected = _selectedTab == index;

    return Expanded(
      child: Material(
        color: isSelected ? const Color(0xFF0F172A) : Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedTab = index),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: isSelected ? Colors.blueAccent : Colors.transparent,
                  width: 2,
                ),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.blueAccent : Colors.white54,
                ),
                const SizedBox(height: 4),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.white54,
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
