import 'dart:io';
import 'package:path/path.dart' as path;
import 'package:syncfusion_flutter_pdf/pdf.dart';

class PdfProcessingService {
  /// Extracts text from a PDF file
  Future<String> extractTextFromPdf(String filePath) async {
    try {
      final File file = File(filePath);
      if (!await file.exists()) {
        throw Exception('PDF file not found');
      }
      // Read file bytes asynchronously (avoid blocking the event loop)
      final List<int> bytes = await file.readAsBytes();

      PdfDocument? document;
      final StringBuffer textContent = StringBuffer();

      try {
        // Use named parameter 'inputBytes' required by syncfusion's PdfDocument
        document = PdfDocument(inputBytes: bytes);

        // Create a single extractor and reuse it for all pages (avoid re-instantiation)
        final PdfTextExtractor extractor = PdfTextExtractor(document);
        final int pageCount = document.pages.count;

        for (int i = 0; i < pageCount; i++) {
          final String pageText = extractor.extractText(startPageIndex: i);
          if (pageText.isNotEmpty) {
            textContent.writeln(pageText);
          }
        }

        return textContent.toString();
      } finally {
        // Ensure resources are always released
        document?.dispose();
      }
    } catch (e) {
      // Surface clearer error for callers while preserving original details
      throw Exception('Failed to extract text from PDF: $e');
    }
  }

  /// Preprocesses the extracted text
  String preprocessText(String text) {
    return text
        .replaceAll(
          RegExp(r'\s+'),
          ' ',
        ) // Replace multiple spaces with single space
        .replaceAll(
          RegExp(r"""[^\w\s\.,;:\-'"]+"""),
          '',
        ) // Remove special characters
        .trim();
  }

  /// Splits text into chunks for embedding
  List<String> splitIntoChunks(
    String text, {
    int chunkSize = 1000,
    int overlap = 100,
  }) {
    final List<String> chunks = [];
    final words = text.split(' ');

    for (var i = 0; i < words.length; i += chunkSize - overlap) {
      final chunk = words.skip(i).take(chunkSize).join(' ');
      if (chunk.isNotEmpty) {
        chunks.add(chunk);
      }
    }

    return chunks;
  }

  /// Process multiple PDFs from a directory
  Future<Map<String, List<String>>> processDirectory(
    String directoryPath,
  ) async {
    final Map<String, List<String>> processedDocs = {};
    final directory = Directory(directoryPath);

    if (!await directory.exists()) {
      throw Exception('Directory not found');
    }

    await for (final entity in directory.list(recursive: true)) {
      if (entity is File &&
          path.extension(entity.path).toLowerCase() == '.pdf') {
        final text = await extractTextFromPdf(entity.path);
        final processedText = preprocessText(text);
        final chunks = splitIntoChunks(processedText);
        processedDocs[path.basename(entity.path)] = chunks;
      }
    }

    return processedDocs;
  }
}
