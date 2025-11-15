// lib/home_page.dart (Versi Premium Visual)
import 'package:flutter/material.dart';
import 'model/activity_model.dart';
import 'add_activity_page.dart';
import 'activity_detail_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<Activity> activities = [];

  // --- Helper Getter ---
  int get totalHours => activities.fold(0, (sum, act) => sum + act.durationHours);
  int get doneCount => activities.where((act) => act.isDone).length;

  // 🚀 Fungsi untuk menambah aktivitas
  Future<void> _navigateToAddActivity() async {
    final result = await Navigator.push<Activity?>(
      context,
      MaterialPageRoute(
        builder: (_) => const AddActivityPage(),
      ),
    );

    if (!mounted) return;

    if (result != null) {
      setState(() => activities.add(result));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('✅ Aktivitas "${result.name}" berhasil ditambahkan!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // 🗑️ Fungsi untuk menghapus aktivitas
  void _deleteActivity(int index) {
    final deletedActivity = activities[index];
    setState(() {
      activities.removeAt(index);
    });
    
    // Tampilkan SnackBar dengan opsi Undo
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Aktivitas "${deletedActivity.name}" dihapus.'),
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              activities.insert(index, deletedActivity);
            });
          },
        ),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    // 🌟 Menggunakan CustomScrollView untuk Header Interaktif
    return Scaffold(
      backgroundColor: colorScheme.surfaceContainerLowest,
      body: CustomScrollView(
        slivers: [
          // 🌟 SliverAppBar dengan Statistik
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            title: activities.isNotEmpty
                ? Text('Total Durasi: $totalHours jam',
                    style: const TextStyle(fontSize: 14))
                : const Text('Student Activity Tracker'),
            centerTitle: true,
            backgroundColor: colorScheme.primary,
            foregroundColor: colorScheme.onPrimary,
            flexibleSpace: FlexibleSpaceBar(
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 16),
              background: Container(
                padding: const EdgeInsets.only(top: 60, left: 20, right: 20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [colorScheme.primary, colorScheme.primary.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Student Activity Tracker',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 10),
                    // Statistik Cepat di Header
                    Row(
                      children: [
                        Icon(Icons.checklist_rounded, color: colorScheme.onPrimaryContainer),
                        const SizedBox(width: 8),
                        Text(
                          '${activities.length} Aktivitas | $doneCount Selesai',
                          style: TextStyle(
                            fontSize: 16,
                            color: colorScheme.onPrimaryContainer,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          // 🌟 SliverList untuk Konten
          SliverPadding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            sliver: activities.isEmpty
                ? SliverFillRemaining(
                    child: _emptyView(context),
                  )
                : _activityList(),
          ),
        ],
      ),
      
      // Floating Action Button
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _navigateToAddActivity,
        icon: const Icon(Icons.add_rounded),
        label: const Text("Tambah Aktivitas"),
        backgroundColor: colorScheme.tertiaryContainer, // Warna FAB yang berbeda (M3)
        foregroundColor: colorScheme.onTertiaryContainer,
        heroTag: 'AddActivityTitle',
      ),
    );
  }

  // --- Widget untuk Tampilan Kosong (Tidak ada perubahan signifikan) ---
  Widget _emptyView(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.event_note_outlined,
                size: 80, color: colorScheme.outline),
            const SizedBox(height: 20),
            Text(
              "Belum ada aktivitas 😴",
              style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: colorScheme.onSurface),
            ),
            const SizedBox(height: 10),
            Text(
              "Tekan tombol ‘Tambah Aktivitas’ untuk mulai mencatat kegiatanmu hari ini.",
              style: TextStyle(
                  fontSize: 14,
                  color: colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 30),
            FilledButton.icon(
              onPressed: _navigateToAddActivity,
              icon: const Icon(Icons.add),
              label: const Text("Tambah Aktivitas Pertama"),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // --- Widget untuk Daftar Aktivitas (Menggunakan Dismissible) ---
  Widget _activityList() {
    final colorScheme = Theme.of(context).colorScheme;
    return SliverList.builder( // Menggunakan SliverList.builder
      itemCount: activities.length,
      itemBuilder: (context, index) {
        final act = activities[index];
        
        // 🌟 Menggunakan Dismissible untuk Swipe-to-Delete
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4.0),
          child: Dismissible(
            key: ValueKey(act.name + index.toString()), // Key unik
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20.0),
              decoration: BoxDecoration(
                color: Colors.red.shade600,
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.delete_forever_rounded, color: Colors.white, size: 30),
            ),
            onDismissed: (direction) {
              _deleteActivity(index); // Panggil fungsi hapus
            },
            child: Card(
              elevation: 3,
              shadowColor: colorScheme.primary.withOpacity(0.2),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
              margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 0),
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () async {
                  final result = await Navigator.push<String?>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ActivityDetailPage(activity: act),
                    ),
                  );
                  
                  if (!mounted) return;
                  // Handle result update/delete di sini
                  if (result == 'delete') {
                    _deleteActivity(index); // Panggil fungsi hapus yang sama
                  } else if (result == 'updated') {
                    setState(() {});
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('✨ Perubahan disimpan')),
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  child: Row(
                    children: [
                      // Ikon Status
                      Container(
                        width: 50,
                        height: 50,
                        decoration: BoxDecoration(
                          color: act.isDone
                              ? Colors.green.withOpacity(0.15)
                              : colorScheme.primary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          act.isDone ? Icons.check_circle_rounded : Icons.pending_rounded,
                          color: act.isDone
                              ? Colors.green
                              : colorScheme.primary.withOpacity(0.8),
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              act.name,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: colorScheme.onSurface,
                                decoration: act.isDone ? TextDecoration.lineThrough : null,
                                decorationColor: Colors.green,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "Kategori: ${act.category} • Durasi: ${act.durationHours} jam",
                              style: TextStyle(
                                color: colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Tanda Selesai
                      if (act.isDone)
                        Icon(Icons.task_alt_rounded, color: Colors.green.shade600, size: 24)
                      else
                        Icon(Icons.chevron_right_rounded, color: colorScheme.outline),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}