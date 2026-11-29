import 'package:flutter/material.dart';
import '../tema.dart';
import '../tienda.dart';
import '../util.dart';
import '../widgets.dart';
import '../estilo.dart';
import 'agendar_trabajo.dart';
import 'detalle_trabajo.dart';

// ---------------------------------------------------------------
// CALENDARIO COMPLETO: el mes entero de un vistazo.
// - Cada día con trabajos muestra puntos (hasta 3).
// - Flechas para cambiar de mes; "Hoy" vuelve al mes actual.
// - "Próximo rodaje" salta al mes del siguiente trabajo, aunque esté a
//   meses de distancia.
// - Al tocar un día se ven sus trabajos debajo y se puede agendar ahí.
// ---------------------------------------------------------------

class PantallaCalendario extends StatefulWidget {
  final DateTime? fechaInicial;
  const PantallaCalendario({super.key, this.fechaInicial});

  @override
  State<PantallaCalendario> createState() => _PantallaCalendarioState();
}

/// Las 6 semanas (42 días, de lunes a domingo) que muestra la cuadrícula del
/// mes de [mes]. Incluye los días del mes anterior y del siguiente que
/// completan la primera y la última semana.
List<DateTime> diasDeCuadricula(DateTime mes) {
  final primero = DateTime(mes.year, mes.month, 1);
  final inicio = primero.subtract(Duration(days: primero.weekday - 1));
  // Se suma por fecha (no por horas) para no fallar con cambios de horario.
  return [for (int i = 0; i < 42; i++) DateTime(inicio.year, inicio.month, inicio.day + i)];
}

class _PantallaCalendarioState extends State<PantallaCalendario> {
  late DateTime _seleccionado = soloFecha(widget.fechaInicial ?? DateTime.now());
  late DateTime _mes = DateTime(_seleccionado.year, _seleccionado.month);

  void _moverMes(int delta) =>
      setState(() => _mes = DateTime(_mes.year, _mes.month + delta));

