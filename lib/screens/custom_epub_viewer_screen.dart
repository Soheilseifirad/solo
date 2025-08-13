import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_epub_viewer/flutter_epub_viewer.dart';
import '../widgets/custom_selection_menu.dart';
import 'dart:io';

class CustomEpubViewerScreen extends StatefulWidget {
  final String? initialFilePath;

  const CustomEpubViewerScreen({Key? key, this.initialFilePath})
    : super(key: key);

  @override
  State<CustomEpubViewerScreen> createState() => _CustomEpubViewerScreenState();
}

class _CustomEpubViewerScreenState extends State<CustomEpubViewerScreen> {
  bool _isLoading = false;
  String? _errorMessage;
  String? _bookTitle;
  File? _file;
  late EpubController _epubController;
  bool _isMenuShowing = false;
  final ValueNotifier<String> _selectedTextNotifier = ValueNotifier<String>('');
  final ValueNotifier<String> _surroundingParagraphNotifier =
      ValueNotifier<String>('');
  OverlayEntry? _menuOverlayEntry;
  double? _lastPointerDy;

  @override
  void initState() {
    super.initState();
    _epubController = EpubController();
    if (widget.initialFilePath != null) {
      _openEpubFile(widget.initialFilePath!);
    }
  }

  @override
  void dispose() {
    _selectedTextNotifier.dispose();
    _surroundingParagraphNotifier.dispose();
    _removeMenuOverlay();
    super.dispose();
  }

  Future<void> _openEpubFile(String filePath) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      setState(() {
        _file = File(filePath);
        _bookTitle = filePath.split('/').last.replaceAll('.epub', '');
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error opening EPUB file: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _pickAndOpenEpub() async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['epub'],
      );

      if (result != null && result.files.single.path != null) {
        await _openEpubFile(result.files.single.path!);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error picking file: ${e.toString()}';
      });
    }
  }

  void _showCustomSelectionMenu(String selectedText) {
    // Update current values first
    final String surroundingParagraph = _extractSurroundingParagraph(
      selectedText,
    );
    _selectedTextNotifier.value = selectedText;
    _surroundingParagraphNotifier.value = surroundingParagraph;

    // If already showing, just re-layout
    if (_isMenuShowing) {
      _menuOverlayEntry?.markNeedsBuild();
      return;
    }

    _insertMenuOverlay();
  }

  bool _shouldShowAbove() {
    final mediaQuery = MediaQuery.of(context);
    final double height = mediaQuery.size.height;
    // If we cannot get pointer Y (likely due to platform views), prefer showing on top
    // to avoid covering the selection by default.
    final double dy = _lastPointerDy ?? (height * 0.75);
    return dy >= height / 2;
  }

  void _insertMenuOverlay() {
    final overlay = Overlay.maybeOf(context);
    if (overlay == null) return;

    setState(() {
      _isMenuShowing = true;
    });

    _menuOverlayEntry = OverlayEntry(
      builder: (ctx) {
        final bool showAbove = _shouldShowAbove();
        final mediaQuery = MediaQuery.of(ctx);
        final EdgeInsets safe = mediaQuery.padding;
        const double horizontalPadding = 12;
        return Stack(
          children: [
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _removeMenuOverlay,
              ),
            ),
            Positioned(
              left: horizontalPadding,
              right: horizontalPadding,
              top: showAbove ? safe.top + 8 : null,
              bottom: showAbove ? null : safe.bottom + 8,
              child: Material(
                color: Colors.transparent,
                child: SafeArea(
                  minimum: const EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                  ),
                  child: Align(
                    alignment:
                        showAbove
                            ? Alignment.topCenter
                            : Alignment.bottomCenter,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 600),
                      child: CustomSelectionMenu(
                        selectedTextListenable: _selectedTextNotifier,
                        surroundingParagraphListenable:
                            _surroundingParagraphNotifier,
                        onOption1Pressed: (text) {
                          _removeMenuOverlay();
                          _handleOption1(text);
                        },
                        onOption2Pressed: (text) {
                          _removeMenuOverlay();
                          _handleOption2(text);
                        },
                        onOption3Pressed: (text) {
                          _removeMenuOverlay();
                          _handleOption3(text);
                        },
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );

    overlay.insert(_menuOverlayEntry!);
  }

  void _removeMenuOverlay() {
    _menuOverlayEntry?.remove();
    _menuOverlayEntry = null;
    if (mounted) {
      setState(() {
        _isMenuShowing = false;
      });
    } else {
      _isMenuShowing = false;
    }
  }

  String _extractSurroundingParagraph(String selectedText) {
    // This is a simplified approach to get surrounding context
    // In a real implementation, you would need to access the full text content
    // and find the paragraph containing the selected text

    // For now, we'll return a placeholder that simulates surrounding context
    if (selectedText.length > 50) {
      return "This is a sample surrounding paragraph that provides context for the selected text. It shows the broader context in which the selected text appears, helping users understand the full meaning and context of their selection.";
    } else {
      return "The surrounding paragraph provides additional context for your selection. This helps you understand the broader meaning and context of the selected text within the larger passage.";
    }
  }

  void _handleOption1(String text) {
    // TODO: Implement Option 1 functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Option 1 selected for: $text')));
  }

  void _handleOption2(String text) {
    // TODO: Implement Option 2 functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Option 2 selected for: $text')));
  }

  void _handleOption3(String text) {
    // TODO: Implement Option 3 functionality
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('Option 3 selected for: $text')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_bookTitle ?? 'EPUB Reader'),
        actions: [
          IconButton(
            icon: const Icon(Icons.file_open),
            onPressed: _pickAndOpenEpub,
          ),
        ],
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 48),
              const SizedBox(height: 16),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.red),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _pickAndOpenEpub,
                child: const Text('Try Another File'),
              ),
            ],
          ),
        ),
      );
    }

    if (_file == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text('No EPUB file selected'),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _pickAndOpenEpub,
              child: const Text('Open EPUB File'),
            ),
          ],
        ),
      );
    }

    // Show the EpubViewer widget when a file is selected
    final viewer = EpubViewer(
      epubSource: EpubSource.fromFile(_file!),
      epubController: _epubController,
      onEpubLoaded: () {},
      onChaptersLoaded: (chapters) {},
      onRelocated: (location) {},
      onTextSelected: (selection) {
        // Show custom menu when text is selected
        if (selection.selectedText.isNotEmpty) {
          _showCustomSelectionMenu(selection.selectedText);
        } else {
          _removeMenuOverlay();
        }
      },
    );
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        _lastPointerDy = event.position.dy;
        if (_isMenuShowing) _menuOverlayEntry?.markNeedsBuild();
      },
      onPointerMove: (event) {
        _lastPointerDy = event.position.dy;
        if (_isMenuShowing) _menuOverlayEntry?.markNeedsBuild();
      },
      child: viewer,
    );
  }
}
