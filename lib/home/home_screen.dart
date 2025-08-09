import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import '../screens/custom_epub_viewer_screen.dart';

import 'components/book_card.dart';
import 'components/stat_row.dart';
import 'home_constants.dart';

class HomeScreen extends StatelessWidget {
  HomeScreen({Key? key}) : super(key: key);

  final List<String> placeholderBooks = [
    'Celebrate Planet Earth Day',
    'Book 2 Title',
    'Book 3 Title',
    'Book 4 Title',
    'Book 5 Title',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: const Text('Home', style: AppTextStyles.appBarTitle),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          try {
            final result = await FilePicker.platform.pickFiles(
              type: FileType.custom,
              allowedExtensions: ['pdf', 'epub', 'txt'],
              allowMultiple: false,
            );

            if (result != null) {
              final file = result.files.first;
              if (file.path != null) {
                // Validate file extension as double security
                final extension = file.path!.split('.').last.toLowerCase();
                if (!['pdf', 'epub', 'txt'].contains(extension)) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Invalid file type selected')),
                  );
                  return;
                }

                debugPrint('Selected file: ${file.path}');

                // Handle EPUB files
                if (extension == 'epub') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => CustomEpubViewerScreen(
                            initialFilePath: file.path,
                          ),
                    ),
                  );
                  return;
                }

                // TODO: Process other file types (PDF, TXT)
                // TODO: Update recent books list
              }
            }
          } on PlatformException catch (e) {
            if (e.code == 'read_external_storage_denied') {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Storage permission denied')),
              );
            } else {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Platform error: ${e.message}')),
              );
            }
          } catch (e) {
            debugPrint('File picker error: $e');
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Failed to pick file: ${e.toString()}')),
            );
          }
        },
        backgroundColor: AppColors.primary,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.pagePadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Recent books:',
                style: AppTextStyles.recentBooksTitle,
              ),
              const SizedBox(height: 16),
              Container(
                height: 220, // Increased height to accommodate longer titles
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: placeholderBooks.length,
                  separatorBuilder:
                      (context, index) =>
                          const SizedBox(width: AppDimensions.cardSpacing),
                  itemBuilder:
                      (context, index) =>
                          BookCard(title: placeholderBooks[index]),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  onPressed: () {},
                  child: Text(
                    'Library',
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              LayoutBuilder(
                builder: (context, constraints) {
                  return Container(
                    width: constraints.maxWidth,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.divider),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text('Status:', style: AppTextStyles.recentBooksTitle),
                        SizedBox(height: 16),
                        StatRow(label: 'Unknown Words:', value: '3026'),
                        StatRow(label: 'Unknown Phrases:', value: '456'),
                        StatRow(label: 'All Unknowns:', value: '3482'),
                        StatRow(label: 'All learned:', value: '265'),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              Center(
                child: ElevatedButton(
                  onPressed: () {},
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.buttonBackground,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 48,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Study', style: AppTextStyles.studyButton),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
