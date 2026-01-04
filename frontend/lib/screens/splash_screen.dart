import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import '../services/token_service.dart';

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  final TokenService _tokenService = TokenService();

  @override
  void initState() {
    super.initState();

    // Hide both status and navigation bars
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    Timer(Duration(seconds: 2), () async {
      // Restore the UI before navigation
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
      
      // Check authentication status
      await _checkAuthStatus();
    });
  }

  /// Check if user has a valid session
  Future<void> _checkAuthStatus() async {
    try {
      // Check if we have a refresh token
      final refreshToken = await _tokenService.getRefreshToken();
      
      if (refreshToken == null) {
        // No session exists, go to welcome
        Navigator.pushReplacementNamed(context, '/welcome');
        return;
      }

      // Check if access token is valid or can be refreshed
      final isExpired = await _tokenService.isAccessTokenExpired();
      
      if (isExpired) {
        // Try to refresh the access token
        final refreshed = await _tokenService.refreshAccessToken();
        
        if (refreshed) {
          // Successfully refreshed, user is authenticated
          Navigator.pushReplacementNamed(context, '/home');
        } else {
          // Refresh failed, clear tokens and go to welcome
          await _tokenService.clearTokens();
          Navigator.pushReplacementNamed(context, '/welcome');
        }
      } else {
        // Access token is still valid, user is authenticated
        Navigator.pushReplacementNamed(context, '/home');
      }
    } catch (e) {
      print('Auth check error: $e');
      // On error, clear tokens and go to welcome
      await _tokenService.clearTokens();
      Navigator.pushReplacementNamed(context, '/welcome');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/splash_image.png'),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
