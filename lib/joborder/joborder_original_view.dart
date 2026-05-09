import 'package:flutter/material.dart';

class NewJobCardScreen extends StatelessWidget {
  const NewJobCardScreen({super.key});

  // Color Palette based on the image
  final Color darkBlue = const Color(0xFF0B2154);
  final Color sectionIconColor = const Color(0xFF2C4373);
  final Color labelColor = const Color(0xFF7B8A9E);
  final Color borderColor = const Color(0xFFD6E2F0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: darkBlue, size: 20),
          onPressed: () {
            // Handle back navigation
          },
        ),
        title: Text(
          'NEW JOB CARD',
          style: TextStyle(
            color: darkBlue,
            fontWeight: FontWeight.w800,
            fontSize: 16,
            letterSpacing: 1.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- CUSTOMER DETAILS SECTION ---
            _buildSectionHeader(Icons.person, 'CUSTOMER DETAILS'),
            const SizedBox(height: 16),
            _buildInputField(label: 'FULL NAME', hintText: 'e.g. John Doe'),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'PHONE NUMBER',
              hintText: '+1 (555) 000-0000',
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 32),

            // --- VEHICLE DETAILS SECTION ---
            _buildSectionHeader(Icons.pedal_bike, 'VEHICLE DETAILS'),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'BIKE MODEL & YEAR',
              hintText: 'e.g. Yamaha R1 2023',
            ),
            const SizedBox(height: 32),

            // --- JOB DESCRIPTION SECTION ---
            _buildSectionHeader(Icons.build, 'JOB DESCRIPTION'),
            const SizedBox(height: 16),
            _buildInputField(
              label: 'DESCRIBE THE ISSUE',
              hintText: 'Describe symptoms or specific\nrequests...',
              maxLines: 4,
            ),
            const SizedBox(height: 32),

            // --- SAVE & START JOB BUTTON ---
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: () {
                  // Handle save and start action
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: darkBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'CREATE JOB',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      padding: const EdgeInsets.all(2),
                      child: Icon(Icons.play_arrow, color: darkBlue, size: 16),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 40), // Bottom padding
          ],
        ),
      ),
    );
  }

  // Helper method to build section headers (Icon + Text)
  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: sectionIconColor, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: TextStyle(
            color: sectionIconColor,
            fontWeight: FontWeight.w800,
            fontSize: 12,
            letterSpacing: 1.0,
          ),
        ),
      ],
    );
  }

  // Helper method to build labeled input fields
  Widget _buildInputField({
    required String label,
    required String hintText,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: labelColor,
            fontSize: 10,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          maxLines: maxLines,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14, color: Colors.black87),
          decoration: InputDecoration(
            hintText: hintText,
            hintStyle: const TextStyle(color: Color(0xFF9EAEC1), fontSize: 14),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 16.0,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: borderColor),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: darkBlue, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}
