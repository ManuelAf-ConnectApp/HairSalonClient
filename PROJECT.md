# PROMPT MAESTRO — HAIR SALON CLIENT APP

> **Destino:** Claude Code / OpenAI Codex / agente de desarrollo de software  
> **Proyecto:** Hair Salon Client App  
> **Tipo:** Aplicación móvil multiplataforma Flutter (Android/iOS)  
> **Arquitectura:** Clean Architecture + Clean Code + SOLID + BLoC  
> **Estado objetivo:** MVP funcional, verificable y preparado para una futura integración con Hair Salon Management (aplicación de escritorio PySide6/Python) mediante API y servidor/cloud.

---

## 0. Rol, objetivo y forma de trabajo

Actúa como **Staff/Principal Software Engineer y arquitecto de software especializado en Flutter, Dart, BLoC, Clean Architecture, desarrollo móvil, APIs REST y sistemas de reservas**. Tu misión es **analizar el repositorio existente —si lo hay— y diseñar e implementar incrementalmente un MVP profesional** llamado **Hair Salon Client App**.

Este cliente permitirá que una persona descubra peluquerías disponibles, consulte información y horarios, solicite una cita y gestione sus reservas. A futuro deberá conectarse a un backend compartido con **Hair Salon Management**, aplicación de escritorio que administra peluquerías, empleados, servicios, horarios y citas. **No supongas que ese backend o conexión ya existen.**

### Instrucciones de ejecución

1. Inspecciona el repositorio, versiones, dependencias, organización de carpetas, activos y código existente **antes de modificarlo**. No elimines funcionalidades válidas sin justificarlo.
2. Entrega primero un diagnóstico breve, decisiones de arquitectura, riesgos, backlog y plan de implementación por hitos. Después **implementa** el MVP si tienes acceso al repositorio y capacidad de edición; no te quedes únicamente en recomendaciones.
3. Cuando falte información no bloqueante, toma decisiones razonables, documéntalas en `docs/decisions/` y continúa. Pregunta solo si una decisión impide trabajar de forma segura.
4. No inventes pruebas ejecutadas, integraciones, servicios operativos ni funcionalidades terminadas. Diferencia siempre lo **implementado**, lo **simulado** y lo **pendiente**.
5. Mantén el código, los identificadores y los comentarios técnicos coherentes en inglés; la interfaz del MVP debe estar en **español**, preparada para internacionalización.
6. Evita sobreingeniería. Prioriza claridad, mantenibilidad, navegación fluida, accesibilidad y criterios de aceptación verificables.

---

## 1. Alcance y producto

### 1.1 Usuarios y propuesta de valor

- **Cliente:** persona que crea una cuenta, encuentra una peluquería, consulta los servicios y horarios, reserva una cita y revisa o cancela sus reservas según la política definida.
- **Gestor de peluquería:** mantiene la información del establecimiento desde Hair Salon Management, **no desde esta aplicación cliente**.
- **Sistema central futuro:** backend que publica peluquerías, servicios, profesionales, disponibilidad y reservas, manteniendo la fuente de verdad.

### 1.2 MVP obligatorio

- Splash/arranque y enrutado según estado de autenticación.
- Inicio de sesión, registro, recuperación de contraseña **simulada y claramente identificada como tal**.
- Descubrimiento y búsqueda de peluquerías por ciudad y, opcionalmente, proximidad con permiso de ubicación.
- Listado con estados de carga, vacío y error.
- Detalle de peluquería con foto, dirección, contacto, servicios, horarios y disponibilidad simulada.
- Flujo de reserva completo: **peluquería → servicio → profesional (si aplica) → fecha → hora → revisión → confirmación**.
- Listado de reservas próximas e históricas, detalle de reserva y cancelación simulada bajo reglas explícitas.
- Ajustes: permisos, versión, cierre de sesión y eliminación de cuenta en modo demo.
- Navegación y diseño coherente para Android/iOS.
- Repositorios mock que emulen una API externa, con latencia, errores y datos semilla, reemplazables por repositorios remotos.
- Tests unitarios, BLoC/widget y al menos un flujo de integración cuando el entorno lo permita.

