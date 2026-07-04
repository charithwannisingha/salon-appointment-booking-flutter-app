import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';

class BookingScreen extends StatefulWidget {
  final Map<String, dynamic> serviceData; 
  const BookingScreen({super.key, required this.serviceData});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedTime;
  String? _selectedStylist;
  String _selectedPaymentMethod = 'Pay at Salon';
  bool _isLoading = false;

  final _phoneController = TextEditingController();
  final _idController = TextEditingController();

  final List<String> stylists = ['Ms. Silva', 'Mr. Perera', 'Mrs. Fernando'];
  final List<String> timeSlots = ['09:00 AM', '10:00 AM', '11:00 AM', '01:00 PM', '02:00 PM', '03:00 PM'];

  @override
  void dispose() {
    _phoneController.dispose();
    _idController.dispose();
    super.dispose();
  }

  Future<void> _saveBookingToFirestore() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      
      final String serviceName = widget.serviceData['name'] ?? 'Unknown Service';
      final String price = widget.serviceData['price']?.toString() ?? '0';

      await FirebaseFirestore.instance.collection('appointments').add({
        'userId': user?.uid,
        'userEmail': user?.email,
        'serviceName': serviceName,
        'date': DateFormat('yyyy-MM-dd').format(_selectedDate),
        'time': _selectedTime,
        'stylist': _selectedStylist,
        'price': price,
        'paymentMethod': _selectedPaymentMethod,
        'phoneNumber': _phoneController.text.trim(), 
        'idNumber': _idController.text.trim(),       
        'status': 'Pending',
        'createdAt': Timestamp.now(),
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Appointment booked successfully! 🎉', style: TextStyle(fontWeight: FontWeight.w500)),
            backgroundColor: const Color(0xFFC5A880),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          )
        );
        Navigator.pop(context);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: $e'), 
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
          )
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showCardPaymentBottomSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            top: 32, left: 24, right: 24,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40, height: 4,
                    margin: const EdgeInsets.only(bottom: 24),
                    decoration: BoxDecoration(color: Colors.grey.shade300, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
                Text('Secure Payment', style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('Enter details to complete your booking.', style: TextStyle(color: Colors.grey.shade600, fontSize: 14)),
                const SizedBox(height: 32),
                
                _buildPremiumTextField(
                  label: 'Card Number',
                  hint: '1234 5678 9101 1121',
                  icon: Icons.credit_card,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
                
                Row(
                  children: [
                    Expanded(
                      child: _buildPremiumTextField(
                        label: 'Expiry',
                        hint: 'MM/YY',
                        icon: Icons.calendar_month,
                        keyboardType: TextInputType.datetime,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildPremiumTextField(
                        label: 'CVV',
                        hint: '123',
                        icon: Icons.security,
                        keyboardType: TextInputType.number,
                        obscureText: true,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 36),
                
                SizedBox(
                  width: double.infinity, height: 54,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _saveBookingToFirestore();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1A1A1A), 
                      foregroundColor: Colors.white, 
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                      elevation: 0
                    ),
                    child: Text('Pay Rs. ${widget.serviceData['price']}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        );
      },
    );
  }

  void _handleBookingConfirmation() {
    if (_phoneController.text.trim().isEmpty || _idController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Phone number and ID number are required.'), 
          backgroundColor: Colors.red.shade400,
          behavior: SnackBarBehavior.floating,
        )
      );
      return;
    }

    if (_selectedTime == null || _selectedStylist == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Stylist and Time.'), 
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
        )
      );
      return;
    }

    if (_selectedPaymentMethod == 'Pay Now (Demo)') {
      _showCardPaymentBottomSheet(context);
    } else {
      _saveBookingToFirestore();
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF1A1A1A), 
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Widget _buildPremiumTextField({
    TextEditingController? controller,
    required String label,
    String? hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    bool obscureText = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          labelStyle: TextStyle(color: Colors.grey[500], fontSize: 13),
          prefixIcon: Icon(icon, color: const Color(0xFFC5A880), size: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final String serviceName = widget.serviceData['name'] ?? 'Unknown Service';
    final String servicePrice = widget.serviceData['price']?.toString() ?? '0';

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB),
      appBar: AppBar(
        title: const Text('Book Appointment'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: _isLoading 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFFC5A880))) 
          : SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Service Header Card
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A1A1A),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(color: const Color(0xFFC5A880).withOpacity(0.15), blurRadius: 15, offset: const Offset(0, 8))
                      ]
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(serviceName, style: GoogleFonts.playfairDisplay(fontSize: 24, fontWeight: FontWeight.w700, color: Colors.white)),
                        const SizedBox(height: 8),
                        Text('Total: Rs. $servicePrice', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: Color(0xFFC5A880))),
                      ],
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Section: Client Details
                  _buildSectionTitle('Client Details'),
                  const SizedBox(height: 16),
                  _buildPremiumTextField(
                    controller: _phoneController,
                    label: 'Phone Number *',
                    icon: Icons.phone_outlined,
                    keyboardType: TextInputType.phone,
                  ),
                  const SizedBox(height: 16),
                  _buildPremiumTextField(
                    controller: _idController,
                    label: 'ID Number (NIC) *',
                    icon: Icons.badge_outlined,
                  ),
                  const SizedBox(height: 32),
                  
                  // Section: Date
                  _buildSectionTitle('Select Date'),
                  const SizedBox(height: 16),
                  GestureDetector(
                    onTap: () => _selectDate(context),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 20),
                      decoration: BoxDecoration(
                        color: Colors.white, 
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3))],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(DateFormat('EEEE, MMMM d, y').format(_selectedDate), style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: Color(0xFF1A1A1A))),
                          const Icon(Icons.calendar_month, size: 20, color: Color(0xFFC5A880)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Section: Stylist
                  _buildSectionTitle('Select Stylist'),
                  const SizedBox(height: 16),
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: DropdownButtonFormField<String>(
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.person_outline, color: Color(0xFFC5A880), size: 20),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
                        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                      ),
                      icon: const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
                      value: _selectedStylist,
                      hint: const Text('Choose a professional', style: TextStyle(fontSize: 14, color: Colors.grey)),
                      items: stylists.map((s) => DropdownMenuItem(value: s, child: Text(s, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)))).toList(),
                      onChanged: (val) => setState(() => _selectedStylist = val),
                    ),
                  ),
                  const SizedBox(height: 32),
                  
                  // Section: Time
                  _buildSectionTitle('Available Time'),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 3, childAspectRatio: 2.2, crossAxisSpacing: 12, mainAxisSpacing: 12),
                    itemCount: timeSlots.length,
                    itemBuilder: (context, index) {
                      final time = timeSlots[index];
                      final isSelected = _selectedTime == time;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedTime = time),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF1A1A1A) : Colors.white, 
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: isSelected ? const Color(0xFF1A1A1A) : Colors.grey.shade200),
                            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8, offset: const Offset(0, 2))] : [],
                          ),
                          alignment: Alignment.center,
                          child: Text(time, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500, fontSize: 13)),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),

                  // Section: Payment
                  _buildSectionTitle('Payment Method'),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _buildPaymentOption('Pay Now', Icons.credit_card, 'Pay Now (Demo)'),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildPaymentOption('Pay at Salon', Icons.storefront, 'Pay at Salon'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 48),
                  
                  // Action Button
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _handleBookingConfirmation,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1A1A1A), 
                        foregroundColor: Colors.white, 
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)), 
                        elevation: 0
                      ),
                      child: const Text('Confirm Booking', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFF1A1A1A)));
  }

  Widget _buildPaymentOption(String title, IconData icon, String methodValue) {
    final isSelected = _selectedPaymentMethod == methodValue;
    return GestureDetector(
      onTap: () => setState(() => _selectedPaymentMethod = methodValue),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF1A1A1A) : Colors.white,
          border: Border.all(color: isSelected ? const Color(0xFF1A1A1A) : Colors.grey.shade200, width: 1.5),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(icon, color: isSelected ? const Color(0xFFC5A880) : Colors.grey.shade600, size: 28),
            const SizedBox(height: 12),
            Text(title, style: TextStyle(fontWeight: FontWeight.w500, color: isSelected ? Colors.white : Colors.black87, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}