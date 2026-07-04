import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:google_fonts/google_fonts.dart';

class AdminReportsScreen extends StatelessWidget {
  const AdminReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), // Premium Off-White
      appBar: AppBar(
        title: const Text('Business Insights'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        centerTitle: false,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Firestore එකෙන් සියලුම Accepted ඇපොයින්මන්ට්ස් පමණක් ලබා ගැනීම
        stream: FirebaseFirestore.instance
            .collection('appointments')
            .where('status', isEqualTo: 'Accepted')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC5A880)));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.analytics_outlined, size: 60, color: Colors.grey.shade300),
                  const SizedBox(height: 16),
                  Text('No completed data available yet.', style: TextStyle(color: Colors.grey.shade500, fontSize: 16)),
                ],
              ),
            );
          }

          final docs = snapshot.data!.docs;

          // 1. මුළු ආදායම සහ සේවා ඉල්ලුම ගණනය කිරීම (Analytics Logic)
          int totalRevenue = 0;
          Map<String, int> serviceDemand = {};
          Map<String, int> peakHours = {};

          for (var doc in docs) {
            final data = doc.data() as Map<String, dynamic>;
            String service = data['serviceName'] ?? 'Unknown';
            String time = data['time'] ?? 'Unknown';

            // 🌟 ඩේටාබේස් එකේ ඇති නියම මිල ලබාගෙන එකතු කිරීම
            final rawPrice = data['price']?.toString().replaceAll(RegExp(r'[^0-9]'), '') ?? '0';
            int price = int.tryParse(rawPrice) ?? 0;
            totalRevenue += price;

            // සේවා ඉල්ලුම ගණනය කිරීම
            serviceDemand[service] = (serviceDemand[service] ?? 0) + 1;

            // කාර්යබහුල වේලාවන් ගණනය කිරීම
            peakHours[time] = (peakHours[time] ?? 0) + 1;
          }

          // ප්‍රස්ථාරය සඳහා දත්ත සකස් කිරීම (Pie Chart Sections)
          List<PieChartSectionData> pieSections = [];
          int colorIndex = 0;
          
          // 👑 Premium වර්ණ රටාව (Dark Black, Rose Gold, Grey, Light Gold)
          List<Color> chartColors = [
            const Color(0xFF1A1A1A), 
            const Color(0xFFC5A880), 
            const Color(0xFF9CA3AF), 
            const Color(0xFFE5E7EB),
            const Color(0xFF4B5563)
          ];
          
          serviceDemand.forEach((service, count) {
            pieSections.add(PieChartSectionData(
              color: chartColors[colorIndex % chartColors.length],
              value: count.toDouble(),
              title: '$count',
              radius: 55,
              titleStyle: TextStyle(
                fontSize: 16, 
                fontWeight: FontWeight.bold, 
                color: chartColors[colorIndex % chartColors.length] == const Color(0xFFE5E7EB) ? Colors.black87 : Colors.white
              ),
            ));
            colorIndex++;
          });

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 👑 මුළු ආදායම පෙන්වන Premium Banner
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1A1A1A),
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: [
                      BoxShadow(color: const Color(0xFFC5A880).withOpacity(0.2), blurRadius: 20, offset: const Offset(0, 10))
                    ]
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Total Revenue', style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 8),
                      Text(
                        'Rs. $totalRevenue', 
                        style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 38, fontWeight: FontWeight.w700, letterSpacing: -1)
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(color: const Color(0xFFC5A880).withOpacity(0.2), borderRadius: BorderRadius.circular(20)),
                        child: const Text('Confirmed Bookings Only', style: TextStyle(color: Color(0xFFC5A880), fontSize: 11, fontWeight: FontWeight.w600)),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // 2. සේවා ඉල්ලුම පෙන්වන ප්‍රස්ථාරය (Service Demand)
                const Text('Service Demand Share', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                const SizedBox(height: 16),
                Container(
                  height: 220,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))]
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        flex: 3,
                        child: PieChart(
                          PieChartData(
                            sections: pieSections,
                            centerSpaceRadius: 40,
                            sectionsSpace: 3,
                          ),
                        ),
                      ),
                      // 👑 අලුතින් එකතු කළ Legend (විස්තර කොටස)
                      Expanded(
                        flex: 2,
                        child: ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: serviceDemand.length,
                          itemBuilder: (context, index) {
                            String service = serviceDemand.keys.elementAt(index);
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                children: [
                                  Container(width: 12, height: 12, decoration: BoxDecoration(color: chartColors[index % chartColors.length], shape: BoxShape.circle)),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(service, style: TextStyle(fontSize: 12, color: Colors.grey.shade700, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                                ],
                              ),
                            );
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(height: 36),

                // 3. කාර්යබහුලම වේලාවන් (Peak Hours)
                const Text('Peak Booking Hours', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF1A1A1A))),
                const SizedBox(height: 16),
                ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: peakHours.length,
                  itemBuilder: (context, index) {
                    String timeSlot = peakHours.keys.elementAt(index);
                    int bookingsCount = peakHours[timeSlot]!;

                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.015), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: const Color(0xFFF9F9FB), borderRadius: BorderRadius.circular(10)),
                                child: const Icon(Icons.access_time_filled, color: Color(0xFFC5A880), size: 18), // Rose Gold Icon
                              ),
                              const SizedBox(width: 16),
                              Text(timeSlot, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15, color: Color(0xFF1A1A1A))),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(color: const Color(0xFF1A1A1A), borderRadius: BorderRadius.circular(20)),
                            child: Text('$bookingsCount Bookings', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 12)),
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }
}