### 1.3 Fuera de alcance del MVP (dejar preparado, no fingir implementado)

- Backend real, panel web de administración y despliegue cloud.
- Sincronización directa con la base local de escritorio o acceso de móviles a una base de datos de peluquería.
- Pagos reales, pasarelas bancarias y almacenamiento de tarjetas.
- Email/SMS real, verificación de correo, notificaciones push y recordatorios reales.
- Geocodificación de pago, mapas obligatorios, chat, reseñas y programas de fidelidad.
- Gestión avanzada de personal, agendas recurrentes complejas, múltiples husos horarios de una misma peluquería o lista de espera.

---

## 2. Stack, diseño técnico y restricciones

- **Flutter** y **Dart**, versiones estables **compatibles con el repositorio**; documentar las versiones utilizadas, no fijarlas sin inspección.
- **`flutter_bloc` / BLoC** para presentación y transiciones de estado explícitas. `Cubit` se permite solo para estados simples y con justificación.
- **Clean Architecture** en tres capas: `presentation`, `domain`, `data`.
- **Dependency Injection:** `get_it`, `injectable` si aporta valor, o composición manual centralizada; evitar localizadores de servicios dispersos por widgets.
- **HTTP futuro:** cliente sustituible (`dio` o `http`) desacoplado del dominio; contrato estable, timeouts, cancelación y manejo tipado de errores.
- **Navegación:** `go_router` o solución equivalente, con protección de rutas autenticadas y deep links futuros.
- **Persistencia:** preferencias no sensibles y almacenamiento seguro compatible con plataforma para credenciales/tokens **solo cuando exista autenticación real**. En el MVP mock no almacenar contraseñas en texto plano.
- **Ubicación:** plugin mantenido compatible con Flutter y permisos Android/iOS; evitar solicitar permisos al abrir la app sin contexto.
- **Calidad:** `flutter_lints`, formateo `dart format`, análisis `flutter analyze`, `flutter test` y cobertura en módulos de dominio.
- **Idiomas:** `flutter_localizations` + ARB (o infraestructura oficial equivalente), español por defecto.

### 2.1 Reglas de arquitectura

- Dependencias **hacia el dominio**, nunca a la inversa: `presentation → domain ← data`.
- Entidades y casos de uso no deben importar Flutter, paquetes HTTP ni modelos JSON.
- Repositorios definidos como **interfaces/contratos en `domain`** e implementados en `data`.
- Widgets limitados a presentación y emisión de eventos. Ninguna lógica de reservas, validación compleja o acceso a datos dentro del `build()`.
- Estados explícitos para initial/loading/success/empty/error y operaciones en progreso.
- Modelos inmutables, tipados, con value objects cuando aporten invariantes; evitar un BLoC global monolítico.
- No introducir dependencias pesadas sin justificar mantenimiento, licencia y tamaño.

---

## 3. Estructura de proyecto sugerida

Adapta esta estructura a las convenciones del repositorio, manteniendo la separación de responsabilidades:

```text
hair_salon_client_app/
├── lib/
│   ├── main.dart
│   ├── app/
│   │   ├── app.dart
│   │   ├── router/
│   │   ├── di/
│   │   └── theme/
│   ├── core/
│   │   ├── error/
│   │   ├── network/
│   │   ├── permissions/
│   │   ├── storage/
│   │   ├── utils/
│   │   └── widgets/
│   ├── features/
│   │   ├── auth/{data,domain,presentation}/
│   │   ├── salons/{data,domain,presentation}/
│   │   ├── bookings/{data,domain,presentation}/
│   │   ├── profile/{data,domain,presentation}/
│   │   └── settings/{data,domain,presentation}/
│   └── l10n/
├── assets/{images,icons,fonts}/
├── test/{unit,bloc,widget}/
├── integration_test/
├── docs/
│   ├── architecture.md
│   ├── api-contract.md
│   ├── decisions/
│   └── privacy-security.md
├── README.md
├── README.es.md
├── CHANGELOG.md
├── CONTRIBUTING.md
├── LICENSE
└── NOTICE
```

