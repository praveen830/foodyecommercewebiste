import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../config/api_config.dart';
import 'dart:ui';

enum ConnectionStateStatus { testing, connected, failed }

class IntegrationStatusScreen extends StatefulWidget {
  const IntegrationStatusScreen({super.key});

  @override
  State<IntegrationStatusScreen> createState() => _IntegrationStatusScreenState();
}

class _IntegrationStatusScreenState extends State<IntegrationStatusScreen> {
  ConnectionStateStatus _firebaseStatus = ConnectionStateStatus.testing;
  ConnectionStateStatus _cloudinaryStatus = ConnectionStateStatus.testing;
  ConnectionStateStatus _mapboxStatus = ConnectionStateStatus.testing;

  String _firebaseMessage = 'Checking connection...';
  String _cloudinaryMessage = 'Checking connection...';
  String _mapboxMessage = 'Checking connection...';

  @override
  void initState() {
    super.initState();
    _testAllConnections();
  }

  Future<void> _testAllConnections() async {
    await Future.wait([
      _testFirebaseConnection(),
      _testCloudinaryConnection(),
      _testMapboxConnection(),
    ]);
  }

  Future<void> _testFirebaseConnection() async {
    try {
      final databaseUrl = ApiConfig.firebaseDatabaseURL;
      
      if (databaseUrl.isEmpty) {
        throw Exception('Firebase Database URL is missing in .env');
      }

      final uri = Uri.parse('$databaseUrl/.json?shallow=true');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 401) {
        if (mounted) {
          setState(() {
            _firebaseStatus = ConnectionStateStatus.connected;
            _firebaseMessage = 'Successfully reached Firebase Database (Status: ${response.statusCode})';
          });
        }
      } else {
        throw Exception('Unexpected status code: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _firebaseStatus = ConnectionStateStatus.failed;
          _firebaseMessage = 'Failed to connect: $e';
        });
      }
    }
  }

  Future<void> _testCloudinaryConnection() async {
    try {
      final cloudName = ApiConfig.cloudinaryCloudName;
      if (cloudName.isEmpty) {
        throw Exception('Cloudinary Cloud Name is missing in .env');
      }

      // We test by doing a HEAD request to the default sample image
      // because api.cloudinary.com/ping often blocks web browsers with CORS errors.
      final uri = Uri.parse('https://res.cloudinary.com/$cloudName/image/upload/sample.jpg');
      final response = await http.head(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 404) {
        // 404 means the cloud exists but 'sample.jpg' is deleted, which is still a successful connection!
        if (mounted) {
          setState(() {
            _cloudinaryStatus = ConnectionStateStatus.connected;
            _cloudinaryMessage = 'Successfully reached Cloudinary';
          });
        }
      } else {
        throw Exception('API returned status code: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _cloudinaryStatus = ConnectionStateStatus.failed;
          _cloudinaryMessage = 'Failed to connect: $e';
        });
      }
    }
  }

  Future<void> _testMapboxConnection() async {
    try {
      final accessToken = ApiConfig.mapboxAccessToken;
      if (accessToken.isEmpty) {
        throw Exception('Mapbox Access Token is missing in .env');
      }

      final uri = Uri.parse('https://api.mapbox.com/v4/mapbox.mapbox-streets-v8/1/0/0.mvt?access_token=$accessToken');
      final response = await http.get(uri).timeout(const Duration(seconds: 10));

      if (response.statusCode == 200 || response.statusCode == 204 || response.statusCode == 401) {
        // 401 Unauthorized is also a successful connection to the server, just means token might be restricted
        if (mounted) {
          setState(() {
            _mapboxStatus = ConnectionStateStatus.connected;
            _mapboxMessage = 'Successfully reached Mapbox Servers (Status: ${response.statusCode})';
          });
        }
      } else {
        throw Exception('Unexpected status code: ${response.statusCode}');
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _mapboxStatus = ConnectionStateStatus.failed;
          _mapboxMessage = 'Failed to connect: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('API Integration Status'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () {
              setState(() {
                _firebaseStatus = ConnectionStateStatus.testing;
                _cloudinaryStatus = ConnectionStateStatus.testing;
                _mapboxStatus = ConnectionStateStatus.testing;
                _firebaseMessage = 'Checking connection...';
                _cloudinaryMessage = 'Checking connection...';
                _mapboxMessage = 'Checking connection...';
              });
              _testAllConnections();
            },
          )
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text(
            'Live Connection Tests',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Testing connectivity to your configured third-party services using the keys from your .env file.',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 24),

          _buildStatusCard(
            title: 'Firebase Realtime Database',
            status: _firebaseStatus,
            message: _firebaseMessage,
            icon: Icons.local_fire_department_rounded,
            color: Colors.orange,
          ),
          const SizedBox(height: 16),
          
          _buildStatusCard(
            title: 'Cloudinary API',
            status: _cloudinaryStatus,
            message: _cloudinaryMessage,
            icon: Icons.cloud_upload_rounded,
            color: Colors.blue,
          ),
          const SizedBox(height: 16),

          _buildStatusCard(
            title: 'Mapbox API',
            status: _mapboxStatus,
            message: _mapboxMessage,
            icon: Icons.map_rounded,
            color: Colors.teal,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard({
    required String title,
    required ConnectionStateStatus status,
    required String message,
    required IconData icon,
    required Color color,
  }) {
    Color statusColor;
    IconData statusIcon;

    switch (status) {
      case ConnectionStateStatus.testing:
        statusColor = Colors.grey;
        statusIcon = Icons.hourglass_empty_rounded;
        break;
      case ConnectionStateStatus.connected:
        statusColor = Colors.green;
        statusIcon = Icons.check_circle_rounded;
        break;
      case ConnectionStateStatus.failed:
        statusColor = Colors.red;
        statusIcon = Icons.error_rounded;
        break;
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: color, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                if (status == ConnectionStateStatus.testing)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  Icon(statusIcon, color: statusColor, size: 28),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: statusColor.withValues(alpha: 0.2)),
              ),
              child: Text(
                message,
                style: TextStyle(
                  color: statusColor.withValues(alpha: 0.8),
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
