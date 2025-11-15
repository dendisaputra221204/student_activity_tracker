// lib/activity_detail_page_sketched.dart (Gaya Unik)
import 'package:flutter/material.dart';
import 'model/activity_model.dart';

class ActivityDetailPage extends StatefulWidget {
  final Activity activity;
  const ActivityDetailPage({super.key, required this.activity});

  @override
  State<ActivityDetailPage> createState() => _ActivityDetailPageState();
}

class _ActivityDetailPageState extends State<ActivityDetailPage> with SingleTickerProviderStateMixin {
  // --- KONSTAN DAN STATE ---
  final Color primaryColor = const Color.fromARGB(255, 55, 0, 255); // Kuning-oranye yang cerah
  final Color secondaryColor = Colors.brown.shade800; // Warna tinta (gelap)
  final Color deleteColor = const Color.fromARGB(255, 47, 50, 211);
  final double borderRadiusValue = 8.0;

  late Activity activityCopy;
  late AnimationController _animationController;
  
  // State untuk efek press pada FAB
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    activityCopy = Activity(
      name: widget.activity.name,
      category: widget.activity.category,
      durationHours: widget.activity.durationHours,
      isDone: widget.activity.isDone,
      note: widget.activity.note,
    );
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 100),
      vsync: this,
      lowerBound: 0.95,
      upperBound: 1.0,
    )..addListener(() {
      setState(() {
        _scale = _animationController.value;
      });
    });
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  // --- LOGIKA AKSI ---

  void _toggleStatus() {
    setState(() {
      activityCopy.isDone = !activityCopy.isDone;
    });
    _saveChanges();
  }

  void _saveChanges() {
    widget.activity.isDone = activityCopy.isDone;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          activityCopy.isDone ? 'Aktivitas Selesai dicoret! ✔️' : 'Aktivitas dihidupkan kembali! 💡',
          style: TextStyle(color: secondaryColor),
        ),
        backgroundColor: primaryColor.withOpacity(0.9),
        duration: const Duration(seconds: 1),
      ),
    );
    Navigator.pop(context, 'updated');
  }

  void _confirmDelete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Robek Halaman?', style: TextStyle(color: deleteColor)),
        content: const Text('Apakah Anda yakin ingin menghapus aktivitas ini?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('Batal', style: TextStyle(color: primaryColor))),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: deleteColor,
              foregroundColor: Colors.white,
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      if (!mounted) return;
      Navigator.pop(context, 'delete');
    }
  }

  // --- WIDGET CUSTOM GAYA SKETCHED ---

  Widget _buildInfoTile(IconData icon, String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      margin: const EdgeInsets.only(bottom: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(borderRadiusValue),
        border: Border.all(color: secondaryColor.withOpacity(0.5), width: 1.5), // Border tinta
        boxShadow: [
          // Shadow yang tebal di satu sisi, memberi kesan kertas
          BoxShadow(
            color: secondaryColor.withOpacity(0.2),
            offset: const Offset(4, 4),
            blurRadius: 0,
            spreadRadius: 0,
          ),
        ],
      ),
      child: Row(
        children: [
          Icon(icon, color: primaryColor, size: 24),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade600, fontStyle: FontStyle.italic),
                ),
                const SizedBox(height: 2),
                Text(
                  value,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: secondaryColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDone = activityCopy.isDone;

    return Scaffold(
      backgroundColor: Colors.grey.shade100, // Background seperti kertas
      appBar: AppBar(
        title: const Text('Detail Halaman'),
        backgroundColor: primaryColor,
        foregroundColor: secondaryColor,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. HEADER NAMA AKTIVITAS (Sticker Style)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              margin: const EdgeInsets.only(bottom: 25),
              decoration: BoxDecoration(
                color: primaryColor.withOpacity(0.2), // Warna dasar yang lebih kalem
                borderRadius: BorderRadius.circular(borderRadiusValue * 2),
                border: Border.all(color: primaryColor.withOpacity(0.5), width: 2),
              ),
              child: Text(
                activityCopy.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: secondaryColor,
                  decoration: isDone ? TextDecoration.lineThrough : null, // Coret jika selesai
                  decorationColor: deleteColor,
                  decorationThickness: 2.0,
                ),
              ),
            ),

            // 2. DETAIL INFORMASI
            _buildInfoTile(
              Icons.category_outlined,
              'Kategori',
              activityCopy.category,
            ),
            _buildInfoTile(
              Icons.hourglass_empty,
              'Durasi',
              '${activityCopy.durationHours} Jam',
            ),
            _buildInfoTile(
              isDone ? Icons.assignment_turned_in_outlined : Icons.assignment_outlined,
              'Status',
              isDone ? 'Selesai' : 'Belum Selesai',
            ),

            // 3. CATATAN (Gaya Post-it)
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.only(left: 5.0),
              child: Text(
                'Catatan:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: secondaryColor),
              ),
            ),
            const Divider(color: Colors.grey, height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.yellow.shade100, // Warna Post-it
                borderRadius: BorderRadius.circular(borderRadiusValue / 2),
                border: Border.all(color: secondaryColor.withOpacity(0.3)),
              ),
              child: Text(
                activityCopy.note ?? 'Tidak ada catatan.',
                style: TextStyle(fontSize: 15, color: secondaryColor),
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
      
      // 4. FLOATING ACTION BUTTON (Toggle Status)
      floatingActionButton: Transform.scale(
        scale: _scale,
        child: FloatingActionButton.extended(
          onPressed: () {
            _animationController.forward().then((_) => _animationController.reverse());
            _toggleStatus();
          },
          label: Text(
            isDone ? 'Batalkan Selesai' : 'Tandai Selesai',
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
          ),
          icon: Icon(isDone ? Icons.replay : Icons.brush_outlined, color: Colors.white),
          backgroundColor: isDone ? Colors.green.shade600 : primaryColor,
          // Bentuk yang lebih berkarakter
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadiusValue * 2),
            side: BorderSide(color: secondaryColor, width: 2),
          ),
          elevation: 5,
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,

      // 5. BOTTOM BUTTONS (Hapus)
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 10),
        child: OutlinedButton.icon(
          onPressed: _confirmDelete,
          icon: Icon(Icons.delete_sweep_outlined, size: 20),
          label: const Text('Hapus Aktivitas'),
          style: OutlinedButton.styleFrom(
            foregroundColor: deleteColor,
            side: BorderSide(color: deleteColor, width: 2),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadiusValue)),
            padding: const EdgeInsets.symmetric(vertical: 15),
          ),
        ),
      ),
    );
  }
}