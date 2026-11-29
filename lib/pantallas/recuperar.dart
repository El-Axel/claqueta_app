import 'package:flutter/material.dart';

import '../estilo.dart';
import '../servicios/nube.dart';
import '../tema.dart';
import '../widgets.dart';

// ---------------------------------------------------------------
// RECUPERAR CONTRASEÑA
// 1. En la entrada, "¿Olvidaste tu contraseña?" → escribe el correo →
//    Supabase envía un enlace (con CAPTCHA, para que no lo usen bots).
// 2. El enlace abre la web de Claqueta con una sesión temporal de
//    recuperación → PantallaNuevaClave pide la contraseña nueva.
// 3. Se guarda, se cierra esa sesión y la persona entra en la app con la
//    contraseña nueva.
// ---------------------------------------------------------------

/// Qué trae el enlace con el que se abrió la web.
enum EnlaceRecuperacion { recuperar, vencido }

/// Lee la dirección con la que se abrió la web. Supabase agrega al final
/// "#access_token=…&type=recovery" (enlace válido) o
/// "#error=…&error_code=otp_expired" (enlace vencido o ya usado).
EnlaceRecuperacion? leerEnlaceRecuperacion(Uri uri) {
  Map<String, String> params(String texto) {
    try {
      return Uri.splitQueryString(texto);
    } catch (_) {
      return const {};
    }
  }

  final p = {...uri.queryParameters, ...params(uri.fragment)};
  if (p['type'] == 'recovery' && (p['access_token'] ?? '').isNotEmpty) {
    return EnlaceRecuperacion.recuperar;
  }
  final codigo = p['error_code'] ?? '';
  final error = p['error'] ?? '';
  if (codigo.isNotEmpty || error == 'access_denied') return EnlaceRecuperacion.vencido;
  return null;
}

/// Hoja "¿Olvidaste tu contraseña?": pide el correo y envía el enlace.
Future<void> hojaRecuperar(BuildContext context, {String correoInicial = ''}) {
  return hojaInferior<void>(context, (ctx) => _FormRecuperar(correoInicial: correoInicial));
}

class _FormRecuperar extends StatefulWidget {
  final String correoInicial;
  const _FormRecuperar({required this.correoInicial});

  @override
  State<_FormRecuperar> createState() => _FormRecuperarState();
}

class _FormRecuperarState extends State<_FormRecuperar> {
  late final _correo = TextEditingController(text: widget.correoInicial);
  bool _enviando = false;
  bool _enviado = false;

  @override
  void dispose() {
    _correo.dispose();
    super.dispose();
  }

  Future<void> _enviar() async {
    final correo = _correo.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correo)) {
      mostrarAviso(context, 'Escribe un correo válido');
      return;
    }
    setState(() => _enviando = true);
    try {
      await servicioNube.enviarRecuperacion(correo);
      if (mounted) setState(() => _enviado = true);
    } catch (e) {
      if (mounted) mostrarAviso(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_enviado) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.mark_email_read_outlined, color: Paleta.arena, size: 36),
          const SizedBox(height: 12),
          Text('Revisa tu correo', style: estiloDisplay(tamano: 18)),
          const SizedBox(height: 8),
          Text(
            'Si hay una cuenta con ${_correo.text.trim()}, te llegó un enlace de Claqueta. '
            'Ábrelo (en el celular o en el computador), crea tu contraseña nueva y vuelve '
            'aquí para entrar.\n\nSi no lo ves en unos minutos, revisa la carpeta de spam.',
            style: estiloSuave(tamano: 14),
          ),
          const SizedBox(height: 18),
          BotonClaqueta('Entendido', () => Navigator.pop(context)),
        ],
      );
    }
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('¿Olvidaste tu contraseña?', style: estiloDisplay(tamano: 18)),
        const SizedBox(height: 8),
        Text('Escribe el correo de tu cuenta y te enviaremos un enlace para crear una nueva.',
            style: estiloSuave(tamano: 14)),
        const SizedBox(height: 16),
        TextField(
          controller: _correo,
          enabled: !_enviando,
          autofocus: widget.correoInicial.isEmpty,
          keyboardType: TextInputType.emailAddress,
          autocorrect: false,
          enableSuggestions: false,
          autofillHints: const [AutofillHints.email],
          onSubmitted: (_) => _enviar(),
          decoration: decoracionCampo('Correo', icono: const Icon(Icons.mail_outline)),
        ),
        const SizedBox(height: 16),
        BotonClaqueta(_enviando ? 'Enviando…' : 'Enviar enlace', _enviando ? null : _enviar,
            icono: _enviando ? null : Icons.send_outlined),
        const SizedBox(height: 10),
        Text(
          'Si entraste siempre con Google, usa "Continuar con Google": no necesitas contraseña.',
          style: estiloSuave(tamano: 12),
        ),
      ],
    );
  }
}

