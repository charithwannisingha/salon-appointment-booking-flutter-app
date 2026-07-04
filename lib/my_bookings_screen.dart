import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_fonts/google_fonts.dart';
import 'invoice_screen.dart';

class MyBookingsScreen extends StatelessWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), // Premium Off-White
      appBar: AppBar(
        title: const Text('My Bookings'),
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
      ),
      body: user == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.lock_outline, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('Please login to see your bookings.', style: TextStyle(fontSize: 16, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
                ],
              ),
            )
          : StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('appointments')
                  .where('userId', isEqualTo: user.uid) // 🌟 Index අවශ්‍ය නොවන පරිදි වේගයෙන් ලෝඩ් වීමට සකසා ඇත
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}', style: const TextStyle(color: Colors.red)));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFC5A880))); // Rose Gold Loader
                }

                if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
                          child: Icon(Icons.calendar_today_outlined, size: 48, color: Colors.grey.shade300),
                        ),
                        const SizedBox(height: 16),
                        Text('No appointments booked yet.', style: TextStyle(fontSize: 16, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  );
                }

                // 🌟 අලුත්ම බුකින්ස් උඩින්ම පෙන්වීමට ලිස්ට් එක reverse කිරීම
                final bookings = snapshot.data!.docs.reversed.toList();

                return ListView.builder(
                  padding: const EdgeInsets.all(20),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final data = bookings[index].data() as Map<String, dynamic>;

                    // 👑 Premium Status Colors
                    Color statusColor = const Color(0xFFF59E0B); // Amber
                    Color statusBg = const Color(0xFFFEF3C7);
                    if (data['status'] == 'Accepted') {
                      statusColor = const Color(0xFF10B981); // Green
                      statusBg = const Color(0xFFD1FAE5);
                    }
                    if (data['status'] == 'Canceled') {
                      statusColor = const Color(0xFFEF4444); // Red
                      statusBg = const Color(0xFFFEE2E2);
                    }

                    return Container(
                      margin: const EdgeInsets.only(bottom: 20),
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: data['status'] == 'Pending' ? const Color(0xFFC5A880).withOpacity(0.3) : Colors.transparent),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  data['serviceName'] ?? 'N/A', 
                                  style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A))
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20)),
                                child: Text(data['status'] ?? 'Pending', style: TextStyle(color: statusColor, fontWeight: FontWeight.w700, fontSize: 12)),
                              ),
                            ],
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16),
                            child: Divider(height: 1, color: Color(0xFFF3F4F6)),
                          ),
                          
                          // 👑 Premium Detail Rows
                          _buildDetailRow(Icons.calendar_month_outlined, 'Date', data['date'] ?? '-'),
                          const SizedBox(height: 12),
                          _buildDetailRow(Icons.access_time, 'Time', data['time'] ?? '-'),
                          const SizedBox(height: 12),
                          _buildDetailRow(Icons.content_cut, 'Stylist', data['stylist'] ?? '-'),
                          
                          const SizedBox(height: 24),
                          
                          // 👑 Premium Action Button
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              icon: const Icon(Icons.receipt_long, size: 18),
                              label: const Text('View Invoice', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => InvoiceScreen(bookingData: data)),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1A1A1A), // Dark Black Button
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
    );
  }

  // 🛠️ Helper method for Premium Detail Rows
  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      children: [
        Icon(icon, size: 18, color: const Color(0xFFC5A880)), // Rose Gold Icon
        const SizedBox(width: 12),
        SizedBox(
          width: 60,
          child: Text(title, style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
        ),
        Text(value, style: const TextStyle(fontSize: 14, color: Color(0xFF1A1A1A), fontWeight: FontWeight.w600)),
      ],
    );
  }
}