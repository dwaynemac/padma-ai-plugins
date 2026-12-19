---
name: money-con-crm-y-learn
description: Usá esta skill cuando el pedido parta de Money y requiera cruzar planes, deuda o movimientos con comunicaciones, accesos o asistencia en CRM y Learn, para una persona o un panorama de la escuela.
---

# Desde Money hacia CRM y Learn

Para pedidos exclusivos de Money, usá `padma-money` por sí sola. En un cruce,
empezá en Money y consultá únicamente las fuentes necesarias. Para una ficha
integral o un panorama general, cubrí los tres productos disponibles.

## Antes de cruzar datos

- Seguí la skill de cada producto involucrado. En CRM (`padma-crm`) y Learn
  docente (`padma-learn`), ejecutá por separado `list_accounts` y después
  `get_account_context` con un `account_name` devuelto por ese servidor.
  En Money (`padma-money`), usá `list_businesses` y `get_business_context`
  con `businesses[].id` como `business_id`. Conservá cada selector en todas sus llamadas.
- Cada autorización OAuth es independiente. Para unir organizaciones exigí una
  selección explícita del usuario o un identificador compartido fiable. Ante
  dudas, preguntá. Separá las escuelas si se pidió compararlas. Nunca traslades
permisos, IDs locales ni cursores entre productos. Accounts administra
  identidad y escuelas, sin acceso directo desde estas skills. Compará el
  `account_name` de CRM y Learn solo tras verificarlo en ambas listas. Money
  no expone esa clave en `list_businesses`. Ni un nombre parecido ni compartir
  un contacto identifica al negocio.
- Si falta una herramienta, indicá qué conexión habilitar y entregá lo verificable.
  Ante una denegación, no pruebes otras cuentas. Usá solo MCP, salvo navegador
  para CRM por pedido explícito tras intentar MCP y bajo las reglas de
  `padma-crm`. Nunca eludas restricciones ni expongas credenciales.
- Ante 401, reconectá el recurso OAuth del producto. Ante 403, revisá las
  organizaciones y permisos autorizados. Respetá `Retry-After` ante 429 y
  reintentá más tarde ante 503. Nunca sustituyas una herramienta por la base
  de datos. Limitá los datos personales a lo necesario y mantenelos fuera de
  archivos, registros y URLs.

## Punto de partida

Partí del negocio de Money. Identificá el contacto con `search_contacts`,
verificá sus planes y separá importes previstos, vencimientos y movimientos
efectivos. Conservá el `padma_id` confirmado para consultar CRM.

## Qué buscar en CRM

Antes de proponer un reclamo, revisá en `get_contact` el estado de la relación,
en `get_contact_history` las comunicaciones sobre el pago y en
`list_operations_tasks(contact_padma_id: ..., status: "active")` las tareas,
responsables y vencimientos. Una promesa de pago no acredita un ingreso.
Para explicar cambios de ingresos, compará captación, matrículas y bajas.

## Qué buscar en Learn

Para priorizar casos con deuda, verificá acceso efectivo, reservas, cancelaciones
y check-ins recientes. Si lo previsto difiere del cobro, revisá la suscripción
y los cambios de precio pendientes. Un plan de Money no demuestra acceso y un
cambio programado en Learn no confirma un movimiento financiero.

## Cómo verificar a la persona

En Learn, buscá candidatos con `list_users(text: ...)`. Usá `items[].user_id`
en `get_user(user_id: ...)` y verificá `user.id`. El `items[].id` corresponde
a `access.id` (acceso escolar, `accounts_user_id`). Una invitación sin usuario
queda sin vincular. Si `access` es nulo, no afirmes acceso escolar.

- **CRM → Learn.** Pedí `response_fields: ["learn_user_id"]` en `get_contact`
  o `search_contacts`. Usá `learn_user_id` en `get_user`. Contrastá también
  `user.padma_id`, si aparece, con el `padma_id` del contacto.
- **Learn → CRM.** Con `user.padma_id` consultá `get_contact(padma_id: ...)`
  y pedí el mismo campo. Si falta la clave, usá `search_contacts(email: ...)`
  o `text` y compará el `learn_user_id` devuelto con `user.id`. En CRM es
  un campo de respuesta, no un filtro.
- **CRM → Money.** Usá `search_contacts(padma_id: ...)` exacto. El `id`
  de Money sirve para `search_plans(contact_id: ...)`. Para movimientos basta
  `search_movements(contact_padma_id: ...)` con campo de fecha y período,
  sin combinarlo con `contact_id`.
- **Money → CRM.** Tomá el `padma_id` del contacto de Money y corroboralo
  con `get_contact(padma_id: ...)`. Nunca sustituyas la clave por el ID local.
