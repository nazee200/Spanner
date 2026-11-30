import 'package:flutter/material.dart';

class JobCardBillingScreen extends StatelessWidget {
  const JobCardBillingScreen({super.key});

  // Color Palette based on the image
  final Color primaryBlue = const Color(0xFF2B5CE6);
  final Color darkText = const Color(0xFF1E2638);
  final Color greyText = const Color(0xFF8893A6);
  final Color lightCardBg = const Color(0xFFF7F9FC);
  final Color borderColor = const Color(0xFFEBEFF5);
  final Color successGreen = const Color(0xFF219653);
  final Color successBg = const Color(0xFFE8F7ED);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios, color: primaryBlue, size: 20),
          onPressed: () {
            // Handle back navigation
          },
        ),
        title: Column(
          children: [
            Text(
              'JOB CARD',
              style: TextStyle(
                color: greyText,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.0,
              ),
            ),
            Text(
              '#SPN-9902',
              style: TextStyle(
                color: darkText,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.more_horiz, color: primaryBlue),
            onPressed: () {},
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              decoration: BoxDecoration(
                color: successBg,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(
                      color: successGreen,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'READY FOR BILLING',
                    style: TextStyle(
                      color: successGreen,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- LABOR CHARGES SECTION ---
            _buildSectionHeader('LABOR CHARGES', trailingText: '2.5 Hours'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: lightCardBg,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderColor),
              ),
              child: Column(
                children: [
                  _buildLaborItem(
                    'Full Engine Service',
                    'Oil change + Filter cleaning',
                    '\$85.00',
                  ),
                  const SizedBox(height: 20),
                  _buildLaborItem(
                    'Brake Bleeding',
                    'Front & Rear systems',
                    '\$45.00',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // --- PARTS & INVENTORY SECTION ---
            _buildSectionHeader('PARTS & INVENTORY'),
            const SizedBox(height: 12),
            _buildPartItem(
              icon: Icons.water_drop,
              title: 'Synthetic Engine Oil',
              subtitle: '1.5 Liters • Motul 7100',
              price: '\$32.50',
            ),
            const SizedBox(height: 12),
            _buildPartItem(
              icon: Icons.settings,
              title: 'Clutch Gasket',
              subtitle: 'OEM Replacement',
              price: '\$12.00',
            ),
            const SizedBox(height: 12),
            _buildPartItem(
              icon: Icons.cleaning_services,
              title: 'Chain Lube & Cleaner',
              subtitle: 'Consumables',
              price: '\$8.00',
            ),
            const SizedBox(height: 32),

            // --- SUMMARY SECTION ---
            _buildSummaryRow('Subtotal', '\$182.50'),
            const SizedBox(height: 12),
            _buildSummaryRow('GST (18%)', '\$32.85'),
            const SizedBox(height: 12),
            _buildSummaryRow('Workshop Fee', '\$5.00'),
            const SizedBox(height: 32),

            // --- TOTAL AMOUNT ---
            Text(
              'TOTAL AMOUNT DUE',
              style: TextStyle(
                color: primaryBlue,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6.0),
                  child: Text(
                    '\$',
                    style: TextStyle(
                      color: darkText,
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                Text(
                  '220.35',
                  style: TextStyle(
                    color: darkText,
                    fontSize: 42,
                    fontWeight: FontWeight.w900,
                    letterSpacing: -1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),

            // --- ACTION BUTTONS ---
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(
                  Icons.receipt_long,
                  color: Colors.white,
                  size: 20,
                ),
                label: const Text(
                  'Generate & Send Invoice',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: primaryBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 0,
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(Icons.print, color: primaryBlue, size: 18),
                      label: Text(
                        'Print',
                        style: TextStyle(
                          color: primaryBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: borderColor, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 50,
                    child: OutlinedButton.icon(
                      onPressed: () {},
                      icon: Icon(
                        Icons.edit_document,
                        color: primaryBlue,
                        size: 18,
                      ),
                      label: Text(
                        'Modify',
                        style: TextStyle(
                          color: primaryBlue,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: borderColor, width: 1.5),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 40), // Bottom safe space
          ],
        ),
      ),
    );
  }

  // Helper Widget for Section Headers
  Widget _buildSectionHeader(String title, {String? trailingText}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            color: primaryBlue,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.0,
          ),
        ),
        if (trailingText != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: lightCardBg,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              trailingText,
              style: TextStyle(
                color: greyText,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  // Helper Widget for Labor Items (Inside the unified card)
  Widget _buildLaborItem(String title, String subtitle, String price) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: darkText,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(
                  color: greyText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        Text(
          price,
          style: TextStyle(
            color: darkText,
            fontSize: 15,
            fontWeight: FontWeight.w900,
          ),
        ),
      ],
    );
  }

  // Helper Widget for Part Items (Individual isolated cards)
  Widget _buildPartItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required String price,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.01),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primaryBlue.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryBlue, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: darkText,
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: greyText,
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Text(
            price,
            style: TextStyle(
              color: darkText,
              fontSize: 15,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  // Helper Widget for the Financial Summary Rows
  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: greyText,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: darkText,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}