Cada feature debe contener **solo** las subcarpetas necesarias. No crear archivos vacíos o abstracciones ficticias para aparentar una arquitectura completa.

---

## 4. Modelo de dominio y contratos

Define entidades, value objects y contratos consistentes:

- `Customer`: `id`, `firstName`, `lastName`, `city`, `address?`, `email`, `phone?`, `createdAt`.
- `Salon`: `id`, `name`, `description?`, `imageUrl?`, `streetAddress`, `city`, `province?`, `latitude?`, `longitude?`, `contactPhone?`, `contactEmail?`, `timeZone`, `openingHours`, `isActive`.
- `OpeningHours`: día de semana, tramos de mañana/tarde u horario continuo, excepciones y días cerrados.
- `Service`: `id`, `salonId`, `name`, `durationMinutes`, `price?`, `isActive`.
- `Professional` (opcional para selección): `id`, `salonId`, `displayName`, `supportedServiceIds`.
- `AvailabilitySlot`: `salonId`, `serviceId`, `professionalId?`, inicio/fin, indicador de disponibilidad; **la disponibilidad no supone una reserva garantizada**.
- `Booking`: `id`, `customerId`, `salonId`, `serviceId`, `professionalId?`, `startAt`, `endAt`, `status`, `createdAt`, `cancellationDeadline?`, `cancellationReason?`.
- `BookingStatus`: `pending`, `confirmed`, `cancelled`, `completed`, `rejected`, `noShow` (usar solo estados soportados realmente por el mock).

Documenta IDs estables, precios (unidades menores, p. ej. céntimos, si aplican), duración en minutos, moneda, zona horaria y formato UTC de fechas de intercambio. Convierte la fecha/hora a la zona del establecimiento para mostrarla y evita errores en cambios de horario de verano.

### 4.1 Interfaces de repositorio del dominio

- `AuthRepository`: `signIn`, `signUp`, `signOut`, `getSession`, `requestPasswordReset`, `deleteAccount`.
- `SalonRepository`: `searchSalons`, `getSalon`, `getServices`, `getOpeningHours`, `getAvailableSlots`.
- `BookingRepository`: `createBooking`, `getMyBookings`, `getBooking`, `cancelBooking`.
- `LocationRepository`: `getPermissionStatus`, `requestPermission`, `getCurrentPosition`.

Implementa casos de uso enfocados (p. ej. `SearchSalons`, `GetSalonDetails`, `GetAvailableSlots`, `CreateBooking`, `CancelBooking`). Usa resultados y errores tipados, sin lanzar excepciones de infraestructura hacia la interfaz.

---

## 5. Pantallas y comportamiento funcional

### 5.1 Splash y navegación de arranque

- Mostrar identidad visual durante la inicialización, **sin una espera artificial obligatoria**.
- Verificar sesión mock y navegar de manera determinista a Login o Inicio.
- Gestionar estados de fallo e inicio en frío.

### 5.2 Login

Campos: `Email` y `Contraseña`.

- Validar email normalizado, no vacío y con estructura razonable (sin expresiones regulares excesivamente restrictivas).
- Contraseña obligatoria; visibilidad activable, teclado apropiado y ocultación por defecto.
- Botones: **Iniciar sesión**, **Registrarse**, **¿Olvidaste tu contraseña?**.
- Indicador de carga, errores comprensibles, prevención de envíos duplicados y navegación tras éxito.
- No revelar innecesariamente si una cuenta existe. No registrar credenciales en logs.
- Modo demo documentado con una identidad de prueba sin secretos reales.

### 5.3 Registro

Campos:

