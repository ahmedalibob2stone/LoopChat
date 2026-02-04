import 'package:flutter/material.dart';
import 'package:loopchat/core/constants/app_colors.dart';

class EncryptionInfoScreen extends StatelessWidget {
  const EncryptionInfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text('Encryption Details',style: TextStyle(color: Colors.white),),
        backgroundColor: AppColors.kkPrimaryColor,
        elevation: 2,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Hero(
                tag: 'encryption-icon',
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.kkPrimaryColor.withOpacity(0.1),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Icon(
                    Icons.lock_outline,
                    size: screenWidth * 0.2,
                    color: AppColors.kkPrimaryColor,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'End-to-End Encryption',
              style: TextStyle(
                fontSize: screenWidth * 0.065,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 16),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              shadowColor: Colors.grey.withOpacity(0.2),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Messages and calls are secured with end-to-end encryption. '
                          'This means that only you and the person you\'re communicating with '
                          'can read or listen to what is sent, and nobody in between, not even the service provider.',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        height: 1.5,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tap to verify encryption keys with your contacts to ensure secure communication.',
                      style: TextStyle(
                        fontSize: screenWidth * 0.045,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            Center(
              child: ElevatedButton.icon(
                onPressed: () {
                },
                icon: const Icon(Icons.verified, color: Colors.white),
                label: const Text(
                  'Verify Encryption',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,color: Colors.white
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.kkPrimaryColor,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 4,
                  shadowColor: Colors.grey.withOpacity(0.3),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
