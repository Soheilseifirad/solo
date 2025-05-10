import 'package:flutter/material.dart';
import 'package:epub_view/epub_view.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:io';

class EpubViewerScreen extends StatefulWidget {
  final String? initialFilePath;

  const EpubViewerScreen({Key? key, this.initialFilePath}) : super(key: key);

  @override
  State<EpubViewerScreen> createState() => _EpubViewerScreenState();
}

class _EpubViewerScreenState extends State<EpubViewerScreen> {
  EpubController? _epubController;
  bool _isLoading = false;
  String? _errorMessage;
  String? _bookTitle;

  @override
  void initState() {
    super.initState();
    if (widget.initialFilePath != null) {
      _loadEpubFile(widget.initialFilePath!);
    }
  }

  Future<void> _loadEpubFile(String filePath) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final controller = EpubController(
        document: EpubDocument.openFile(File(filePath)),
      );
      setState(() {
        _epubController = controller;
        // TODO: Extract book title from metadata if needed
        _bookTitle = 'EPUB Book';
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Error loading EPUB file: ${e.toString()}';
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
        await _loadEpubFile(result.files.single.path!);
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Error picking file: ${e.toString()}';
      });
    }
  }

  @override
  void dispose() {
    _epubController?.dispose();
    super.dispose();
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

    if (_epubController == null) {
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

    return EpubView(
      controller: _epubController!,
      builders: EpubViewBuilders<DefaultBuilderOptions>(
        options: const DefaultBuilderOptions(),
      ),
    );
  }
}