- **Money → Learn.** El `learn_id` opcional de `search_contacts` referencia
  `user.id`. Verificalo con `get_user` y contrastá `user.padma_id` con el
  contacto de Money. Si falta `learn_id`, podés obtener `learn_user_id`
  vía CRM autorizado o verificar candidatos de Learn por `user.padma_id`.
- **Learn → Money.** Usá directamente `user.padma_id` en la búsqueda exacta
  de Money. Si falta, buscá candidatos por nombre con `search_contacts(text: ...)`
  y cotejá `learn_id` con `user.id`, o recuperá el `padma_id` vía CRM.
  Money no filtra por `learn_id`.

Conservá `padma_id` textual intacto. Convertí `learn_user_id` o `learn_id`
de texto a entero para Learn solo si representan un ID decimal válido.
Exigí un vínculo exacto único y coherencia de todas las claves disponibles.
Nombre y correo solo sugieren candidatos. Si faltan pruebas, hay múltiples
coincidencias, contradicciones o `not_found`, informá qué quedó sin verificar
y mantené los registros separados. No hace falta CRM para un cruce directo
verificado entre Learn y Money ni identificar personas para comparar totales.

## Análisis y respuesta

- Para una ficha integral, reuní historial y tareas activas de CRM (incluidas
  las vencidas y sin fecha), cursos, publicaciones compartidas, acceso y
  suscripciones de Learn, y planes, deuda y movimientos recientes de Money.
  Si falta período, elegí uno adecuado y explicitalo. En Money, docente,
  plan actual, `learn_id` y LTV pueden faltar independientemente.
- Para priorizar pruebas y tareas usá `seguimiento-de-pruebas` y
  `pendientes-del-equipo` de CRM. Contrastá reservas y check-ins de Learn
  con las comunicaciones posteriores. No cuentes una reserva como asistencia.
- Para accesos verificá `get_user.access`. Revisá `list_subscriptions(user_id: ...)`
  sin excluir pausadas ni canceladas y, para cada una, consultá
  `list_subscription_updates(subscription_id: ..., pending: true)`. Separá
  estado actual y cambios pendientes con fechas y valores, aunque ya haya
  pasado la fecha prevista. Para asistencia usá `revision-de-asistencia`,
  explicitá filtros, zona horaria y límites del historial.
- Para deuda seguí `revision-de-mensualidades`. Usá Money
  `search_plans(has_debt: true, from: ..., to: ...)` por hasta 36 meses
  inclusivos, sin `active_on`. Conservá el filtro de contacto si corresponde.
  Respetá el inicio del control de deuda, incluí planes terminados que
  estuvieron activos y consultá mes a mes para ubicar impagos. El filtro
  no calcula un monto ni la ausencia de deuda demuestra un pago.
- Para la escuela alineá períodos. Usá CRM `get_lead_funnel` para conversión
  histórica, `get_marketing_method_statistics` para captación por método y
  `get_dropout_reason_statistics` para bajas. Para seguimiento actual de solo
  lectura usá listas existentes o contactos, ya que `get_commercial_funnel`
  puede crear búsquedas. Distinguí meses faltantes de ceros y expresá cambios
  de tasas en puntos porcentuales. En Money distinguí mes contable (`report_on`)
  de fecha efectiva. Conservá centavos y monedas por separado.
- Paginá cada fuente con los mismos filtros. Abrí con el hallazgo y detallá
  organización, período y cobertura por producto. Distinguí hechos, observaciones
  del navegador e interpretaciones. No atribuyas resultados agregados a personas.
  Si piden prioridades, ordená los casos con evidencia y próximo paso.
- Analizá en modo de lectura. Para cambios explícitos, aplicá los permisos,
  confirmaciones, idempotencia, control de versión y verificación posterior
  de la skill del producto responsable. En Money mostrá la propuesta exacta y
  exigí su confirmación. No repliques cambios ni crees vínculos implícitos.
  Informá éxitos parciales sin compensaciones automáticas.

## Si el pedido incluye una operación

- En CRM seguí `padma-crm` para contactos, propiedades, etiquetas, comunicaciones,
  comentarios y proyectos o secciones de Operaciones. Resolvé definiciones y
  permisos locales, verificá duplicados y respetá el texto aprobado.
- En Learn seguí `padma-learn` para el efecto pedido con IDs y revisión vigentes
  y `request_id` cuando corresponda. No sincronices accesos por inferencia.
- En Money leé el registro y posibles duplicados, confirmá negocio, cuenta,
  moneda, monto, fechas, categoría y cambios aplicables. Usá un UUID nuevo
  como `request_id` y el último `updated_at` como `expected_updated_at` en
  cambios y bajas de movimientos. Verificá una baja con `not_found`.
- Verificá en el producto de origen. Ante un resultado incierto, releé antes
  de reintentar y reutilizá la clave solo para la misma operación.
