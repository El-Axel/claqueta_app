// Datos de ejemplo del ESPACIO DEL CLIENTE (portal), sin Supabase.
// Los usan la prueba `test/portal_cliente_test.dart` y el arranque de
// capturas `tool/capturas_portal.dart` (para la documentación).
import '../modelos.dart';
import 'portal_cliente.dart';

/// Llena el `portal` a mano (no llama a la nube).
void llenarPortalEjemplo() {
  final hoy = DateTime.now();
  final ahoraUtc = DateTime.now().toUtc();
  portal
    ..realizadorId = '00000000-0000-0000-0000-000000000001'
    ..clienteId = 7
    ..nombreCliente = 'Laura Restrepo'
    ..negocio = 'Estudio La Toma'
    ..cargando = false
    ..error = null
    ..cotizaciones = [
      Cotizacion(
        n: 12,
        clienteId: 7,
        proyecto: 'Video institucional para la fundación',
        estado: estEnviada,
        items: [
          ItemCot(descripcion: 'Jornada de rodaje', unidad: 'día', precio: 1200000, cantidad: 2),
          ItemCot(descripcion: 'Edición y color', precio: 800000, cantidad: 1),
        ],
        descuento: 10,
        iva: true,
        creada: hoy.subtract(const Duration(days: 3)),
        enviada: hoy.subtract(const Duration(days: 2)),
      ),
      Cotizacion(
        n: 11,
        clienteId: 7,
        proyecto: 'Fotos de producto',
        estado: estEnviada,
        items: [ItemCot(descripcion: 'Sesión de fotos', precio: 600000, cantidad: 1)],
        creada: hoy.subtract(const Duration(days: 6)),
      ),
      Cotizacion(
        n: 9,
        clienteId: 7,
        proyecto: 'Lanzamiento de marca',
        estado: estAceptada,
        items: [ItemCot(descripcion: 'Cubrimiento de evento', precio: 1500000, cantidad: 1)],
        creada: hoy.subtract(const Duration(days: 30)),
      ),
      Cotizacion(
        n: 8,
        clienteId: 7,
        proyecto: 'Videoclip',
        estado: estRechazada,
        items: [ItemCot(descripcion: 'Videoclip completo', precio: 3000000, cantidad: 1)],
        creada: hoy.subtract(const Duration(days: 60)),
      ),
    ]
    ..trabajos = [
      // Lugares sin coordenadas: se usa el mapa dibujado (sin red en pruebas).
      Trabajo(
        id: 1,
        cotN: 9,
        clienteId: 7,
        titulo: 'Lanzamiento de marca',
        fecha: hoy.add(const Duration(days: 4)),
        hora: '15:00',
        lugar: 'Hotel Dann Carlton',
        zona: 'El Poblado',
        valor: 1500000,
        pagos: [
          Pago(tipo: 'Anticipo', monto: 750000, metodo: 'Transferencia', fecha: hoy),
        ],
      ),
      Trabajo(
        id: 2,
        clienteId: 7,
        titulo: 'Entrevistas de archivo',
        fecha: hoy.subtract(const Duration(days: 20)),
        hora: '09:00',
        lugar: 'Oficina principal',
        valor: 900000,
        pagos: [
          Pago(tipo: 'Pago total', monto: 900000, metodo: 'Efectivo', fecha: hoy),
        ],
      ),
    ]
    ..solicitudes = [
      {
        'id': 1,
        'tipo': 'Redes sociales',
        'descripcion': 'Tres reels para el mes de diciembre',
        'fecha_tentativa': '2026-12-10',
        'lugar': 'Medellín',
        'estado': 'En cotización',
        'creada': ahoraUtc.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 2,
        'tipo': 'Evento',
        'descripcion': null,
        'fecha_tentativa': null,
        'lugar': null,
        'estado': 'Nueva',
        'creada': ahoraUtc.toIso8601String(),
      },
    ]
    ..respuestas = [
      {
        'id': 1,
        'cot_n': 11,
        'accion': 'cambios',
        'mensaje': '¿Pueden ser 20 fotos en vez de 10?',
        'procesada': false,
        'creada': ahoraUtc.toIso8601String(),
      },
    ]
    ..novedades = [
      {
        'id': 3,
        'tipo': 'pago',
        'texto': 'Registramos tu anticipo de \$750.000.',
        'creada': ahoraUtc.toIso8601String(),
      },
      {
        'id': 2,
        'tipo': 'rodaje',
        'texto': 'Agendamos el rodaje "Lanzamiento de marca".',
        'creada': ahoraUtc.subtract(const Duration(days: 1)).toIso8601String(),
      },
      {
        'id': 1,
        'tipo': 'cotizacion',
        'texto': 'Te enviamos la cotización COT-0012.',
        'creada': ahoraUtc.subtract(const Duration(days: 3)).toIso8601String(),
      },
    ];
}