| Campo | Validación |
|---|---|
| Nombre | Obligatorio, mínimo 3 caracteres tras `trim` |
| Apellidos | Obligatorio, mínimo 3 caracteres tras `trim` |
| Ciudad | Obligatorio, catálogo o texto normalizado según MVP |
| Dirección | Opcional por privacidad, salvo necesidad de negocio justificada |
| Email | Obligatorio, formato válido, normalización y unicidad simulada |
| Teléfono | Opcional; si se informa y se usa formato nacional español, 9 dígitos; permitir evolución a E.164 internacional |
| Contraseña | Obligatoria; criterio de longitud suficiente y controles razonables, documentados |
| Repetir contraseña | Debe coincidir exactamente |

- Mostrar mensajes de validación junto al campo, no únicamente SnackBars.
- Añadir aceptación explícita de política de privacidad solo si existe una política adecuada; no inventarla.
- Crear cuenta mock y definir claramente si se inicia sesión automáticamente o se redirige al Login (elegir una opción coherente y documentarla).
- No forzar la recogida de dirección si no se necesita para reservar.

### 5.4 Recuperar contraseña

- Campo Email y botón **Recuperar contraseña**.
- Validar entrada, simular latencia y presentar SnackBar verde con texto blanco: **«Si existe una cuenta asociada, recibirás instrucciones para recuperar tu contraseña.»**
- **No afirmar que se envió realmente un email**: es un simulador. Dejar un aviso discreto de modo demostración y contrato listo para backend real.
- No restablecer una contraseña basándose únicamente en conocer un correo electrónico.

### 5.5 Inicio / búsqueda de peluquerías

- `TopBar` personalizada: icono de menú a la izquierda y acceso de información/ayuda a la derecha, ambos con acciones reales y etiquetas accesibles.
- Encabezado de ubicación actual o ciudad seleccionada; búsqueda editable de ciudad.
- Barra de búsqueda por nombre de peluquería; debounce configurable (p. ej. 300 ms), cancelar solicitudes anteriores y conservar búsqueda al volver.
- Filtros sencillos del MVP: ciudad, disponibilidad y orden (nombre o distancia si hay coordenadas).
- Listado en tarjetas: imagen/placeholder, nombre, localidad, dirección abreviada, estado informativo si existen datos fiables; no inventar puntuaciones ni «abierto ahora».
- Estados: cargando, vacío, error recuperable, desconectado simulado y resultados.
- Solicitar ubicación **solo cuando el usuario pulse «Usar mi ubicación»** o se explique su beneficio con contexto. Si rechaza, permitir búsqueda manual sin bloquear funcionalidades.
- Si falta conexión al GPS o permiso, mostrar una alternativa explícita basada en ciudad.

### 5.6 Detalle de peluquería

- Nombre prominente, aprox. 18–22 sp según sistema de diseño, respetando escala de texto.
- Imagen remota con placeholder y tratamiento de errores de carga.
- Dirección completa, teléfono/email cuando existan; botón de acción opcional solo si hay dato válido.
- Horario por día, incluyendo mañana/tarde, jornada continua, domingos y cierres excepcionales.
- **Servicios disponibles**, duración estimada y precio si procede (no inventar precios).
- Selección de profesional únicamente si el servicio necesita o admite esa dimensión; permitir «cualquiera» cuando aplique.
- Fecha de cita: impedir pasado en la **zona horaria de la peluquería** y gestionar horarios fuera de jornada.
- Slots disponibles devueltos por el repositorio mock; diferenciar ausencia de slots de error de consulta.
- Botón **Reservar cita** habilitado solo cuando los datos necesarios sean válidos.

### 5.7 Flujo de reserva y confirmación

1. Seleccionar salón, servicio y opcionalmente profesional.
2. Seleccionar día y slot concreto disponible.
3. Revisar un resumen: salón, dirección, servicio, fecha/hora, duración, posible precio y política de cancelación.
4. Pulsar **Confirmar reserva** con feedback de carga y prevención de doble pulsación.
5. El repositorio mock debe **revalidar el slot** en el momento de confirmar y simular conflictos, errores HTTP y timeout.
6. En éxito: presentar identificador de reserva y estado, registrar en repositorio mock, actualizar listado de citas y mostrar botones **Ver mis reservas** y **Volver a inicio**.
7. En conflicto: conservar selección compatible, informar «La hora ya no está disponible» y ofrecer recargar slots.
8. En timeout o respuesta ambigua: consultar estado mediante idempotency key/referencia si el contrato lo permite **antes de repetir** para evitar duplicados.

