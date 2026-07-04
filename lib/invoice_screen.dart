import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class InvoiceScreen extends StatelessWidget {
  final Map<String, dynamic> bookingData;

  const InvoiceScreen({super.key, required this.bookingData});

  @override
  Widget build(BuildContext context) {
    // 🌟 මිල ලබාගෙන සම්පූර්ණ බදු (Tax) ගණනය කිරීම
    final String priceText = bookingData['price']?.toString() ?? '0';
    final int priceBeforeTax = int.tryParse(priceText.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final double tax = priceBeforeTax * 0.10; // 10% Tax
    final double totalAmount = priceBeforeTax + tax;

    // 🌟 Payment Status එක හඳුනාගැනීම 
    final String paymentMethod = bookingData['paymentMethod'] ?? 'Pay at Salon';
    final bool isPaid = paymentMethod == 'Pay Now (Demo)';
    
    // Status සඳහා වර්ණ සහ අකුරු සැකසීම (Premium Colors)
    final String paymentDisplay = isPaid ? 'PAID ONLINE' : 'PAY AT SALON';
    final Color paymentColor = isPaid ? const Color(0xFF10B981) : const Color(0xFFEF4444); 
    final Color paymentBgColor = isPaid ? const Color(0xFFD1FAE5) : const Color(0xFFFEE2E2);
    final String paymentSubText = isPaid ? 'Payment Received via Card' : 'Pending payment at the counter';

    // පාරිභෝගික තොරතුරු
    final String email = bookingData['userEmail'] ?? 'Unknown Customer';
    final String phone = bookingData['phoneNumber'] ?? 'Not Provided';
    final String idNumber = bookingData['idNumber'] ?? 'Not Provided';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), // Premium Off-white
      appBar: AppBar(
        title: const Text('Invoice Details'),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏢 1. Salon Details Header (Premium Style)
            Center(
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: const Color(0xFFC5A880).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 8))],
                    ),
                    child: const Icon(Icons.spa_outlined, color: Color(0xFFC5A880), size: 36), // Rose Gold Icon
                  ),
                  const SizedBox(height: 16),
                  Text('Salon Ru', style: GoogleFonts.playfairDisplay(fontSize: 28, fontWeight: FontWeight.w800, color: const Color(0xFF1A1A1A), letterSpacing: -0.5)),
                  const SizedBox(height: 4),
                  Text('No 18A, Athurugiriya Road, Malabe', style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
                  Text('Tel: 011 2587463', style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // 💳 2. Payment Status Banner
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: paymentBgColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: paymentColor.withOpacity(0.3)),
              ),
              child: Column(
                children: [
                  Text(paymentDisplay, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: paymentColor, letterSpacing: 1)),
                  const SizedBox(height: 4),
                  Text(paymentSubText, style: TextStyle(fontSize: 12, color: paymentColor.withOpacity(0.8), fontWeight: FontWeight.w600)),
                ],
              ),
            ),
            const SizedBox(height: 32),
            
            // 👤 3. Client & Booking Details
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionLabel('BILLED TO'),
                  const SizedBox(height: 8),
                  Text(email, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                  const SizedBox(height: 12),
                  _buildInfoRow(Icons.phone_outlined, phone),
                  const SizedBox(height: 8),
                  _buildInfoRow(Icons.badge_outlined, 'NIC: $idNumber'),
                  
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Divider(color: Color(0xFFF3F4F6), thickness: 1.5),
                  ),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildSectionLabel('DATE'),
                          const SizedBox(height: 4),
                          Text(bookingData['date'] ?? '-', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          _buildSectionLabel('TIME'),
                          const SizedBox(height: 4),
                          Text(bookingData['time'] ?? '-', style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ✂️ 4. Service Summary Box
            _buildSectionLabel('SERVICE SUMMARY'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))]
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(bookingData['serviceName'] ?? 'Service', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            const Icon(Icons.person_outline, size: 14, color: Color(0xFFC5A880)),
                            const SizedBox(width: 6),
                            Text('${bookingData['stylist']}', style: TextStyle(color: Colors.grey.shade600, fontSize: 13, fontWeight: FontWeight.w500)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Text('Rs. $priceBeforeTax', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                ],
              ),
            ),
            const SizedBox(height: 32),

            // 💰 5. Price Breakdown & Total
            _buildPriceRow('Subtotal', 'Rs. $priceBeforeTax'),
            const SizedBox(height: 12),
            _buildPriceRow('Govt Tax (10%)', 'Rs. ${tax.toStringAsFixed(0)}'),
            const SizedBox(height: 20),
            
            // Grand Total Dark Box
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF1A1A1A),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [BoxShadow(color: const Color(0xFFC5A880).withOpacity(0.2), blurRadius: 15, offset: const Offset(0, 8))],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Total Amount', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
                  Text(
                    'Rs. ${totalAmount.toStringAsFixed(0)}', 
                    style: GoogleFonts.playfairDisplay(color: const Color(0xFFC5A880), fontSize: 26, fontWeight: FontWeight.w800)
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 48),

            // Footer
            Center(
              child: Column(
                children: [
                  const Icon(Icons.auto_awesome, color: Color(0xFFC5A880), size: 20),
                  const SizedBox(height: 8),
                  Text(
                    'Thank you for choosing Salon Ru!',
                    style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  // කුඩා Label සඳහා Helper Widget
  Widget _buildSectionLabel(String text) {
    return Text(
      text, 
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.grey.shade400, letterSpacing: 1)
    );
  }

  // කුඩා විස්තර පේළි සඳහා Helper Widget
  Widget _buildInfoRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFFC5A880)),
        const SizedBox(width: 10),
        Text(text, style: const TextStyle(fontSize: 13, color: Color(0xFF4B5563), fontWeight: FontWeight.w600)),
      ],
    );
  }

  // සාමාන්‍ය මිල පේළි සඳහා Helper Widget
  Widget _buildPriceRow(String label, String amount) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 15, fontWeight: FontWeight.w500)),
          Text(amount, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 15, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}