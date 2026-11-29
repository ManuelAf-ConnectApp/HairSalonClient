# Hair Salon Client

MVP Flutter para descubrir peluquerías ficticias y reservar una cita en una
sesión de demostración. Está preparado para una futura API REST compartida con
Hair Salon Management; no incluye backend ni se conecta a una base de datos.

[English README](README.md)

## Funcionalidades implementadas

- Acceso y registro demo con validación; recuperación de contraseña simulada y
  señalizada como tal.
- Búsqueda por ciudad o nombre, filtros de disponibilidad y orden alfabético.
- Cinco salones ficticios en Madrid y Valencia, con servicios, horario y slots
  de demostración.
- Flujo de reserva: servicio, fecha, hora, revisión y confirmación.
- Prevención de doble reserva dentro de la misma sesión, detalle de cita,
  próximas/historial y cancelación hasta 24 horas antes.
- Perfil demo editable, ciudad preferida, cierre de sesión y borrado de datos
  en memoria.

## Limitaciones deliberadas

Todo el estado vive en memoria: se pierde al reiniciar la aplicación. No hay
autenticación, correo, notificaciones, pagos, cifrado ni backend reales.
La ubicación es opcional y se solicita al usar el botón: selecciona Madrid o
Valencia si el dispositivo está a menos de 30 km del centro. La búsqueda manual
siempre está disponible; la ubicación no se envía a ningún servidor.

El borrado de cuenta solo elimina la identidad temporal y las reservas de la sesión. No puede
eliminar datos remotos ni copias de seguridad porque no existen.

## Requisitos y ejecución

El proyecto declara Dart `>=3.1.5 <4.0.0`; usa un SDK Flutter estable
compatible.

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter run
```

Credenciales demo: `demo@hairsalon.app` / `Demo1234`. Son datos públicos de
demostración y no deben reutilizarse fuera del proyecto.

## Arquitectura y evolución

Las entidades y contratos de repositorio no dependen de Flutter. Los adaptadores
mock se reemplazarán por adaptadores REST sin cambiar la interfaz. Consulta:

- [Arquitectura](docs/architecture.md)
- [Contrato API futuro](docs/api-contract.md)
- [Mapeo con Hair Salon Management](docs/hair-salon-management-mapping.md)
- [Privacidad y límites](docs/privacy-security.md)

Antes de contribuir, revisa [CONTRIBUTING.md](CONTRIBUTING.md).