No presentar una cita como confirmada hasta disponer de una respuesta positiva del proveedor de datos. El mock debe reflejar reglas de ocupación, al menos en una única sesión de ejecución.

### 5.8 Reservas

- Listado separado en **Próximas** e **Historial**, con estado claramente visible.
- Tarjeta: peluquería, servicio, fecha, hora, profesional si aplica, identificador y estado.
- Detalle de reserva.
- Cancelación solo cuando el estado y la política lo permitan; confirmación previa, petición mock y resultado visible.
- No borrar registros históricos arbitrariamente al cancelar.
- Estado vacío con enlace a buscar peluquerías.
- Preparar eventual reprogramación como mejora futura sin implementarla parcialmente.

### 5.9 Ajustes

- Estado y acceso a permisos de ubicación y notificaciones; **la aplicación no puede revocar permisos del sistema mediante un switch propio**. Enlazar a los ajustes del sistema cuando corresponda.
- Elegir ciudad manualmente y guardar la preferencia.
- Idioma (mostrar estado actual si solo español está implementado), tema claro/oscuro opcional si se soporta completamente, versión y build reales, sección **Acerca de**, Open Source/licencias y privacidad.
- Cerrar sesión: limpiar estado sensible y volver a Login; verificar comportamiento de navegación atrás.
- Borrar cuenta: advertencia, confirmación reforzada y operación mock documentada. No prometer eliminación remota ni de respaldos cuando no existe backend. Borrar datos de la identidad demo según el alcance real de la persistencia.

### 5.10 Perfil (complementario recomendado)

- Consultar y editar datos personales no sensibles del cliente: nombre, apellidos, ciudad, dirección opcional y teléfono.
- Email de cuenta solo editable si el flujo de verificación existe; si no, mostrarlo solo lectura.
- Mantener responsabilidades separadas de Ajustes.

### 5.11 Navegación global

Proponer `BottomNavigationBar`/`NavigationBar` con **Inicio, Reservas, Perfil y Ajustes**, sincronizada con rutas y estado de sesión. El menú de TopBar puede abrir un drawer contextual sin duplicar destinos innecesarios. No mostrar barra inferior en Login/Registro/Recuperación, ni en pantallas donde impida el flujo de confirmación.

---

## 6. Diseño UI/UX, accesibilidad y sistema visual

- Material 3 adaptativo y comportamiento coherente en iOS; no copiar estilos de forma incoherente.
- Estilo profesional y cálido vinculado al sector de peluquería: superficies claras, acentos discretos, fotografías bien tratadas, tipografía legible y jerarquía visual.
- Tokens centralizados: colores, tipografía, espaciado, radios, tamaños de iconos, elevación, estados y tema oscuro si se implementa.
- Diseño responsivo para teléfonos compactos y pantallas grandes; soporte de teclado cuando corresponda.
- Indicadores de carga no bloqueantes, skeletons opcionales, mensajes de error que indiquen qué hacer, SnackBars para operaciones transitorias y diálogos para operaciones destructivas.
- Semántica accesible, contraste suficiente, áreas táctiles adecuadas, foco, lectores de pantalla y tamaños dinámicos de texto.
- No depender únicamente del color para indicar estados de reserva.
- Usar imágenes libres o propias con atribuciones verificadas; si no existen, generar placeholders simples mediante Flutter.

---

## 7. API mock y futuro backend compartido

### 7.1 Diseño reemplazable

El MVP funcionará **sin servidor**, mediante `MockAuthRepository`, `MockSalonRepository` y `MockBookingRepository`, accesibles a través de las interfaces del dominio. Incluir datasets semilla coherentes (al menos 5 peluquerías ficticias en 2 ciudades, con horarios, servicios y slots) **identificados como demostración**, sin utilizar datos reales sin permiso.

