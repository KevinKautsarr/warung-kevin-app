import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'sesi.dart';

// Satu pilihan menu, dipakai di menu kanan atas dan di halaman Akun
typedef PilihanMenu = ({IconData ikon, String teks, VoidCallback aksi});

// Halaman Akun: nama pembeli dan semua pilihan menu
class AkunPage extends StatelessWidget {
  final List<PilihanMenu> menu;
  final VoidCallback onLogout;

  const AkunPage({super.key, required this.menu, required this.onLogout});

  @override
  Widget build(BuildContext context) {
    final nama = Sesi.nama.trim();
    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: IsiTengah(
        // Dibuat di dalam body agar jarak bawahnya mengikuti menu bawah
        child: Builder(
          builder: (context) => ListView(
            padding: jarakHalaman(context),
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.persik,
                  borderRadius: BorderRadius.circular(28),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.utama,
                      foregroundColor: Colors.white,
                      child: ExcludeSemantics(
                        child: Text(
                          nama.isEmpty ? 'W' : nama.characters.first.toUpperCase(),
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        nama.isEmpty ? 'Pembeli Warung Kevin' : nama,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                  ],
                ),
              ),
              Card(
                margin: const EdgeInsets.only(bottom: 16),
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (final (i, pilihan) in menu.indexed) ...[
                      if (i > 0) const Divider(height: 1, indent: 76),
                      ListTile(
                        contentPadding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
                        leading: IkonBulat(pilihan.ikon),
                        title: Text(
                          pilihan.teks,
                          style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                        ),
                        trailing:
                            const Icon(Icons.chevron_right_rounded, color: AppColors.teksRedup),
                        onTap: pilihan.aksi,
                      ),
                    ],
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: onLogout,
                icon: const Icon(Icons.logout_rounded, size: 20),
                label: const Text('Logout'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.bahaya,
                  backgroundColor: AppColors.bahayaLembut,
                  side: BorderSide.none,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
