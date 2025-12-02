import 'dart:convert';
import 'dart:math' as math;
import 'package:http/http.dart' as http;

class VectorEmbeddingService {
  final String openAiApiKey;
  final String openAiEndpoint = 'https://api.openai.com/v1/embeddings';

  VectorEmbeddingService(this.openAiApiKey);

  /// Generate embeddings for a text using OpenAI's API
  Future<List<double>> generateEmbedding(String text) async {
    try {
      final response = await http.post(
        Uri.parse(openAiEndpoint),
        headers: {
          'Authorization': 'Bearer $openAiApiKey',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'input': text, 'model': 'text-embedding-ada-002'}),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return List<double>.from(data['data'][0]['embedding']);
      } else {
        throw Exception('Failed to generate embedding: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error generating embedding: $e');
    }
  }

  /// Generate embeddings for multiple chunks of text
  Future<List<List<double>>> generateEmbeddings(List<String> texts) async {
    final List<List<double>> embeddings = [];

    for (final text in texts) {
      final embedding = await generateEmbedding(text);
      embeddings.add(embedding);
    }

    return embeddings;
  }

  /// Calculate cosine similarity between two vectors
  double cosineSimilarity(List<double> a, List<double> b) {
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

    normA = math.sqrt(normA);
    normB = math.sqrt(normB);

    if (normA == 0 || normB == 0) {
      return 0;
    }

    return dotProduct / (normA * normB);
  }
}
