import 'dart:math';
import 'package:sembast/sembast_io.dart';

class KnowledgeBaseService {
  final Database _db;
  final StoreRef<String, Map<String, dynamic>> _store;

  KnowledgeBaseService._(this._db)
    : _store = stringMapStoreFactory.store('embeddings');

  /// Initialize the knowledge base
  static Future<KnowledgeBaseService> initialize(String dbPath) async {
    final db = await databaseFactoryIo.openDatabase(dbPath);
    return KnowledgeBaseService._(db);
  }

  /// Store document chunks and their embeddings
  Future<void> storeDocumentChunks(
    String documentId,
    List<String> chunks,
    List<List<double>> embeddings,
  ) async {
    if (chunks.length != embeddings.length) {
      throw Exception('Number of chunks and embeddings must match');
    }

    final batch = _store.records(
      List.generate(chunks.length, (i) => '$documentId-$i'),
    );

    await batch.put(
      _db,
      List.generate(
        chunks.length,
        (i) => {
          'documentId': documentId,
          'chunk': chunks[i],
          'embedding': embeddings[i],
          'timestamp': DateTime.now().toIso8601String(),
        },
      ),
    );
  }

  /// Search for similar chunks using cosine similarity
  Future<List<Map<String, dynamic>>> searchSimilarChunks(
    List<double> queryEmbedding, {
    int limit = 5,
    double minSimilarity = 0.7,
  }) async {
    final snapshots = await _store.find(_db);
    final results = <Map<String, dynamic>>[];

    for (final snapshot in snapshots) {
      final embedding = List<double>.from(snapshot.value['embedding']);
      final similarity = _cosineSimilarity(queryEmbedding, embedding);

      if (similarity >= minSimilarity) {
        results.add({...snapshot.value, 'similarity': similarity});
      }
    }

    // Sort by similarity and take top results
    results.sort(
      (a, b) =>
          (b['similarity'] as double).compareTo(a['similarity'] as double),
    );
    return results.take(limit).toList();
  }

  /// Calculate cosine similarity between two vectors
  double _cosineSimilarity(List<double> a, List<double> b) {
    if (a.length != b.length) {
      throw Exception('Vectors must have same length');
    }

    double dotProduct = 0.0;
    double normA = 0.0;
    double normB = 0.0;

    for (int i = 0; i < a.length; i++) {
      dotProduct += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }

    normA = sqrt(normA);
    normB = sqrt(normB);

    if (normA == 0 || normB == 0) {
      return 0;
    }

    return dotProduct / (normA * normB);
  }

  /// Close the database
  Future<void> close() async {
    await _db.close();
  }
}
