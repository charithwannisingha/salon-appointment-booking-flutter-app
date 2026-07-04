import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AddServiceScreen extends StatefulWidget {
  final String? serviceId;
  final Map<String, dynamic>? serviceData;

  const AddServiceScreen({super.key, this.serviceId, this.serviceData});

  @override
  State<AddServiceScreen> createState() => _AddServiceScreenState();
}

class _AddServiceScreenState extends State<AddServiceScreen> {
  final _nameController = TextEditingController();
  final _priceController = TextEditingController();
  final _timeController = TextEditingController();
  final _categoryController = TextEditingController();
  final _imageController = TextEditingController();
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.serviceData != null) {
      _nameController.text = widget.serviceData!['name'] ?? '';
      _priceController.text = widget.serviceData!['price'] ?? '';
      _timeController.text = widget.serviceData!['time'] ?? '';
      _categoryController.text = widget.serviceData!['category'] ?? '';
      _imageController.text = widget.serviceData!['imageUrl'] ?? '';
    }
  }

  Future<void> _saveService() async {
    if (_nameController.text.isEmpty || _priceController.text.isEmpty || _categoryController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all required fields.'), backgroundColor: Colors.orange)
      );
      return;
    }
    
    setState(() => _isLoading = true);
    try {
      String finalImageUrl = _imageController.text.trim();

      // පින්තූර URL එකක් දීලා නැත්නම් Default පින්තූරයක් දැමීම
      if (finalImageUrl.isEmpty) {
        finalImageUrl = 'https://images.unsplash.com/photo-1560066984-138dadb4c035?w=500';
      }

      final data = {
        'name': _nameController.text.trim(),
        'price': _priceController.text.trim(),
        'time': _timeController.text.trim(),
        'category': _categoryController.text.trim(),
        'imageUrl': finalImageUrl,
        'createdAt': Timestamp.now(),
      };

      if (widget.serviceId != null) {
        await FirebaseFirestore.instance.collection('services').doc(widget.serviceId).update(data);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service Updated Successfully! 🎉'), backgroundColor: Colors.green));
      } else {
        await FirebaseFirestore.instance.collection('services').add(data);
        if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Service Added Successfully! 🎉'), backgroundColor: Colors.green));
      }
      
      if (mounted) Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e'), backgroundColor: Colors.red));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F9FB), 
      appBar: AppBar(
        title: Text(widget.serviceId != null ? 'Edit Service' : 'Add New Service'),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 👑 Image Preview Section
            Text("Service Image", style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Colors.grey[700])),
            const SizedBox(height: 10),
            Center(
              child: Container(
                width: double.infinity,
                height: 180,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE5E5EA)),
                  boxShadow: [
                    BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4)),
                  ],
                  image: _imageController.text.isNotEmpty
                      ? DecorationImage(image: NetworkImage(_imageController.text), fit: BoxFit.cover)
                      : null,
                ),
                child: _imageController.text.isEmpty
                    ? Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.image_outlined, size: 40, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Text("Paste an Image URL below to see preview", style: TextStyle(color: Colors.grey[400], fontSize: 13)),
                        ]
                      )
                    : null,
              ),
            ),
            const SizedBox(height: 24),

            // 👑 Image URL Field
            _buildCustomTextField(
              controller: _imageController, 
              label: "Image URL (From Google/Unsplash)", 
              icon: Icons.link,
              onChanged: (val) {
                setState(() {}); // URL එක ගැහුවම Preview එක Update වෙන්න
              }
            ),
            
            const SizedBox(height: 32),
            const Divider(color: Color(0xFFE5E5EA)),
            const SizedBox(height: 24),

            // 👑 Service Details Fields
            _buildCustomTextField(controller: _nameController, label: "Service Name", icon: Icons.spa_outlined),
            const SizedBox(height: 16),
            _buildCustomTextField(controller: _priceController, label: "Price (LKR)", icon: Icons.payments_outlined, keyboardType: TextInputType.number),
            const SizedBox(height: 16),
            _buildCustomTextField(controller: _timeController, label: "Time Duration (e.g., 45 Mins)", icon: Icons.access_time),
            const SizedBox(height: 16),
            _buildCustomTextField(controller: _categoryController, label: "Category (e.g., Hair, Makeup)", icon: Icons.category_outlined),
            
            const SizedBox(height: 40),

            // 👑 Publish Button
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _saveService,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A1A1A), 
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(
                        widget.serviceId != null ? 'Update Service Details' : 'Publish Service',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // 🛠️ Premium Text Field Builder
  Widget _buildCustomTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    Function(String)? onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.015), blurRadius: 8, offset: const Offset(0, 3)),
        ],
      ),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        onChanged: onChanged,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          labelText: label,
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
}