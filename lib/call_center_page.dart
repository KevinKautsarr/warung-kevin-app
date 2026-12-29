import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'kontak.dart';
import 'sesi.dart';

// Halaman Call Center: menelepon atau mengirim WhatsApp ke warung
class CallCenterPage extends StatelessWidget {
  const CallCenterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return HalamanKontak(
      judul: 'Call Center',
      isi: (kontak) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Icon(Icons.support_agent, size: 64, color: AppColors.sekunder),
          const SizedBox(height: 8),
          const Text(
            'Ada pertanyaan tentang pesanan? Hubungi Warung Kevin.',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          TeksSalin(teks: kontak.nomorRapi, disalin: '+${kontak.nomor}', nama: 'nomor'),
          const SizedBox(height: 16),
          TombolUtama(
            teks: 'Telepon',
            ikon: Icons.call,
            onTekan: () =>
                bukaAtauBeriTahu(context, uriTelepon(kontak.nomor), 'Aplikasi telepon'),
          ),
          const SizedBox(height: 12),
          TombolGaris(
            teks: 'Chat WhatsApp',
            ikon: Icons.chat,
            onTekan: () => bukaAtauBeriTahu(
              context,
              uriWhatsapp(kontak.nomor,
                  'Halo Warung Kevin, saya ${Sesi.nama} ingin bertanya tentang pesanan.'),
              'WhatsApp',
            ),
          ),
        ],
      ),
    );
  }
}