  void _irA(DateTime fecha) => setState(() {
        _seleccionado = soloFecha(fecha);
        _mes = DateTime(fecha.year, fecha.month);
      });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: tienda,
      builder: (context, _) {
        final hoy = soloFecha(DateTime.now());
        final dias = diasDeCuadricula(_mes);
        final delDia = tienda.trabajosDelDia(_seleccionado);
        final cruces = tienda.idsEnConflicto();
        final delMes = tienda.trabajos
            .where((t) => t.fecha.year == _mes.year && t.fecha.month == _mes.month)
            .length;
        final proximos = tienda.proximos;
        final siguiente = proximos.isEmpty ? null : proximos.first;
        final enEsteMes = siguiente != null &&
            siguiente.fecha.year == _mes.year &&
            siguiente.fecha.month == _mes.month;

        return Lienzo(
          appBar: barra('Calendario'),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(22, 8, 22, 40),
            children: [
              // ---- Mes y flechas ----
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${mesesLargos[_mes.month - 1][0].toUpperCase()}${mesesLargos[_mes.month - 1].substring(1)} ${_mes.year}',
                          style: estiloDisplay(tamano: 22),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          delMes == 0
                              ? 'Sin trabajos este mes'
                              : '$delMes ${delMes == 1 ? 'trabajo' : 'trabajos'} este mes',
                          style: estiloSuave(tamano: 13),
                        ),
                      ],
                    ),
                  ),
                  BotonCirculo(Icons.chevron_left, () => _moverMes(-1), tamano: 40),
                  const SizedBox(width: 8),
                  BotonCirculo(Icons.chevron_right, () => _moverMes(1), tamano: 40),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: [
                  if (_mes.year != hoy.year || _mes.month != hoy.month || _seleccionado != hoy)
                    ActionChip(
                      avatar: const Icon(Icons.today, size: 16, color: Paleta.arena),
                      label: const Text('Hoy'),
                      onPressed: () => _irA(hoy),
                    ),
                  if (siguiente != null && !enEsteMes)
                    ActionChip(
                      avatar: const Icon(Icons.movie_creation_outlined,
                          size: 16, color: Paleta.arena),
                      label: Text('Próximo rodaje · ${fechaCorta(siguiente.fecha)}'),
                      onPressed: () => _irA(siguiente.fecha),
                    ),
                ],
              ),
              const SizedBox(height: 14),

              // ---- Cuadrícula del mes ----
              TarjetaSuave(
                relleno: const EdgeInsets.fromLTRB(10, 14, 10, 10),
                child: Column(
                  children: [
                    Row(
                      children: [
                        for (final d in const ['L', 'M', 'M', 'J', 'V', 'S', 'D'])
                          Expanded(
                            child: Center(
                              child: Text(d,
                                  style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Paleta.tinta.withAlpha(120))),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    for (int semana = 0; semana < 6; semana++)
                      Row(
                        children: [
                          for (final d in dias.sublist(semana * 7, semana * 7 + 7))
                            Expanded(
                              child: _CeldaMes(
                                dia: d,
                                delMes: d.month == _mes.month,
                                esHoy: d == hoy,
                                seleccionado: d == _seleccionado,
                                cantidad: tienda.trabajos.where((t) => mismoDia(t.fecha, d)).length,
                                conCruce: tienda.trabajos.any(
                                    (t) => mismoDia(t.fecha, d) && cruces.contains(t.id)),
                                alTocar: () => _irA(d),
                              ),
                            ),
                        ],
                      ),
                  ],
                ),
              ),

              // ---- Trabajos del día elegido ----
              TituloSeccion(
                '${nombreDia(_seleccionado)} ${_seleccionado.day} de ${mesesLargos[_seleccionado.month - 1]}',
              ),
              if (delDia.isEmpty)
                const Vacio('Día libre', 'No hay trabajos agendados para esta fecha.')
              else
                for (final t in delDia)
                  FilaTrabajo(t,
                      conflicto: cruces.contains(t.id),
                      alTocar: () => ir(context, DetalleTrabajo(t.id))),
              const SizedBox(height: 14),
              BotonClaqueta('Agendar en este día',
                  () => ir(context, PantallaAgendar(fechaInicial: _seleccionado)),
                  icono: Icons.add),
            ],
          ),
        );
      },
    );
  }
}

/// Un día de la cuadrícula: número, puntos de trabajos y estados (hoy,
/// elegido, fuera del mes, cruce de agenda).
class _CeldaMes extends StatelessWidget {
  final DateTime dia;
  final bool delMes;
  final bool esHoy;
  final bool seleccionado;
  final int cantidad;
  final bool conCruce;
  final VoidCallback alTocar;

  const _CeldaMes({
    required this.dia,
    required this.delMes,
    required this.esHoy,
    required this.seleccionado,
    required this.cantidad,
    required this.conCruce,
    required this.alTocar,
  });

  @override
  Widget build(BuildContext context) {
    final colorTexto = seleccionado
        ? Paleta.suelo
        : Paleta.tinta.withAlpha(delMes ? 230 : 70);
    final colorPunto = seleccionado
        ? Paleta.suelo
        : (conCruce ? Paleta.terracota : Paleta.arena);
    return Semantics(
      button: true,
      selected: seleccionado,
      label: '${dia.day} de ${mesesLargos[dia.month - 1]}'
          '${cantidad > 0 ? ', $cantidad ${cantidad == 1 ? 'trabajo' : 'trabajos'}' : ''}',
      child: GestureDetector(
        onTap: alTocar,
        behavior: HitTestBehavior.opaque,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 48,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: seleccionado ? Paleta.arena : Colors.transparent,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: !seleccionado && esHoy ? Colors.white.withAlpha(70) : Colors.transparent,
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('${dia.day}',
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: esHoy || seleccionado ? FontWeight.w800 : FontWeight.w600,
                    color: colorTexto,
                  )),
              const SizedBox(height: 4),
              SizedBox(
                height: 5,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (int i = 0; i < (cantidad > 3 ? 3 : cantidad); i++)
                      Container(
                        width: 5,
                        height: 5,
                        margin: const EdgeInsets.symmetric(horizontal: 1.5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: delMes ? colorPunto : colorPunto.withAlpha(90),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