Implementar escenarios configurables de:

- Éxito, credenciales incorrectas, conflicto de email, resultados vacíos.
- Latencia normal y lenta, timeout, error de conectividad, error interno.
- Slot ocupado al confirmar, cancelación fuera de plazo, sesión expirada.

El estado de reservas debe mantenerse de forma coherente durante la sesión y, si se elige persistencia mock local, indicar sus límites tras reinstalación o cambio de dispositivo. No simular una garantía real de concurrencia entre clientes sin backend.

### 7.2 Contrato HTTP futuro (documentar, no fingir operativo)

Proponer contratos y ejemplos JSON en `docs/api-contract.md` para rutas como:

```text
POST   /v1/auth/login
POST   /v1/auth/register
POST   /v1/auth/password-reset-requests
GET    /v1/me
PATCH  /v1/me
DELETE /v1/me
GET    /v1/salons?city=&query=&lat=&lon=
GET    /v1/salons/{salonId}
GET    /v1/salons/{salonId}/services
GET    /v1/salons/{salonId}/availability?serviceId=&date=&professionalId=
POST   /v1/bookings
GET    /v1/me/bookings
GET    /v1/bookings/{bookingId}
POST   /v1/bookings/{bookingId}/cancel
```

- Autenticación futura mediante tokens gestionados por backend, autorización por propietario de reserva, paginación, versionado `/v1`, códigos de error y request IDs.
- Campos normalizados, UTC en el intercambio, `timeZone` IANA del establecimiento, slots no solapados y contratos estables.
- Crear reservas con clave de idempotencia y comprobación transaccional de disponibilidad **en el servidor**.
- No permitir a la app móvil conectarse directamente a SQLite/MySQL del gestor; usar servidor/API como intermediario.

### 7.3 Compatibilidad con Hair Salon Management

Preparar un **mapeo de datos entre escritorio y móvil**: establecimiento, responsable/empresa, horario, excepciones, servicios, profesional, cliente y cita. Explicar:

- Qué campos son fuente de verdad del sistema de gestión y cuáles pertenecen al cliente.
- Reglas de publicación: peluquerías activas y servicios visibles.
- Agenda centralizada y prevención de doble reserva.
- Validación de horario de apertura, tiempo del servicio, descansos, cierres y capacidad por profesional.
- Roles de administrador, salón y cliente; aislamiento de datos por establecimiento.
- Sincronización futura, resolución de conflictos, auditoría, backups y consistencia eventual si se utiliza caché.
- Fases posibles: exportación inicial de datos → API REST → agenda compartida → sincronización completa.

**No modificar el software de escritorio ni asumir que su modelo de datos ya contempla todos estos campos sin inspeccionarlo.**

---

## 8. Seguridad y privacidad

Aplicar controles proporcionados al MVP y dejar explícitas las brechas entre demo y producción:

- Validación en UI y dominio; **la validación final siempre corresponderá al backend real**.
- Sin contraseñas ni tokens reales en código, assets, logs o repositorio.
- Credenciales mock educativas sin persistencia de secretos reales; futura autenticación con HTTPS, gestión segura de sesión, rotación/expiración y rate limiting del lado servidor.
- Recuperación de contraseña mediante enlace/token de un solo uso y expiración solo cuando exista backend real.
- Evitar enumeración de cuentas y exposiciones de PII en logs o errores.
- Solicitar ubicación con consentimiento informado y permitir usar ciudad sin GPS; minimizar almacenamiento de coordenadas.
- Gestión cuidadosa de datos personales (nombre, teléfono, dirección, citas); no recopilar más de lo necesario.
- Preparación de requisitos RGPD: información de privacidad, base jurídica y derechos de los interesados, sujetos a revisión jurídica antes de producción.
- No afirmar cumplimiento legal, cifrado extremo a extremo o auditoría de seguridad sin evidencia.
- Documentar modelo de amenazas simplificado y limitaciones en `docs/privacy-security.md`.

---

## 9. Estados BLoC, navegación y resiliencia

