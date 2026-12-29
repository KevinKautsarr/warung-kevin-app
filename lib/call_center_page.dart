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
          const Center(child: IkonBulat(Icons.support_agent_rounded, ukuran: 104)),
          const SizedBox(height: 20),
          Text(
            'Ada pertanyaan tentang pesanan?',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleLarge,
          ),
          const SizedBox(height: 4),
          const Text(
            'Hubungi Warung Kevin lewat telepon atau WhatsApp.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.teksRedup),
          ),
          const SizedBox(height: 20),
          TeksSalin(teks: kontak.nomorRapi, disalin: '+${kontak.nomor}', nama: 'nomor'),
          const SizedBox(height: 16),
          TombolUtama(
            teks: 'Telepon',
            ikon: Icons.call_rounded,
            onTekan: () =>
                bukaAtauBeriTahu(context, uriTelepon(kontak.nomor), 'Aplikasi telepon'),
          ),
          const SizedBox(height: 12),
          TombolGaris(
            teks: 'Chat WhatsApp',
            ikon: Icons.chat_rounded,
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
