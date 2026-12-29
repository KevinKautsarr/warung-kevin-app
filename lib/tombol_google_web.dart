import 'dart:async';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:google_sign_in_web/web_only.dart' as web;
import 'google_akun.dart';
import 'server.dart';

// Di browser, Google mewajibkan tombol buatannya sendiri
Widget tombolGoogleWeb(ValueChanged<String> onToken) => _TombolWeb(onToken);

class _TombolWeb extends StatefulWidget {
  final ValueChanged<String> onToken;
  const _TombolWeb(this.onToken);

  @override
  State<_TombolWeb> createState() => _TombolWebState();
}

class _TombolWebState extends State<_TombolWeb> {
  StreamSubscription<GoogleSignInAuthenticationEvent>? _pemantau;
  String? _gagal;

  @override
  void initState() {
    super.initState();
    _siapkan();
  }

  @override
  void dispose() {
    _pemantau?.cancel();
    super.dispose();
  }

  Future<void> _siapkan() async {
    try {
      await GoogleAkun.siapkan();
      if (!mounted) return;
      setState(() => _pemantau =
          GoogleSignIn.instance.authenticationEvents.listen((kejadian) {
            if (kejadian is! GoogleSignInAuthenticationEventSignIn) return;
            final token = kejadian.user.authentication.idToken;
            if (token != null) widget.onToken(token);
          }, onError: (_) {}));
    } on ServerGagal catch (e) {
      if (mounted) setState(() => _gagal = e.pesan);
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 44,
        child: Center(
          child: _gagal != null
              ? Text(_gagal!, textAlign: TextAlign.center)
              : _pemantau == null
                  ? null
                  : web.renderButton(
                      // Bentuk ikon tidak berubah menjadi nama akun, jadi ukurannya tetap
                      configuration: web.GSIButtonConfiguration(
                        type: web.GSIButtonType.icon,
                        shape: web.GSIButtonShape.pill,
                        size: web.GSIButtonSize.large,
                      ),
                    ),
        ),
      );
}
