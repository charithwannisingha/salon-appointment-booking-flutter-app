import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'admin_reports_screen.dart'; 
import 'add_service_screen.dart';

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  
  // 🌟 Status වෙනස් කිරීමේ Function එක
  Future<void> _updateStatus(String docId, String newStatus, String serviceName, String time) async {
    try {
      await FirebaseFirestore.instance.collection('appointments').doc(docId).update({'status': newStatus});

      if (mounted) {
        String reminderMessage = newStatus == 'Accepted'
            ? 'Reminder Sent 🔔: Appointment for $serviceName at $time confirmed.'
            : 'Appointment Canceled.';

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(reminderMessage, style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.white)),
            backgroundColor: newStatus == 'Accepted' ? const Color(0xFF10B981) : const Color(0xFFEF4444), // Premium Green / Red
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            duration: const Duration(seconds: 4),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Failed: $e'), backgroundColor: const Color(0xFFEF4444)));
    }
  }

  // 🌟 ඇපොයින්මන්ට් එකක් මකා දැමීමේ Function එක
  Future<void> _deleteAppointment(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('appointments').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Appointment deleted successfully!'), 
            backgroundColor: const Color(0xFF1A1A1A), 
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    }
  }

  // 🌟 මකා දැමීමට පෙර අසන Premium Confirmation Box එක
  void _confirmDelete(String docId) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.red.shade50, shape: BoxShape.circle),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red.shade400),
            ),
            const SizedBox(width: 12),
            const Text('Delete Booking', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18)),
          ],
        ),
        content: const Text(
          'Are you sure you want to permanently delete this appointment? This action cannot be undone.',
          style: TextStyle(color: Colors.black87, height: 1.4),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            style: TextButton.styleFrom(foregroundColor: Colors.grey.shade600),
            child: const Text('Cancel', style: TextStyle(fontWeight: FontWeight.w600)),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              _deleteAppointment(docId);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFEF4444), 
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            child: const Text('Delete', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), 
      
      // 👑 Premium Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(context, MaterialPageRoute(builder: (context) => const AddServiceScreen()));
        },
        backgroundColor: const Color(0xFF1A1A1A), 
        foregroundColor: Colors.white, 
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        icon: const Icon(Icons.add, size: 20, color: Color(0xFFC5A880)), // Rose Gold Icon
        label: const Text('Add Service', style: TextStyle(fontWeight: FontWeight.w600)),
      ),

      appBar: AppBar(
        title: const Text('Dashboard'),
        backgroundColor: Colors.white, 
        surfaceTintColor: Colors.transparent,
        elevation: 0, 
        centerTitle: false,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            decoration: BoxDecoration(
              color: const Color(0xFFF9F9FB), 
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200)
            ),
            child: IconButton(
              icon: const Icon(Icons.bar_chart_rounded, color: Color(0xFF1A1A1A), size: 22),
              onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminReportsScreen())),
            ),
          ),
        ],
      ),
      
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('appointments').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC5A880)));
          }

          final docs = snapshot.data?.docs ?? [];
          
          int pendingCount = docs.where((doc) => (doc.data() as Map<String, dynamic>)['status'] == 'Pending').length;

          if (docs.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)]),
                    child: Icon(Icons.inbox_outlined, size: 48, color: Colors.grey.shade300),
                  ),
                  const SizedBox(height: 16),
                  Text('No appointments yet.', style: TextStyle(color: Colors.grey.shade500, fontSize: 16, fontWeight: FontWeight.w500)),
                ],
              ),
            );
          }

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 👑 Notification Banner
                    if (pendingCount > 0)
                      Container(
                        width: double.infinity, 
                        margin: const EdgeInsets.fromLTRB(20, 16, 20, 8), 
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF1A1A1A), 
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [BoxShadow(color: const Color(0xFFC5A880).withOpacity(0.2), blurRadius: 12, offset: const Offset(0, 4))]
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: const Color(0xFFC5A880).withOpacity(0.2), shape: BoxShape.circle),
                              child: const Icon(Icons.notifications_active, color: Color(0xFFC5A880), size: 18),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Action Required', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                  const SizedBox(height: 2),
                                  Text('$pendingCount Pending Request${pendingCount > 1 ? 's' : ''}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    const Padding(
                      padding: EdgeInsets.fromLTRB(24, 16, 24, 8),
                      child: Text('Recent Appointments', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                    ),
                  ],
                ),
              ),

              // 👑 Appointments List
              SliverPadding(
                padding: const EdgeInsets.only(left: 20, right: 20, bottom: 100),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final data = docs[index].data() as Map<String, dynamic>;
                      final docId = docs[index].id;

                      // Status Colors
                      Color statusColor = const Color(0xFFF59E0B); // Amber for Pending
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
                        margin: const EdgeInsets.only(bottom: 16), 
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
                                  child: Text(data['serviceName'] ?? 'N/A', style: GoogleFonts.playfairDisplay(fontSize: 20, fontWeight: FontWeight.w700, color: const Color(0xFF1A1A1A))),
                                ),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(color: statusBg, borderRadius: BorderRadius.circular(20)),
                                      child: Text(data['status'] ?? 'Pending', style: TextStyle(color: statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
                                    ),
                                    const SizedBox(width: 8),
                                    GestureDetector(
                                      onTap: () => _confirmDelete(docId),
                                      child: Container(
                                        padding: const EdgeInsets.all(6),
                                        decoration: BoxDecoration(color: Colors.grey.shade100, shape: BoxShape.circle),
                                        child: Icon(Icons.delete_outline, color: Colors.grey.shade500, size: 18),
                                      ),
                                    )
                                  ],
                                ),
                              ],
                            ),
                            const Padding(padding: EdgeInsets.symmetric(vertical: 16.0), child: Divider(color: Color(0xFFF3F4F6), height: 1)),
                            
                            // 👑 Client Details with Premium Styling
                            _buildDetailRow(Icons.person_outline, 'Client', data['userEmail'] ?? 'Unknown'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.phone_outlined, 'Phone', data['phoneNumber'] ?? 'N/A'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.badge_outlined, 'ID (NIC)', data['idNumber'] ?? 'N/A'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.calendar_month_outlined, 'Date & Time', '${data['date'] ?? '-'}  •  ${data['time'] ?? '-'}'),
                            const SizedBox(height: 12),
                            _buildDetailRow(Icons.content_cut, 'Stylist', data['stylist'] ?? 'Any'),
                            
                            // 👑 Action Buttons for Pending items
                            if (data['status'] == 'Pending') ...[
                              const SizedBox(height: 24),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () => _updateStatus(docId, 'Canceled', data['serviceName'] ?? '', data['time'] ?? ''),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(0xFFEF4444), 
                                        side: const BorderSide(color: Color(0xFFEF4444), width: 1.2), 
                                        padding: const EdgeInsets.symmetric(vertical: 12), 
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                                      ),
                                      child: const Text('Decline', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: ElevatedButton(
                                      onPressed: () => _updateStatus(docId, 'Accepted', data['serviceName'] ?? '', data['time'] ?? ''),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF1A1A1A), 
                                        foregroundColor: Colors.white, 
                                        elevation: 0, 
                                        padding: const EdgeInsets.symmetric(vertical: 12), 
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))
                                      ),
                                      child: const Text('Accept', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          ],
                        ),
                      );
                    },
                    childCount: docs.length,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // 🛠️ Helper for Premium Detail Rows
  Widget _buildDetailRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 18, color: const Color(0xFFC5A880)), // Rose Gold Icons
        const SizedBox(width: 12),
        SizedBox(
          width: 80,
          child: Text(title, style: TextStyle(color: Colors.grey.shade500, fontSize: 13, fontWeight: FontWeight.w500)),
        ),
        Expanded(
          child: Text(value, style: const TextStyle(color: Color(0xFF1A1A1A), fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}