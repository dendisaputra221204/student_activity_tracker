// lib/add_activity_page.dart (Versi Premium Ultra - Lebih Lengkap & M3 Konsisten)
import 'package:flutter/material.dart';
import 'model/activity_model.dart'; // Pastikan path ini benar

// Definisi Konstanta (Tetap)
const double _borderRadiusLarge = 20.0;
const double _paddingLarge = 24.0;
const double _spacingMedium = 16.0;

class AddActivityPage extends StatefulWidget {
  const AddActivityPage({super.key});

  @override
  State<AddActivityPage> createState() => _AddActivityPageState();
}

class _AddActivityPageState extends State<AddActivityPage> {
  // Controllers dan Key
  final _nameController = TextEditingController();
  final _noteController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  // State
  String _category = 'Belajar';
  double _duration = 2; // Duration dalam jam
  bool _isDone = false;

  final List<String> _categories = [
    'Belajar',
    'Ibadah',
    'Olahraga',
    'Hiburan',
    'Lainnya'
  ];

  // Helper: Mendapatkan Icon berdasarkan kategori
  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Belajar':
        return Icons.school_rounded;
      case 'Ibadah':
        return Icons.self_improvement_rounded;
      case 'Olahraga':
        return Icons.fitness_center_rounded;
      case 'Hiburan':
        return Icons.movie_filter_rounded;
      default:
        return Icons.category_rounded;
    }
  }

  // --- Fungsi Simpan ---
  void _save() {
    if (_formKey.currentState!.validate()) {
      // Pastikan durasi minimal 1
      if (_duration < 1) {
        // Tampilkan snackbar jika validasi durasi gagal (meskipun slider tidak memungkinkan)
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Durasi minimal adalah 1 jam.')),
        );
        return;
      }

      final newActivity = Activity(
        name: _nameController.text.trim(),
        category: _category,
        // Durasi harus diubah ke int untuk Activity model
        durationHours: _duration.round(), 
        isDone: _isDone,
        // Catatan null jika kosong
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
      );

      // Mengembalikan objek Activity melalui Navigator.pop
      Navigator.pop(context, newActivity);
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  // --- Widget Pembantu ---

  // Dekorasi Input Material 3
  InputDecoration _inputDecoration(ColorScheme colorScheme, {
    required String label,
    String? hint,
    IconData? icon,
    bool isDense = false, // Menambahkan opsi isDense
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon != null ? Icon(icon, color: colorScheme.primary) : null,
      fillColor: colorScheme.surfaceVariant.withOpacity(0.5), // Menggunakan surfaceVariant
      filled: true,
      isDense: isDense,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_borderRadiusLarge / 2),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_borderRadiusLarge / 2),
        borderSide: BorderSide(color: colorScheme.primary, width: 2.0),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(_borderRadiusLarge / 2),
        borderSide: BorderSide(color: colorScheme.error, width: 2.0),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    );
  }
  
  // Widget Pembantu untuk Judul Bagian
  Widget _buildSectionHeader(ColorScheme colorScheme, String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0, top: 10.0),
      child: Row(
        children: [
          Icon(icon, color: colorScheme.primary, size: 28),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  // Widget untuk Slider Durasi dalam Card
  Widget _buildDurationSliderCard(ColorScheme colorScheme) {
    return Card(
      elevation: 4, // Menggunakan elevasi yang sedikit lebih kecil
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(_borderRadiusLarge),
        side: BorderSide(color: colorScheme.outlineVariant.withOpacity(0.5), width: 1.0),
      ),
      color: colorScheme.surface, // Menggunakan surface untuk Card
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Estimasi Durasi (Jam)',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: colorScheme.onSurface),
                ),
                AnimatedDefaultTextStyle(
                  duration: const Duration(milliseconds: 250),
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 32,
                    color: colorScheme.primary,
                  ),
                  child: Text('${_duration.round()}'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Slider(
              value: _duration,
              min: 1,
              max: 8,
              divisions: 7,
              label: '${_duration.round()} Jam',
              activeColor: colorScheme.primary,
              inactiveColor: colorScheme.primary.withOpacity(0.3),
              thumbColor: colorScheme.primary,
              onChanged: (v) => setState(() => _duration = v),
            ),
            Center(
                child: Text('Minimal 1 jam, Maksimal 8 jam',
                    style: TextStyle(color: colorScheme.onSurfaceVariant))),
          ],
        ),
      ),
    );
  }

  // Widget untuk Status Penyelesaian (Checkbox List Tile)
  Widget _buildCompletionStatusCard(ColorScheme colorScheme) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_borderRadiusLarge / 2)),
      color: colorScheme.surface,
      child: CheckboxListTile(
        title: const Text('Tandai Selesai Sekarang', style: TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Text(_isDone ? 'Aktivitas sudah diselesaikan.' : 'Aktivitas belum diselesaikan.'),
        value: _isDone,
        onChanged: (v) => setState(() => _isDone = v!),
        activeColor: colorScheme.tertiary, // Menggunakan warna tersier yang menyegarkan
        checkColor: colorScheme.onTertiary,
        tileColor: colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(_borderRadiusLarge / 2)),
        secondary: Icon(
          _isDone ? Icons.task_alt : Icons.hourglass_empty,
          color: _isDone ? colorScheme.tertiary : colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  // --- Build Utama ---
  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final Color primaryColor = colorScheme.primary;
    
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 200.0,
            pinned: true,
            // 🌟 Penambahan Tombol Close yang Jelas
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.pop(context),
              color: Colors.white,
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text('Buat Jadwal Baru', style: TextStyle(fontWeight: FontWeight.bold)),
              centerTitle: true,
              titlePadding: const EdgeInsets.only(bottom: 16),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [primaryColor, primaryColor.withOpacity(0.8)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Icon(
                  Icons.playlist_add_check_rounded,
                  size: 100,
                  color: Colors.white70,
                ),
              ),
            ),
            backgroundColor: primaryColor,
            foregroundColor: Colors.white,
          ),
          SliverList(
            delegate: SliverChildListDelegate(
              [
                Padding(
                  padding: const EdgeInsets.all(_paddingLarge),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. Nama Aktivitas
                        _buildSectionHeader(colorScheme, 'Detail Aktivitas', Icons.edit_note_rounded),
                        TextFormField(
                          controller: _nameController,
                          decoration: _inputDecoration(
                            colorScheme,
                            label: 'Nama Aktivitas',
                            hint: 'Misalnya: Belajar Flutter selama 2 jam',
                            icon: Icons.title,
                          ),
                          textInputAction: TextInputAction.next,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Nama aktivitas tidak boleh kosong.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: _spacingMedium),

                        // 5. Catatan Tambahan (Dipindahkan di bawah Nama agar alurnya lebih baik)
                        TextFormField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: _inputDecoration(
                            colorScheme,
                            label: 'Catatan Tambahan',
                            hint: 'Opsional: Detail atau catatan tentang aktivitas...',
                            icon: Icons.comment_rounded,
                          ),
                          keyboardType: TextInputType.multiline,
                        ),
                        const SizedBox(height: _paddingLarge),

                        // 2. Kategori Aktivitas (SegmentedButton M3)
                        _buildSectionHeader(colorScheme, 'Pilih Kategori', Icons.widgets_rounded),
                        Center(
                          child: SegmentedButton<String>(
                            segments: _categories.map((c) {
                              return ButtonSegment<String>(
                                value: c,
                                label: Text(c, style: const TextStyle(fontSize: 14)),
                                icon: Icon(_getCategoryIcon(c)),
                              );
                            }).toList(),
                            selected: {_category},
                            onSelectionChanged: (Set<String> newSelection) {
                              setState(() {
                                _category = newSelection.first;
                              });
                            },
                            style: SegmentedButton.styleFrom(
                              foregroundColor: colorScheme.onSurface,
                              selectedForegroundColor: colorScheme.onPrimary,
                              selectedBackgroundColor: colorScheme.primary,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(_borderRadiusLarge),
                              ),
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                            ),
                            emptySelectionAllowed: false, // Pastikan selalu ada yang terpilih
                            showSelectedIcon: false,
                          ),
                        ),
                        const SizedBox(height: _paddingLarge + 10),

                        // 3. Durasi (Jam) - Dengan Visual Card Dinamis
                        _buildSectionHeader(colorScheme, 'Estimasi Durasi', Icons.access_time_filled),
                        _buildDurationSliderCard(colorScheme),
                        const SizedBox(height: _paddingLarge),

                        // 4. Status Aktivitas (Checkbox List Tile)
                        _buildSectionHeader(colorScheme, 'Status Penyelesaian', Icons.done_all_rounded),
                        _buildCompletionStatusCard(colorScheme),
                        const SizedBox(height: _paddingLarge * 2),

                        // 6. Tombol Simpan
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: FilledButton.icon( // Menggunakan FilledButton.icon (M3 Standard)
                            onPressed: _save,
                            icon: const Icon(Icons.check_circle_outline, size: 24.0),
                            label: const Text(
                              'Simpan Jadwal Baru',
                              style: TextStyle(fontSize: 18.0, fontWeight: FontWeight.bold),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: colorScheme.primary,
                              foregroundColor: colorScheme.onPrimary,
                              elevation: 4,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(_borderRadiusLarge / 2),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: _paddingLarge), // Ruang ekstra
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
