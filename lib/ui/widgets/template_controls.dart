import 'package:flutter/material.dart';
import '../../models/saved_template.dart';
import '../../models/screenshot_config.dart';
import '../../services/template_service.dart';

class TemplateControls extends StatefulWidget {
  final ScreenshotConfig config;
  final ValueChanged<ScreenshotConfig> onConfigChanged;

  const TemplateControls({
    super.key,
    required this.config,
    required this.onConfigChanged,
  });

  @override
  State<TemplateControls> createState() => _TemplateControlsState();
}

class _TemplateControlsState extends State<TemplateControls> {
  List<SavedTemplate> _userTemplates = [];
  bool _isLoading = true;
  String? _selectedTemplateId;

  @override
  void initState() {
    super.initState();
    _loadTemplates();
  }

  Future<void> _loadTemplates() async {
    setState(() => _isLoading = true);
    final userTemplates = await TemplateService.loadSavedTemplates();
    setState(() {
      _userTemplates = userTemplates;
      _isLoading = false;
    });
  }

  Future<void> _showSaveTemplateDialog() async {
    final controller = TextEditingController(
      text: 'My Preset (${DateTime.now().month}/${DateTime.now().day})',
    );

    final name = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF0F172A),
          title: const Row(
            children: [
              Icon(Icons.bookmark_add, color: Colors.blueAccent),
              SizedBox(width: 10),
              Text('Save Current Style Preset', style: TextStyle(color: Colors.white, fontSize: 16)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Save all text fonts, sizes, colors, offsets, frame radius, shadow, border, crop status bar, and gradient settings as a reusable template.',
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                autofocus: true,
                style: const TextStyle(color: Colors.white),
                decoration: const InputDecoration(
                  labelText: 'Preset Name',
                  hintText: 'e.g., App Store Times Serif',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(null),
              child: const Text('Cancel', style: TextStyle(color: Colors.white60)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent),
              onPressed: () => Navigator.of(context).pop(controller.text.trim()),
              child: const Text('Save Preset', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );

    if (name != null && name.isNotEmpty) {
      final newTemplate = TemplateService.configToTemplate(widget.config, name);
      final ok = await TemplateService.saveTemplate(newTemplate);
      if (ok) {
        await _loadTemplates();
        setState(() => _selectedTemplateId = newTemplate.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(Icons.check_circle, color: Colors.greenAccent),
                  const SizedBox(width: 12),
                  Text('Saved preset "$name"!'),
                ],
              ),
              backgroundColor: const Color(0xFF1E293B),
            ),
          );
        }
      }
    }
  }

  Future<void> _deleteTemplate(String id, String name) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0F172A),
        title: const Text('Delete Preset?', style: TextStyle(color: Colors.white)),
        content: Text('Are you sure you want to delete "$name"?', style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await TemplateService.deleteTemplate(id);
      await _loadTemplates();
      setState(() {
        if (_selectedTemplateId == id) _selectedTemplateId = null;
      });
    }
  }

  void _applyTemplate(SavedTemplate template) {
    final updatedConfig = TemplateService.applyTemplateToConfig(template, widget.config);
    widget.onConfigChanged(updatedConfig);
    setState(() => _selectedTemplateId = template.id);

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.auto_awesome, color: Colors.blueAccent),
            const SizedBox(width: 12),
            Text('Applied preset "${template.name}"!'),
          ],
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: const Color(0xFF1E293B),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final allTemplates = [
      ...SavedTemplate.builtInTemplates,
      ..._userTemplates,
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'PRESETS & TEMPLATES',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
            color: Colors.white60,
          ),
        ),
        const SizedBox(height: 16),

        // Save Current Settings Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: Colors.blueAccent,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            onPressed: _showSaveTemplateDialog,
            icon: const Icon(Icons.bookmark_add, size: 20),
            label: const Text(
              'Save Current Style as Preset',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
        ),

        const SizedBox(height: 24),

        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Saved & Built-In Presets',
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.white),
            ),
            if (_isLoading)
              const SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.blueAccent),
              ),
          ],
        ),
        const SizedBox(height: 8),

        // Template Items List
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: allTemplates.length,
          separatorBuilder: (context, index) => const SizedBox(height: 8),
          itemBuilder: (context, index) {
            final t = allTemplates[index];
            final isBuiltIn = t.id.startsWith('builtin_');
            final isSelected = _selectedTemplateId == t.id;

            return Container(
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.blueAccent.withValues(alpha: 0.15)
                    : const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? Colors.blueAccent : Colors.white10,
                  width: isSelected ? 1.5 : 1.0,
                ),
              ),
              child: Material(
                type: MaterialType.transparency,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                title: Row(
                  children: [
                    Expanded(
                      child: Text(
                        t.name,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.blueAccent : Colors.white,
                          fontSize: 13,
                        ),
                      ),
                    ),
                    if (isBuiltIn)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.white10,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text('Built-in', style: TextStyle(fontSize: 9, color: Colors.white54)),
                      ),
                  ],
                ),
                subtitle: Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    'Headline: ${t.headlineFontFamily} (${t.headlineFontSize.round()}px) • Crop: ${t.cropTopStatusBar.round()}px • Radius: ${t.frameCornerRadius.round()}px',
                    style: const TextStyle(fontSize: 11, color: Colors.white60),
                  ),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: isSelected ? Colors.blueAccent : const Color(0xFF0F172A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      onPressed: () => _applyTemplate(t),
                      child: Text(
                        isSelected ? 'Active' : 'Apply',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
                      ),
                    ),
                      if (!isBuiltIn) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                          onPressed: () => _deleteTemplate(t.id, t.name),
                          tooltip: 'Delete Preset',
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}
