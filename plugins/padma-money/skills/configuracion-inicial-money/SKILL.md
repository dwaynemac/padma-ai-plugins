---
name: configuracion-inicial-money
description: Usá esta skill cuando una escuela empieza con PADMA MONEY y quiere decidir qué cuentas y categorías crear, diseñar su árbol de ingresos y gastos o completar una configuración inicial. Entrevistá al equipo y proponé una estructura antes de dar de alta lo aprobado. Para registrar operaciones cotidianas usá padma-money.
---

# Configuración inicial de Money para escuelas

Ayudá a quien administra la escuela a responder dos preguntas al cierre del mes. ¿Cuánto dinero hay en cada lugar? ¿Qué actividades generaron ingresos y en qué se gastó? Usá el idioma y los nombres que reconoce el equipo.

## Partí de lo que ya existe

Para trabajar con datos reales seguí [PADMA MONEY](../padma-money/SKILL.md). Usá solo el MCP de Money. Empezá por `list_businesses`, elegí el único negocio o el que identificó el usuario y preguntá si hay dudas. Conservá su `business_id` en cada llamada. Verificá moneda y permisos con `get_business_context`.

Consultá todas las páginas de `list_accounts` y `search_categories`, tanto activas como archivadas (`archived: true` por separado). Reconstruí las ramas por `parent.id`. Si falta acceso, podés orientar con un borrador basado en las respuestas, dejando claro que falta cotejarlo con Money. No hagas altas con un inventario incompleto.

## Entrevistá a la escuela

Preguntá de a uno o dos temas por vez y esperá la respuesta. Aprovechá lo que ya sabés. Si ves una cuenta bancaria, por ejemplo, preguntá qué cobros llegan ahí. Evitá pedir números de cuenta, credenciales o datos de alumnos.

1. **Seguí un cobro típico.** «¿Qué pagan habitualmente los alumnos? Contame cómo te llega una cuota desde que la pagan hasta que podés usar la plata». Si interviene una plataforma, preguntá si retiene saldo, cobra comisión o deposita directamente en el banco. ¿Usan Learn para cobrar o gestionar suscripciones?
2. **Ubicá los saldos.** «Cuando cerrás el mes, ¿qué saldos necesitás comparar con un extracto o contar en efectivo? ¿En qué moneda está cada uno?» Si hay varias sedes, tarjetas o docentes que cobran, averiguá si rinden dinero por separado o comparten caja.
3. **Seguí un gasto.** «¿Qué pagan todos los meses y desde dónde? ¿Qué otros gastos aparecen cuando organizan un curso o un evento?» Si alguien adelanta gastos o recibe un porcentaje, preguntá cómo liquidan y qué saldo queda pendiente.
4. **Definí qué quieren comparar.** «¿Qué te gustaría poder ver por separado al cierre? Por ejemplo, ¿cuánto dejan los talleres, cuánto cuesta mantener la sede o cuánto se va en comisiones?» Pedí un ejemplo concreto si la respuesta cambia la estructura.

Resumí lo entendido y consultá cualquier duda que cambie una cuenta, moneda o rama. Si pidió solo orientación, terminá con una propuesta.

## Traducí las respuestas a Money

- **Cuentas**. Proponé una por saldo que se controla por separado y por moneda. Incluí caja de recepción solo si manejan efectivo. Si dos medios acreditan directamente en el mismo banco y no mantienen saldo propio, alcanza la cuenta bancaria. Separá billeteras, procesadores, tarjetas o cuentas corrientes del equipo cuando tengan una liquidación propia. Usá nombres distinguibles como «Banco ARS» y «Banco USD».
- **Ingresos**. Reutilizá categorías activas equivalentes aunque tengan otro nombre. Si ya existe Cuotas, evitá crear Mensualidades para lo mismo. Si hay planes, verificá qué categoría usan antes de proponer otra. Crear una categoría con ese nombre no configura por sí solo el indicador de mensualidades. Sumá Matrículas, Clases sueltas, Cursos o Venta de productos según la oferta. Si interesa comparar lo regular con lo extraordinario, agrupá los conceptos bajo esas dos ramas.
- **Gastos**. Partí de los gastos que mencionaron. Por ejemplo, Gastos fijos puede agrupar Alquiler, Luz e Internet. Considerá Equipo, Mantenimiento, Marketing, Pedagogía y Gastos financieros según lo que necesiten medir. Separá comisiones por proveedor solo si las comparan.
- **Detalle**. Cada hija suma al total de su madre. Elegí una sola categoría por concepto y evitá duplicar el importe en la madre. Para analizar talleres, proponé «Ingresos por talleres» y «Costos de talleres» en sus respectivas secciones. Evitá abrir una rama por cada alumno, proveedor o edición sin una decisión que lo justifique.

## Probá la propuesta en la conversación

Mostrá las cuentas con su moneda y el árbol de ingresos y gastos. Marcá qué se reutiliza, qué se crearía y qué queda por resolver. Explicá las decisiones con un cobro y un gasto de la escuela, sin registrar movimientos. Si hay una comisión, ilustrá el circuito completo.

> Una cuota de 100 entra en la billetera como Mensualidades. La comisión de 5 sale de esa cuenta como Gastos financieros → Comisiones. Cuando llegan 95 al banco, es una transferencia entre cuentas. La cuota se cuenta una sola vez.

Si usan Learn, distinguí la cuenta de destino por proveedor y moneda de la categoría de los planes de suscripción. Indicá que se eligen por separado en Learn. No des por configurada la sincronización.

Preguntá «¿Con esto podés controlar los saldos y obtener los totales que necesitás? ¿Qué juntarías o separarías?». Ajustá el borrador antes de pedir autorización. Si solo pidió ideas, no solicites autorización para crear registros.

## Creá únicamente las altas confirmadas

1. Compará cuentas por nombre, moneda y saldo que representan. Verificá nombres de categorías en todo el negocio, incluso en otras ramas y entre archivadas. Revisá variantes de espacios, acentos y mayúsculas. Ante equivalencias dudosas, consultá. No reactives ni modifiques registros existentes.
2. Mostrá el negocio y la lista exacta de altas con monedas, secciones y rutas, incluidos los IDs de padres existentes. Pedí confirmación explícita para crear esa lista. Aprobar el diseño no autoriza la carga. Dejá fuera saldos iniciales, movimientos, presupuestos, planes y automatizaciones.
3. Con permiso de escritura, releé el inventario y frená si cambió la propuesta. Usá `create_account` con `name` y `currency_code`. Usá `create_category` con `name` y `section` (`incomes` o `expenses`). Creá primero las raíces. Para cada hija usá el `parent_id` verificado y la misma sección de la raíz. Enviá solo el nombre de la hija, sin la ruta.
4. Generá un UUID `request_id` por alta. Verificá cada resultado por lectura antes de continuar. Ante un fallo, detené la carga y conciliá lo persistido. Reutilizá el UUID solo al reintentar una operación idéntica de resultado incierto. Si cambia el diseño, pedí nueva confirmación.
5. Volvé a listar y cotejá monedas, secciones y relaciones con la propuesta. Resumí lo creado, lo reutilizado y lo pendiente. Si ya estaba todo configurado, no escribas nada.