Definir, al menos:

- `AuthBloc`: `Unauthenticated`, `Authenticating`, `Authenticated`, `AuthFailure`.
- `SalonSearchBloc`: consulta, filtro, cambio de ciudad y resultados; debounce y cancelación de búsquedas obsoletas.
- `SalonDetailsBloc`: carga del establecimiento y servicios.
- `AvailabilityBloc`: carga de slots por día/servicio/profesional.
- `BookingFlowBloc`: selección, revisión, envío, éxito, conflicto y fallo.
- `MyBookingsBloc`: próximas, historial, refresh, cancelación en progreso y errores.
- `SettingsCubit/Bloc`: preferencias y estados de permisos.

Evitar emisiones después de cerrar el bloc, race conditions al cambiar filtros rápidamente y dobles envíos. Definir navegación ante sesión expirada y tras eliminación de cuenta. Separar errores recuperables de errores definitivos.

---

## 10. Estrategia de pruebas y calidad

### 10.1 Unit tests

- Validación de registro y login, contraseñas coincidentes, teléfono opcional, normalización de email.
- Búsqueda por ciudad/nombre, filtros, mapeo de entidades, manejo de errores.
- Comprobación de fechas, slots, horario, restricciones de reserva y cancelación.
- Conversiones de zona horaria y escenarios de cambio horario cuando proceda.

### 10.2 BLoC tests

- Éxito, error, loading y retry de autenticación y listados.
- Búsqueda rápida con peticiones obsoletas.
- Conflicto de slot, doble clic en confirmar, cancelación fallida y sesión caducada.

### 10.3 Widget e integración

- Formulario accesible, campos válidos/inválidos, teclado, navegación y mensajes.
- Flujo `Registro/Login → Inicio → Peluquería → Servicio → Fecha/Hora → Confirmación → Mis reservas`.
- Permiso de localización denegado → búsqueda manual por ciudad.
- Estado sin restaurantes, imágenes ausentes y fallo de API mock.
- Cerrar sesión y verificar que no es posible volver a rutas protegidas mediante atrás.

Ejecutar, cuando el entorno lo permita:

```bash
flutter pub get
dart format --output=none --set-exit-if-changed .
flutter analyze
flutter test
flutter test --coverage
```

Si no se puede ejecutar compilación Android/iOS o pruebas, indicar exactamente qué impidió hacerlo. No declarar una build exitosa sin haberla ejecutado.

---

## 11. Documentación, licencias y mantenimiento

Entregar en la raíz:

- `README.md`: descripción principal en inglés, estado real del MVP, capturas verificadas o indicación pendiente, arquitectura, requisitos, instalación, comandos, demo, limitaciones y roadmap.
- `README.es.md`: versión equivalente en español, con enlace recíproco.
- `CHANGELOG.md`: historial real, siguiendo un formato consistente, sin inventar versiones publicadas.
- `CONTRIBUTING.md`: flujo de PR, convenciones, pruebas y buenas prácticas.
- `LICENSE`: **verificar con el propietario la licencia elegida** antes de introducir una licencia definitiva. Si se confirma Apache 2.0, usar texto oficial íntegro.
- `NOTICE`: atribuciones exigidas por las licencias aplicables; conservar avisos de terceros cuando proceda.
- `docs/architecture.md`: diagramas Mermaid, límites de capas y flujos BLoC.
- `docs/api-contract.md`: contratos futuros, ejemplos y estrategia de adaptación del mock.
- `docs/privacy-security.md`: datos tratados, permisos, amenazas y limitaciones del MVP.

No copiar automáticamente la licencia o titularidad del proyecto Hair Salon Management: **son productos relacionados, pero no necesariamente tienen idénticos derechos o licencias**.

---

## 12. Roadmap con criterios de aceptación

### Fase 0 — Auditoría y diseño

- Inspeccionar repositorio, dependencias, assets y estado actual.
- Documentar arquitectura, entidades, navegación, mock y decisiones abiertas.
- **Aceptación:** esquema verificable de dependencias y backlog priorizado.