/// Página que abre el enlace del correo: crear la contraseña nueva.
class PantallaNuevaClave extends StatefulWidget {
  final bool vencido;
  const PantallaNuevaClave({super.key, this.vencido = false});

  @override
  State<PantallaNuevaClave> createState() => _PantallaNuevaClaveState();
}

class _PantallaNuevaClaveState extends State<PantallaNuevaClave> {
  final _clave = TextEditingController();
  final _repetir = TextEditingController();
  bool _ver = false;
  bool _guardando = false;
  bool _listo = false;

  @override
  void dispose() {
    _clave.dispose();
    _repetir.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (_clave.text.length < 6) {
      mostrarAviso(context, 'La contraseña debe tener al menos 6 caracteres');
      return;
    }
    if (_clave.text != _repetir.text) {
      mostrarAviso(context, 'Las dos contraseñas no coinciden');
      return;
    }
    setState(() => _guardando = true);
    try {
      await servicioNube.guardarClaveNueva(_clave.text);
      if (mounted) setState(() => _listo = true);
    } catch (e) {
      if (mounted) mostrarAviso(context, e.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vencido = widget.vencido || (!_listo && servicioNube.db.auth.currentUser == null);
    return Lienzo(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 28, 24, 24),
              children: [
                Row(
                  children: [
                    Image.asset('assets/icono/isotipo_arena.png', width: 46, height: 46),
                    const SizedBox(width: 10),
                    Text('Claqueta', style: estiloDisplay(tamano: 20)),
                  ],
                ),
                const SizedBox(height: 48),
                if (_listo) ..._hecho() else if (vencido) ..._vencido() else ..._formulario(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _formulario() => [
        Text('Crea tu contraseña nueva', style: estiloDisplay(tamano: 26)),
        const SizedBox(height: 8),
        Text('Usa al menos 6 caracteres. Luego entra en la app con tu correo y esta contraseña.',
            style: estiloSuave(tamano: 15)),
        const SizedBox(height: 28),
        TextField(
          controller: _clave,
          enabled: !_guardando,
          obscureText: !_ver,
          autofillHints: const [AutofillHints.newPassword],
          textInputAction: TextInputAction.next,
          decoration: decoracionCampo('Contraseña nueva', icono: const Icon(Icons.lock_outline))
              .copyWith(
            suffixIcon: IconButton(
              tooltip: _ver ? 'Ocultar contraseña' : 'Ver contraseña',
              icon: Icon(_ver ? Icons.visibility_off_outlined : Icons.visibility_outlined),
              onPressed: () => setState(() => _ver = !_ver),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _repetir,
          enabled: !_guardando,
          obscureText: !_ver,
          autofillHints: const [AutofillHints.newPassword],
          onSubmitted: (_) => _guardar(),
          decoration: decoracionCampo('Repite la contraseña', icono: const Icon(Icons.lock_outline)),
        ),
        const SizedBox(height: 20),
        BotonClaqueta(_guardando ? 'Guardando…' : 'Guardar contraseña',
            _guardando ? null : _guardar),
      ];

  List<Widget> _hecho() => [
        const Icon(Icons.check_circle_outline, color: Paleta.arena, size: 44),
        const SizedBox(height: 14),
        Text('¡Listo! Contraseña actualizada', style: estiloDisplay(tamano: 24)),
        const SizedBox(height: 8),
        Text(
          'Abre la app de Claqueta en tu celular y entra con tu correo y la contraseña nueva. '
          'Ya puedes cerrar esta página.',
          style: estiloSuave(tamano: 15),
        ),
      ];

  List<Widget> _vencido() => [
        const Icon(Icons.link_off, color: Paleta.terracota, size: 44),
        const SizedBox(height: 14),
        Text('Este enlace ya no sirve', style: estiloDisplay(tamano: 24)),
        const SizedBox(height: 8),
        Text(
          'Los enlaces de recuperación vencen en una hora y solo se pueden usar una vez. '
          'En la app, toca "¿Olvidaste tu contraseña?" para recibir uno nuevo.',
          style: estiloSuave(tamano: 15),
        ),
      ];
}
