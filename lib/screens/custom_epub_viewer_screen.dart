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
  String? _selectedText;
  bool _isMenuShowing = false;

  @override
  void initState() {
    super.initState();
    _epubController = EpubController();
    if (widget.initialFilePath != null) {
      _openEpubFile(widget.initialFilePath!);
    }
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
    // Don't show menu if one is already showing
    if (_isMenuShowing) {
      return;
    }

    setState(() {
      _selectedText = selectedText;
      _isMenuShowing = true;
    });

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      isDismissible: true,
      enableDrag: true,
      builder:
          (context) => Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            child: CustomSelectionMenu(
              selectedText: selectedText,
              onOption1Pressed: () {
                Navigator.pop(context);
                setState(() {
                  _isMenuShowing = false;
                });
                _handleOption1(selectedText);
              },
              onOption2Pressed: () {
                Navigator.pop(context);
                setState(() {
                  _isMenuShowing = false;
                });
                _handleOption2(selectedText);
              },
              onOption3Pressed: () {
                Navigator.pop(context);
                setState(() {
                  _isMenuShowing = false;
                });
                _handleOption3(selectedText);
              },
            ),
          ),
    ).then((_) {
      // Reset flag when menu is dismissed
      if (mounted) {
        setState(() {
          _isMenuShowing = false;
        });
      }
    });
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
    return EpubViewer(
      epubSource: EpubSource.fromFile(_file!),
      epubController: _epubController,
      onEpubLoaded: () {},
      onChaptersLoaded: (chapters) {},
      onRelocated: (location) {},
      onTextSelected: (selection) {
        // Show custom menu when text is selected
        if (selection.selectedText.isNotEmpty) {
          _showCustomSelectionMenu(selection.selectedText);
        }
      },
    );
  }
}