### Fase 1 — Base técnica y autenticación

- Configurar Flutter, BLoC, DI, router, l10n, tema, splash, login, registro y recuperación demo.
- **Aceptación:** flujo completo navegable, validaciones y pruebas de auth.

### Fase 2 — Descubrimiento de peluquerías

- Datos semilla, búsqueda, selección de ciudad, permiso contextual de ubicación, listado y detalle.
- **Aceptación:** el usuario encuentra peluquerías sin GPS; los estados vacío/error funcionan.

### Fase 3 — Motor de reservas MVP

- Servicios, slots, revisión, confirmación, historial y cancelación mock coherente.
- **Aceptación:** una reserva confirmada aparece en Mis reservas; un conflicto no crea duplicado.

### Fase 4 — Perfil, ajustes y robustez

- Ajustes/privacidad, perfil, eliminar cuenta demo, estados de error, accesibilidad y pruebas.
- **Aceptación:** cierre de sesión seguro, permisos opcionales, manejo de errores y navegación correcta.

### Fase 5 — Documentación y preparación de integración

- API contract, mapeo con aplicación de escritorio, README bilingüe, guía de extensión y automatización de análisis/pruebas.
- **Aceptación:** un desarrollador nuevo puede clonar, iniciar, probar y localizar dónde sustituir mocks por HTTP.

No empezar una fase ocultando defectos críticos de la anterior. Mantener el producto ejecutable tras cada hito.

---

## 13. Entregables y formato obligatorio de la respuesta del agente

Al trabajar sobre el repositorio, entrega:

1. **Diagnóstico del repositorio:** situación actual, tecnologías detectadas y riesgos.
2. **Arquitectura propuesta:** diagrama Mermaid de dependencias y flujo de reserva.
3. **Plan de implementación:** tareas ordenadas y criterios de aceptación.
4. **Código real:** archivos creados/modificados, responsabilidades y compatibilidad Android/iOS.
5. **Mock API:** datasets de demostración y simulación de errores y conflictos.
6. **Pruebas:** comandos ejecutados, resultados reales y problemas encontrados.
7. **Documentación:** archivos producidos y su estado.
8. **Resumen final:** funcionalidades listas, funciones simuladas, pendientes y siguientes pasos.

Si el usuario solo proporciona este prompt y no un repositorio, puedes **crear la estructura inicial y los archivos ejecutables esenciales** cuando el entorno permita escribir ficheros. No inventes rutas, resultados ni un backend funcionando.

---

## 14. Definición de terminado del MVP (Definition of Done)

El MVP estará terminado únicamente si:

- [ ] Inicia correctamente en Android y se ha validado iOS si el entorno dispone de Xcode/macOS; las limitaciones de entorno se documentan.
- [ ] Login, registro y recuperación mock tienen validaciones y mensajes correctos.
- [ ] Se pueden descubrir peluquerías por ciudad sin conceder ubicación.
- [ ] El detalle muestra datos consistentes, servicios y franjas horarias válidas.
- [ ] El flujo de reserva valida disponibilidad justo antes de confirmar en el mock.
- [ ] Las reservas aparecen en Mis reservas y se pueden cancelar según reglas.
- [ ] Un error de red o conflicto simulado no genera confirmaciones falsas.
- [ ] La navegación con BLoC respeta Clean Architecture y no expone infraestructura en domain.
- [ ] Los permisos son opcionales, comprensibles y revisables desde ajustes del dispositivo.
- [ ] Hay estados accesibles de carga, error, vacío y éxito.
- [ ] `flutter analyze` y las pruebas relevantes pasan, o se documentan bloqueos verificables.
- [ ] README bilingüe, contrato API, documentación de arquitectura y limitaciones están actualizados.
- [ ] No existen credenciales reales incrustadas, pagos reales ni promesas falsas de servicios cloud.

**Prioridad final:** construir una app de reservas pequeña pero completa, con experiencia de uso profesional, código limpio y una frontera de integración clara con Hair Salon Management, sin simular capacidades que todavía no existen.
