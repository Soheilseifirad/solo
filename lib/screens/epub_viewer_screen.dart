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
  int _currentPage = 0;
  int _totalPages = 0;
  String? _selectedText;
  String? _selectedParagraph;
  final GlobalKey _epubViewKey = GlobalKey();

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

      // Wait for the document to be loaded
      await Future.delayed(const Duration(milliseconds: 500));

      final document = await controller.document;

      setState(() {
        _epubController = controller;
        _bookTitle = document?.Title ?? 'EPUB Book';
        _totalPages = document?.Chapters?.length ?? 0;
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

  void _handleTextSelection(String selectedText, String paragraph) {
    setState(() {
      _selectedText = selectedText;
      _selectedParagraph = paragraph;
    });

    // Show a bottom sheet with the selected text and paragraph
    showModalBottomSheet(
      context: context,
      builder:
          (context) => Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Selected Text:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(_selectedText ?? ''),
                const SizedBox(height: 16),
                const Text(
                  'Containing Paragraph:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(_selectedParagraph ?? ''),
              ],
            ),
          ),
    );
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

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            itemCount: _totalPages,
            onPageChanged: (index) {
              setState(() {
                _currentPage = index;
              });
            },
            itemBuilder: (context, index) {
              return SelectionArea(
                onSelectionChanged: (selection) async {
                  if (selection != null && selection.plainText.isNotEmpty) {
                    final selectedText = selection.plainText.trim();

                    // Get the current chapter's content
                    final document = await _epubController?.document;
                    final chapter = document?.Chapters?[_currentPage];
                    if (chapter != null) {
                      // Find the paragraph containing the selected text
                      final htmlContent = chapter.HtmlContent ?? '';
                      final paragraphs = htmlContent.split(
                        RegExp(r'<p[^>]*>|</p>'),
                      );
                      String paragraph = '';

                      for (var p in paragraphs) {
                        final cleanText =
                            p
                                .replaceAll(RegExp(r'<[^>]*>'), '')
                                .replaceAll('&nbsp;', ' ')
                                .replaceAll('&amp;', '&')
                                .replaceAll('&lt;', '<')
                                .replaceAll('&gt;', '>')
                                .trim();

                        if (cleanText.contains(selectedText)) {
                          paragraph = cleanText;
                          break;
                        }
                      }

                      if (selectedText.isNotEmpty) {
                        _handleTextSelection(
                          selectedText,
                          paragraph.isNotEmpty ? paragraph : selectedText,
                        );
                      }
                    }
                  }
                },
                child: EpubView(
                  key: _epubViewKey,
                  controller: _epubController!,
                  builders: EpubViewBuilders<DefaultBuilderOptions>(
                    options: const DefaultBuilderOptions(),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: Text(
            'Page ${_currentPage + 1} of $_totalPages',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}
