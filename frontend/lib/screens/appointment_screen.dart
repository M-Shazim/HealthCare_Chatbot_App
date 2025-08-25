// lib/screens/appointment_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';

import '../config/config.dart';
import '../services/token_service.dart';
import '../providers/user_profile_provider.dart';
import '../providers/search_history_provider.dart';

class AppointmentScreen extends ConsumerStatefulWidget {
  const AppointmentScreen({Key? key}) : super(key: key);

  @override
  _AppointmentScreenState createState() => _AppointmentScreenState();
}

class _AppointmentScreenState extends ConsumerState<AppointmentScreen> with SingleTickerProviderStateMixin {
  final TextEditingController _specialtyController = TextEditingController();
  final TokenService _tokenService = TokenService();
  List<dynamic> _doctors = [];
  bool _isLoading = false;
  String _errorMessage = '';
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _specialtyController.dispose();
    super.dispose();
  }

  Future<void> _fetchDoctors(String specialty) async {
    setState(() {
      _isLoading = true;
      _doctors = [];
      _errorMessage = '';
    });

    final accessToken = await _tokenService.getValidAccessToken();
    if (accessToken == null) {
      setState(() {
        _errorMessage = 'Authentication token not available. Please log in.';
        _isLoading = false;
      });
      return;
    }

    final String fullUrl = '${ApiConfig.doctorSearch}?specialty=$specialty';

    try {
      final response = await http.get(
        Uri.parse(fullUrl),
        headers: {'Authorization': 'Bearer $accessToken'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> fetchedDoctors = json.decode(response.body);
        await ref.read(searchHistoryServiceProvider).saveSearch(specialty);
        ref.invalidate(searchHistoryProvider);
        setState(() {
          _doctors = fetchedDoctors;
        });
        _animationController.forward(from: 0.0);
      } else if (response.statusCode == 400) {
        final Map<String, dynamic> errorData = json.decode(response.body);
        setState(() {
          _errorMessage = errorData['error'] ?? 'An unknown error occurred.';
        });
      } else {
        setState(() {
          _errorMessage = 'Failed to load doctors. Status code: ${response.statusCode}';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _launchGoogleSearch(String specialty) async {
    final profileData = ref.read(userProfileProvider).value;
    final userLocation = profileData?.location ?? 'my location';

    final query = Uri.encodeComponent('$specialty doctors near $userLocation');
    final url = Uri.parse('https://www.google.com/search?q=$query');

    if (await canLaunchUrl(url)) {
      await ref.read(searchHistoryServiceProvider).saveSearch(specialty);
      ref.invalidate(searchHistoryProvider);
      await launchUrl(url, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not launch Google search')),
        );
      }
    }
  }

  void _launchMapUrl(String? url) async {
    if (url != null) {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Could not launch map URL')),
          );
        }
      }
    }
  }

  Widget _buildDoctorCard(Map<String, dynamic> doc) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      margin: const EdgeInsets.only(bottom: 20),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: colorScheme.secondary.withOpacity(0.2), // Use color scheme
                  radius: 25,
                  child: Icon(Icons.person, color: colorScheme.secondary, size: 30),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        doc['name'] ?? 'Dr. Unknown',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      if (doc['type'] != null)
                        Text(
                          'Specialty: ${doc['type']}',
                          style: textTheme.bodySmall?.copyWith(color: textTheme.bodySmall!.color),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 15),
            Row(
              children: [
                if (doc['rating'] != null) ...[
                  Icon(Icons.star_rounded, color: colorScheme.tertiary, size: 22), // Use color scheme
                  const SizedBox(width: 4),
                  Text(
                    '${doc['rating']}',
                    style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  if (doc['reviews'] != null)
                    Text(
                      ' (${doc['reviews']} reviews)',
                      style: textTheme.bodySmall,
                    ),
                  const SizedBox(width: 15),
                ],
                if (doc['open_state'] != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: doc['open_state'] == 'OPEN' ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      doc['open_state']!,
                      style: textTheme.bodySmall?.copyWith(
                        color: doc['open_state'] == 'OPEN' ? Colors.green : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 15),
            _buildInfoRow(Icons.location_on, doc['address'] ?? 'N/A'),
            _buildInfoRow(Icons.phone, doc['phone_number'] ?? 'N/A'),
            if (doc['website'] != null)
              _buildInfoRow(Icons.link, doc['website']),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _launchMapUrl(doc['map_url']),
                    icon: const Icon(Icons.map, size: 20),
                    label: const Text('View Map'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colorScheme.primary, // Use color scheme
                      side: BorderSide(color: colorScheme.primary.withOpacity(0.5)),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: doc['phone_number'] != null ? () => launchUrl(Uri.parse('tel:${doc['phone_number']}')) : null,
                    icon: const Icon(Icons.call, size: 20),
                    label: const Text('Call Now'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: colorScheme.onPrimary, // Use color scheme
                      backgroundColor: colorScheme.primary, // Use color scheme
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Icon(icon, color: Theme.of(context).primaryColor, size: 20), // Use primary color
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: Theme.of(context).textTheme.bodyMedium)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find a Doctor', style: TextStyle(color: Colors.white)),
        backgroundColor: colorScheme.primary, // Use color scheme
        foregroundColor: colorScheme.onPrimary, // Use color scheme
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Container(
              decoration: BoxDecoration(
                color: colorScheme.surface, // Use color scheme
                borderRadius: BorderRadius.circular(30.0),
                boxShadow: [
                  BoxShadow(
                    color: colorScheme.shadow.withOpacity(0.2), // Use color scheme
                    spreadRadius: 2,
                    blurRadius: 5,
                    offset: const Offset(0, 3),
                  ),
                ],
              ),
              child: TextField(
                controller: _specialtyController,
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: colorScheme.primary), // Use color scheme
                  hintText: 'e.g. Cardiology',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (_specialtyController.text.isNotEmpty) {
                        _fetchDoctors(_specialtyController.text);
                      }
                    },
                    icon: const Icon(Icons.medical_services_outlined),
                    label: const Text('Search via API'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: colorScheme.onPrimary, // Use color scheme
                      backgroundColor: colorScheme.primary, // Use color scheme
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () {
                      if (_specialtyController.text.isNotEmpty) {
                        _launchGoogleSearch(_specialtyController.text);
                      }
                    },
                    icon: const Icon(Icons.public),
                    label: const Text('Google Search'),
                    style: ElevatedButton.styleFrom(
                      foregroundColor: colorScheme.onSecondary, // Use color scheme
                      backgroundColor: colorScheme.secondary, // Use color scheme
                      padding: const EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15.0),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _errorMessage.isNotEmpty
                ? Center(
              child: Text(_errorMessage, style: TextStyle(color: colorScheme.error)),
            )
                : _doctors.isEmpty
                ? const Center(child: Text('Enter a specialty to find doctors.'))
                : Expanded(
              child: FadeTransition(
                opacity: _animationController,
                child: ListView.builder(
                  itemCount: _doctors.length,
                  itemBuilder: (context, index) {
                    final doc = _doctors[index];
                    return _buildDoctorCard(doc);
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}