import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'booking_screen.dart';
import 'auth_screen.dart';
import 'admin_dashboard.dart';
import 'my_bookings_screen.dart';
import 'add_service_screen.dart';
import 'profile_screen.dart'; // 🌟 අලුතින් හැදූ ෆයිල් එක

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';

  // Check login status before booking
  void _checkUserAndBook(BuildContext context, Map<String, dynamic> serviceData) {
    User? currentUser = FirebaseAuth.instance.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Please login to book an appointment.', style: TextStyle(fontWeight: FontWeight.w500)),
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthScreen()));
    } else {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingScreen(serviceData: serviceData),
        ),
      );
    }
  }

  // Delete Service Function
  Future<void> _deleteService(String docId) async {
    try {
      await FirebaseFirestore.instance.collection('services').doc(docId).delete();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Service deleted successfully.'),
            backgroundColor: const Color(0xFF1A1A1A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          )
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red.shade400)
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    User? currentUser = FirebaseAuth.instance.currentUser;
    final bool isAdmin = currentUser != null && currentUser.email == 'admin@salonru.com';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), // Premium Off-White background
      
      // 👑 Premium Drawer
      drawer: Drawer(
        backgroundColor: Colors.white,
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              decoration: const BoxDecoration(
                color: Color(0xFF1A1A1A), // Dark Black Header
              ),
              currentAccountPicture: CircleAvatar(
                backgroundColor: const Color(0xFFC5A880), // Rose Gold Avatar background
                child: Text(
                  currentUser != null ? (isAdmin ? 'A' : currentUser.email![0].toUpperCase()) : 'G',
                  style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
                ),
              ),
              accountName: Text(
                currentUser != null ? (isAdmin ? 'Administrator' : 'Customer') : 'Welcome, Guest',
                style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
              ),
              accountEmail: Text(
                currentUser?.email ?? 'Log in to manage appointments',
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ),
            _buildDrawerItem(Icons.home_outlined, 'Home', () => Navigator.pop(context)),
            if (currentUser != null && !isAdmin)
              _buildDrawerItem(Icons.calendar_month_outlined, 'My Bookings', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const MyBookingsScreen()));
              }),
            const Divider(color: Color(0xFFE5E5EA), indent: 24, endIndent: 24),
            
            if (isAdmin) 
              _buildDrawerItem(Icons.admin_panel_settings_outlined, 'Admin Dashboard', () {
                Navigator.pop(context);
                Navigator.push(context, MaterialPageRoute(builder: (context) => const AdminDashboard()));
              }, color: const Color(0xFFC5A880)),
            
            const Spacer(),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                tileColor: currentUser != null ? Colors.red.shade50 : const Color(0xFFF9F9FB),
                leading: Icon(currentUser != null ? Icons.logout : Icons.login, color: currentUser != null ? Colors.red.shade400 : const Color(0xFF1A1A1A)),
                title: Text(
                  currentUser != null ? 'Logout' : 'Sign In', 
                  style: TextStyle(fontWeight: FontWeight.w600, color: currentUser != null ? Colors.red.shade400 : const Color(0xFF1A1A1A))
                ),
                onTap: () async {
                  if (currentUser != null) {
                    await FirebaseAuth.instance.signOut();
                    setState(() {});
                    if (context.mounted) Navigator.pop(context);
                  } else {
                    Navigator.pop(context);
                    Navigator.push(context, MaterialPageRoute(builder: (context) => const AuthScreen()));
                  }
                },
              ),
            ),
          ],
        ),
      ),
      
      appBar: AppBar(
        title: const Text('Salon Ru ✨'),
      ),
      
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('services').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFFC5A880)));
          }

          final docs = snapshot.data?.docs ?? [];
          List<String> dynamicCategories = ['All'];
          for (var doc in docs) {
            final String cat = doc['category'] ?? 'Other';
            if (!dynamicCategories.contains(cat)) {
              dynamicCategories.add(cat);
            }
          }

          final filteredServices = selectedCategory == 'All'
              ? docs
              : docs.where((doc) => doc['category'] == selectedCategory).toList();

          return SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 👑 Promotional Banner
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(28),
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
                              Text('Elevate Your\nLook Today', style: GoogleFonts.playfairDisplay(color: Colors.white, fontSize: 28, fontWeight: FontWeight.w700, height: 1.2)),
                              const SizedBox(height: 12),
                              const Text('Experience premium care with our top stylists.', style: TextStyle(color: Colors.white70, fontSize: 14, height: 1.4)),
                            ],
                          ),
                        ),
                      ),
                      
                      // 👑 Categories Section
                      const Padding(
                        padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        child: Text('Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                      SizedBox(
                        height: 44,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          itemCount: dynamicCategories.length,
                          itemBuilder: (context, index) {
                            final cat = dynamicCategories[index];
                            final isSelected = selectedCategory == cat;
                            return GestureDetector(
                              onTap: () => setState(() => selectedCategory = cat),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                margin: const EdgeInsets.symmetric(horizontal: 6.0),
                                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                                decoration: BoxDecoration(
                                  color: isSelected ? const Color(0xFF1A1A1A) : Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(color: isSelected ? const Color(0xFF1A1A1A) : Colors.grey.shade300, width: 1),
                                ),
                                child: Center(
                                  child: Text(
                                    cat,
                                    style: TextStyle(
                                      color: isSelected ? Colors.white : Colors.grey.shade700, 
                                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, 
                                      fontSize: 14
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      
                      // 👑 Services Header
                      const Padding(
                        padding: EdgeInsets.fromLTRB(24, 32, 24, 16),
                        child: Text('Premium Services', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),

                // 👑 Services List
                docs.isEmpty
                  ? const SliverFillRemaining(
                      child: Center(
                        child: Text('No services available yet.\nPlease check back later.', textAlign: TextAlign.center, style: TextStyle(color: Colors.grey, fontSize: 15)),
                      ),
                    )
                  : SliverPadding(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      sliver: SliverList(
                        delegate: SliverChildBuilderDelegate(
                          (context, index) {
                            final docId = filteredServices[index].id; 
                            final service = filteredServices[index].data() as Map<String, dynamic>;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 15, offset: const Offset(0, 5))],
                              ),
                              child: Row(
                                children: [
                                  // Service Image
                                  Container(
                                    width: 90,
                                    height: 90,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(16),
                                      color: const Color(0xFFF9F9FB),
                                      image: DecorationImage(
                                        image: NetworkImage(service['imageUrl'] ?? 'https://via.placeholder.com/150'),
                                        fit: BoxFit.cover,
                                        onError: (exception, stackTrace) => const NetworkImage('https://via.placeholder.com/150'),
                                      )
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  
                                  // Service Details
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(service['name'] ?? 'N/A', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A))),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            Icon(Icons.schedule, size: 14, color: Colors.grey.shade500),
                                            const SizedBox(width: 4),
                                            Text(service['time'] ?? 'N/A', style: TextStyle(fontSize: 13, color: Colors.grey.shade500, fontWeight: FontWeight.w500)),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text('Rs. ${service['price']}', style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: Color(0xFFC5A880))),
                                      ],
                                    ),
                                  ),
                                  
                                  // 👑 Action Buttons (Admin Edit/Delete + Book)
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      if (isAdmin) 
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              icon: const Icon(Icons.edit_outlined, color: Colors.grey, size: 20),
                                              constraints: const BoxConstraints(),
                                              padding: const EdgeInsets.all(4),
                                              onPressed: () {
                                                Navigator.push(context, MaterialPageRoute(builder: (context) => AddServiceScreen(serviceId: docId, serviceData: service)));
                                              },
                                            ),
                                            IconButton(
                                              icon: Icon(Icons.delete_outline, color: Colors.red.shade300, size: 20),
                                              constraints: const BoxConstraints(),
                                              padding: const EdgeInsets.all(4),
                                              onPressed: () => _deleteService(docId),
                                            ),
                                          ],
                                        )
                                      else 
                                        const SizedBox(height: 28), // Spacer if not admin to keep button alignment
                                      
                                      const SizedBox(height: 12),
                                      
                                      ElevatedButton(
                                        onPressed: () => _checkUserAndBook(context, service),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: const Color(0xFF1A1A1A),
                                          foregroundColor: Colors.white,
                                          elevation: 0,
                                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                                          minimumSize: Size.zero,
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                        ),
                                        child: const Text('Book', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                          childCount: filteredServices.length,
                        ),
                      ),
                    ),
                const SliverToBoxAdapter(child: SizedBox(height: 40)),
              ],
            ),
          );
        },
      ),
    );
  }

  // Helper widget for Drawer items
  Widget _buildDrawerItem(IconData icon, String title, VoidCallback onTap, {Color color = const Color(0xFF1A1A1A)}) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
      leading: Icon(icon, color: color, size: 22),
      title: Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: color, fontSize: 15)),
      onTap: onTap,
    );
  }
}