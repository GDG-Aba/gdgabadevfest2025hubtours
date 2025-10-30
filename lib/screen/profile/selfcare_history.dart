import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:maxplug/controller/auth_provider/auth_dio_client.dart';
import 'package:maxplug/utils/text.dart';
import 'package:maxplug/widgets/custom_appbar.dart';

// NOTE: I am assuming the following are defined/imported in your project:
// - AppText (with body style)
// - CustomAppbar
// - scaffoldBackgroundColor, white, black (Color constants)

class SelfcareHistoryScreen extends ConsumerStatefulWidget {
  const SelfcareHistoryScreen({super.key});

  @override
  ConsumerState<SelfcareHistoryScreen> createState() =>
      _SelfcareHistoryScreenState();
}

class _SelfcareHistoryScreenState extends ConsumerState<SelfcareHistoryScreen> {
  List<Map<String, dynamic>> _historyItems = [];
  bool _isLoading = true;
  String? _error;

  // The URL path for the Django API endpoint
  static const String _historyUrl = 'history';

  @override
  void initState() {
    super.initState();
    // Fetch data immediately after the first frame is built
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchHistory();
    });
  }

  // Helper to determine status color based on API status string
  Color _getStatusColor(String status) {
    final lowerStatus = status.toLowerCase();
    if (lowerStatus.contains('resolved') || lowerStatus.contains('closed')) {
      return Colors.green;
    } else if (lowerStatus.contains('progress') ||
        lowerStatus.contains('pending')) {
      return Colors.orange;
    } else if (lowerStatus.contains('new') || lowerStatus.contains('open')) {
      return Colors.blue;
    }
    return Colors.grey;
  }

  Future<void> _fetchHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    final dio = ref.read(authenticatedDioProvider);

    try {
      final response = await dio.get(_historyUrl);
      // Assuming the API returns a list of support tickets
      final List<dynamic> data =
          response.data['history'] is List ? response.data['history'] : [];
      print('data');
      print(response);
      print(data);

      final List<Map<String, dynamic>> fetchedItems =
          data.map((item) {
            final status = item['status']?.toString() ?? 'Unknown';
            final color = _getStatusColor(status);

            return {
              // You may need to adjust these keys (e.g., 'ticket_id', 'created_at', 'issue_title')
              // based on the actual structure of your backend response.
              'id':
                  item['ticket_id']?.toString() ??
                  item['id']?.toString() ??
                  '#N/A',
              'title': item['issue_type']?.toString() ?? 'Issue Reported',
              // Format date if needed, otherwise use the raw date string
              'date': item['created_at']?.toString().split('T').first ?? 'N/A',
              'status': status,
              'description': item['issue_description'] ?? '',
              'response':
                  item['support_response']?.toString() ??
                  'Awaiting official response.',
              'color': color,
            };
          }).toList();

      setState(() {
        _historyItems = fetchedItems;
      });
    } on DioException catch (e) {
      final message =
          e.response?.data?['detail'] ??
          e.response?.data?['error'] ??
          'Please check your network connection.';
      setState(() {
        _error = 'Failed to load history: $message';
      });
    } catch (e) {
      setState(() {
        _error = 'An unexpected error occurred.';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Widget _buildHistoryCard(Map<String, dynamic> item) {
    // Default color values in case constants are missing
    const Color defaultWhite = Colors.white;
    const Color defaultBlack = Colors.black;
    const Color defaultScaffoldColor = Color(0xFFF5F5F5);

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: defaultWhite,
        borderRadius: BorderRadius.circular(12),
        border: Border(
          left: BorderSide(color: item['color'] as Color, width: 5),
        ),
        boxShadow: [
          BoxShadow(
            color: defaultBlack.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              AppText.body(item['id'], color: Colors.grey, fontSize: 12),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: item['color'].withOpacity(0.1),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: AppText.body(
                  item['status'],
                  color: item['color'],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: 8),
          AppText.body(
            item['title'],
            fontWeight: FontWeight.w700,
            fontSize: 16,
          ),
          SizedBox(height: 4),
          AppText.body(
            "Last Update: ${item['date']}",
            color: Colors.grey,
            fontSize: 12,
          ),
          SizedBox(height: 10),
          Divider(color: defaultScaffoldColor, height: 1),
          SizedBox(height: 10),
          AppText.body(
            item['description'],
            color: defaultBlack.withOpacity(0.8),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          SizedBox(height: 10),
          AppText.body(
            "Support Response:",
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
          AppText.body(
            item['response'],
            color: defaultBlack.withOpacity(0.8),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Default color values in case constants are missing
    const Color defaultScaffoldColor = Color(0xFFF5F5F5);
    const Color defaultBlack = Colors.black;

    Widget bodyContent;

    if (_isLoading) {
      bodyContent = Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: 16),
            AppText.body("Loading your support history..."),
          ],
        ),
      );
    } else if (_error != null) {
      bodyContent = Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, color: Colors.red, size: 40),
              SizedBox(height: 16),
              AppText.body(
                _error!,
                color: defaultBlack,
                textAlign: TextAlign.center,
              ),
              SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _fetchHistory,
                icon: const Icon(Icons.refresh),
                label: const Text("Try Again"),
              ),
            ],
          ),
        ),
      );
    } else if (_historyItems.isEmpty) {
      bodyContent = Center(
        child: AppText.body("You have no past support submissions."),
      );
    } else {
      bodyContent = ListView.builder(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        itemCount: _historyItems.length,
        itemBuilder: (context, index) {
          final item = _historyItems[index];
          return _buildHistoryCard(item);
        },
      );
    }

    return Scaffold(
      appBar: const CustomAppbar(title: "My Selfcare History"),
      backgroundColor: defaultScaffoldColor,
      body: bodyContent,
    );
  }
}
