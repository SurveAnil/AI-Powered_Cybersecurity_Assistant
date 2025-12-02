import 'dart:convert';
import 'package:http/http.dart' as http;

class WebSearchService {
  final String _customSearchApiKey;
  final String _customSearchEngineId;
  final String _baseUrl = 'https://www.googleapis.com/customsearch/v1';

  WebSearchService(this._customSearchApiKey, this._customSearchEngineId);

  /// Search government cybersecurity websites
  Future<List<Map<String, dynamic>>> searchGovernmentSources(
    String query,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          '$_baseUrl?key=$_customSearchApiKey'
          '&cx=$_customSearchEngineId'
          '&q=${Uri.encodeComponent(query)}'
          '&num=5',
        ),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final items = data['items'] as List;

        return items
            .map(
              (item) => {
                'title': item['title'],
                'snippet': item['snippet'],
                'link': item['link'],
                'source': _extractDomain(item['link']),
              },
            )
            .toList();
      } else {
        throw Exception('Failed to perform web search: ${response.body}');
      }
    } catch (e) {
      throw Exception('Error performing web search: $e');
    }
  }

  /// Extract domain from URL
  String _extractDomain(String url) {
    try {
      final uri = Uri.parse(url);
      return uri.host;
    } catch (e) {
      return url;
    }
  }

  /// Validate if a source is a trusted government domain
  bool isTrustedSource(String url) {
    final trustedDomains = [
      'cisa.gov',
      'cert-in.org.in',
      'cert.gov.in',
      'nciipc.gov.in',
      'meity.gov.in',
      'nist.gov',
    ];

    return trustedDomains.any((domain) => url.toLowerCase().contains(domain));
  }
}
