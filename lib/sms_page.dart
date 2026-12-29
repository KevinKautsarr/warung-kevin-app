import 'package:flutter/material.dart';
import 'app_colors.dart';
import 'komponen.dart';
import 'kontak.dart';

// Halaman SMS Center: pesan ditulis di sini lalu dikirim dari aplikasi SMS di HP
class SmsPage extends StatefulWidget {
  const SmsPage({super.key});

  @override
  State<SmsPage> createState() => _SmsPageState();
}

class _SmsPageState extends State<SmsPage> {
  final _pesan = TextEditingController();
  String? _salah;

  @override
  void dispose() {
    _pesan.dispose();
    super.dispose();
  }

  void _kirim(String nomor) {
    final pesan = _pesan.text.trim();
    setState(() => _salah = pesan.isEmpty ? 'Isi pesan dulu' : null);
    if (pesan.isNotEmpty) {
      bukaAtauBeriTahu(context, uriSms(nomor, pesan), 'Aplikasi SMS');
    }
  }

  @override
  Widget build(BuildContext context) {
    return HalamanKontak(
      judul: 'SMS Center',
      isi: (kontak) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('Kirim SMS ke Warung Kevin', textAlign: TextAlign.center),
          TeksSalin(teks: kontak.nomorRapi, disalin: '+${kontak.nomor}', nama: 'nomor'),
          const SizedBox(height: 12),
          TextField(
            controller: _pesan,
            minLines: 3,
            maxLines: 6,
            maxLength: 300,
            onChanged: (_) {
              if (_salah != null) setState(() => _salah = null);
            },
            decoration: InputDecoration(
              labelText: 'Isi pesan',
              alignLabelWithHint: true,
              errorText: _salah,
            ),
          ),
          const SizedBox(height: 8),
          TombolUtama(
            teks: 'Buka Aplikasi SMS',
            ikon: Icons.sms,
            onTekan: () => _kirim(kontak.nomor),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tekan kirim di aplikasi SMS untuk mengirim pesannya.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.teksRedup),
          ),
        ],
      ),
    );
  }
}
