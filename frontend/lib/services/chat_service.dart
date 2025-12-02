import 'package:flutter/foundation.dart';
import 'dart:async';
import 'pdf_processing_service.dart';
import 'vector_embedding_service.dart';
import 'knowledge_base_service.dart';
import 'web_search_service.dart';

class ChatService {
  final PdfProcessingService _pdfService;
  final VectorEmbeddingService _embeddingService;
  final KnowledgeBaseService _knowledgeBase;
  final WebSearchService _webSearchService;

  ChatService({
    required PdfProcessingService pdfService,
    required VectorEmbeddingService embeddingService,
    required KnowledgeBaseService knowledgeBase,
    required WebSearchService webSearchService,
  }) : _pdfService = pdfService,
       _embeddingService = embeddingService,
       _knowledgeBase = knowledgeBase,
       _webSearchService = webSearchService;

  /// Process and store a new PDF document
  Future<void> processPdfDocument(String filePath) async {
    try {
      // Extract and preprocess text
      final text = await _pdfService.extractTextFromPdf(filePath);
      final processedText = _pdfService.preprocessText(text);
      final chunks = _pdfService.splitIntoChunks(processedText);

      // Generate embeddings
      final embeddings = await _embeddingService.generateEmbeddings(chunks);

      // Store in knowledge base
      await _knowledgeBase.storeDocumentChunks(filePath, chunks, embeddings);
    } catch (e) {
      debugPrint('Error processing PDF document: $e');
      rethrow;
    }
  }

  /// Answer a user query using the knowledge base and web search
  Future<Map<String, dynamic>> answerQuery(String query) async {
    try {
      // Generate embedding for the query
      final queryEmbedding = await _embeddingService.generateEmbedding(query);

      // Search knowledge base
      final similarChunks = await _knowledgeBase.searchSimilarChunks(
        queryEmbedding,
        limit: 3,
        minSimilarity: 0.7,
      );

      if (similarChunks.isNotEmpty) {
        // Use knowledge base information
        final context = similarChunks
            .map((chunk) => chunk['chunk'])
            .join('\n\n');
        final sources = similarChunks
            .map((chunk) => chunk['documentId'])
            .toSet()
            .toList();

        return {
          'answer': await _generateAnswer(query, context),
          'sources': sources,
          'type': 'knowledge_base',
        };
      } else {
        // Fallback to web search
        final webResults = await _webSearchService.searchGovernmentSources(
          query,
        );
        final trustedResults = webResults
            .where(
              (result) => _webSearchService.isTrustedSource(result['source']),
            )
            .toList();

        if (trustedResults.isNotEmpty) {
          final context = trustedResults
              .map((result) => '${result['title']}\n${result['snippet']}')
              .join('\n\n');

          return {
            'answer': await _generateAnswer(query, context),
            'sources': trustedResults.map((r) => r['link']).toList(),
            'type': 'web_search',
          };
        }
      }

      return {
        'answer':
            'I apologize, but I couldn\'t find relevant information from trusted sources to answer your query.',
        'sources': [],
        'type': 'no_information',
      };
    } catch (e) {
      debugPrint('Error answering query: $e');
      rethrow;
    }
  }

  /// Generate an answer using the context
  Future<String> _generateAnswer(String query, String context) async {
    // TODO: Implement answer generation using GPT or similar LLM
    // For now, return a placeholder
    return 'Based on the available information: [Answer would be generated using context]';
  }
}
