import 'package:flutter/material.dart';
import '../services/api_service.dart';

class UrlCheckerScreen extends StatefulWidget {
  const UrlCheckerScreen({super.key});

  @override
  State<UrlCheckerScreen> createState() => _UrlCheckerScreenState();
}

class _UrlCheckerScreenState extends State<UrlCheckerScreen> {
  final TextEditingController _urlController = TextEditingController();
  bool _isChecking = false;
  Map<String, dynamic>? _checkResult;

  Future<void> _checkUrl() async {
    if (_urlController.text.trim().isEmpty) return;

    setState(() {
      _isChecking = true;
      _checkResult = null;
    });

    try {
      final result = await ApiService.checkUrl(_urlController.text);
      setState(() {
        _checkResult = result;
        _isChecking = false;
      });
    } catch (e) {
      setState(() {
        _isChecking = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'URL & IP Address Checker',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Check if a URL or IP address is safe using VirusTotal, AbuseIPDB, and PhishTank APIs',
                    style: TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: _urlController,
                    decoration: InputDecoration(
                      hintText: 'Enter URL or IP address',
                      prefixIcon: const Icon(Icons.link),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onSubmitted: (_) => _checkUrl(),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _isChecking ? null : _checkUrl,
                    icon: _isChecking
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.search),
                    label: Text(_isChecking ? 'Checking...' : 'Check Safety'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                      foregroundColor: Colors.black,
                      minimumSize: const Size(double.infinity, 48),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_checkResult != null) ...[
            const SizedBox(height: 16),
            Card(
              color: _getResultColor(_checkResult!['status']),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      _getResultIcon(_checkResult!['status']),
                      size: 64,
                      color: Colors.white,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      (_checkResult!['status'] ?? 'Unknown').toUpperCase(),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _checkResult!['summary'] ?? 'No details available',
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            if (_checkResult!['details'] != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Threat Analysis Details:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 12),
                      ..._buildDetailItems(_checkResult!['details']),
                    ],
                  ),
                ),
              ),
            ],
            if (_checkResult!['recommendations'] != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(Icons.lightbulb_outline),
                          SizedBox(width: 8),
                          Text(
                            'Recommendations:',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ...(_checkResult!['recommendations'] as List).map(
                        (rec) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('• '),
                              Expanded(child: Text(rec)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  List<Widget> _buildDetailItems(Map<String, dynamic> details) {
    return details.entries.map((entry) {
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Text(
                '${entry.key}:',
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ),
            Expanded(
              flex: 3,
              child: Text(entry.value.toString()),
            ),
          ],
        ),
      );
    }).toList();
  }

  IconData _getResultIcon(String? status) {
    final normalized = (status ?? 'unknown').toLowerCase();
    switch (normalized) {
      case 'safe':
        return Icons.verified_user;
      case 'suspicious':
      case 'warning':
        return Icons.warning;
      case 'dangerous':
      case 'malicious':
        return Icons.dangerous;
      default:
        return Icons.help;
    }
  }

  Color _getResultColor(String? status) {
    final normalized = (status ?? 'unknown').toLowerCase();
    switch (normalized) {
      case 'safe':
        return Colors.green.shade700;
      case 'suspicious':
      case 'warning':
        return Colors.orange.shade700;
      case 'dangerous':
      case 'malicious':
        return Colors.red.shade700;
      default:
        return Colors.grey.shade700;
    }
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }
}
