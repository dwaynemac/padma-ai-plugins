# PADMA AI Plugins

Plugins y skills para que los usuarios de [PADMA](https://derose.app/) puedan
trabajar con sus datos desde Codex y Claude Code.

## Cuándo usar cada plugin

| Plugin | Responsabilidad |
| --- | --- |
| [`crm`](#crm) | Gestiona la relación con los contactos y el seguimiento comercial. Permite registrar comunicaciones, consultar métricas de conversión y administrar proyectos y tareas operativas. |
| [`money`](#money) | Gestiona las finanzas del negocio. Permite consultar saldos y movimientos, administrar presupuestos y planes de pago, e identificar meses impagos. |
| [`learn-derose`](#learn-derose) | Permite a cada alumno consultar clases y gestionar sus propias reservas. |
| [`learn`](#learn) | Gestiona la actividad educativa de la escuela. Permite administrar alumnos, accesos, suscripciones, publicaciones, cursos, reservas y asistencia. |
| [`ebooks`](#ebooks) | Busca pasajes en DeROSE eBooks, verifica citas con enlaces al lector y consulta la nomenclatura de ásanas de Swásthya Yôga. |
| [`padma`](#padma) | Relaciona registros verificados entre productos. Usa las conexiones de los otros plugins para reunir, por ejemplo, el historial comercial, los pagos y la asistencia de un alumno. |

Instalá el plugin del producto que necesites. Si la consulta cruza productos,
agregá `padma` a los plugins de esos productos.

Para la gestión semanal de una escuela o estudio, los plugins de producto
incluyen skills específicas que podés invocar con estos pedidos.

| Plugin | Skill | Ejemplo |
| --- | --- | --- |
| `crm` | [Seguimiento de pruebas](plugins/crm/skills/seguimiento-de-pruebas/SKILL.md) | «¿A quién conviene contactar hoy después de una clase de prueba?» |
| `crm` | [Configurar el asistente de WhatsApp](plugins/crm/skills/configurar-asistente-whatsapp/SKILL.md) | «Entrevistame para configurar el asistente de mi escuela y probemos el borrador en el simulador.» |
| `crm` | [Pendientes del equipo](plugins/crm/skills/pendientes-del-equipo/SKILL.md) | «¿Qué quedó trabado esta semana y qué tareas vencen pronto?» |
| `money` | [Configuración inicial de Money](plugins/money/skills/configuracion-inicial-money/SKILL.md) | «Estamos empezando. Preguntame cómo funciona la escuela y proponé cuentas y categorías». |
| `money` | [Revisión de mensualidades](plugins/money/skills/revision-de-mensualidades/SKILL.md) | «Mostrame qué alumnos tienen mensualidades vencidas y de qué meses se trata». |
| `learn` | [Revisión de asistencia](plugins/learn/skills/revision-de-asistencia/SKILL.md) | «Compará las últimas dos semanas completas y decime qué clases u horarios revisar». |
| `ebooks` | [Buscar y citar en DeROSE eBooks](plugins/ebooks/skills/buscar-y-citar-ebooks/SKILL.md) | «¿Qué dice DeRose sobre la relación entre la respiración y las emociones? Citá los pasajes con enlaces al lector». |
| `ebooks` | [Nombres de ásanas de Swásthya Yôga](plugins/ebooks/skills/asana-names-swasthya-yoga/SKILL.md) | «Verificá los nombres y las variantes de los ásanas de esta secuencia». |

**Nota:** el repositorio y el marketplace antes se llamaban `padma-tools`.
El nombre actual de ambos es `padma-ai-plugins`.

Este repositorio publica catálogos específicos para cada cliente. Ambos
instalan los mismos plugins, skills y conexiones MCP con las aplicaciones de
PADMA.

Para instalar CRM, PADMA Learn, Learn DeROSE o Money en Codex o Claude Code, elegí el plugin
en el marketplace y autorizá el acceso cuando se abra OAuth. El plugin
incluye la dirección del servidor MCP. Si ya lo tenías instalado, actualizalo
y abrí una sesión nueva.

Para otros clientes compatibles con [Agent Plugins 1.0](https://agent-plugins.org/),
generamos [paquetes portables](CONTRIBUTING.md#paquetes-portables) con las mismas skills.

## Instalar el marketplace en Codex

Necesitás una versión reciente de Codex con soporte para plugins.

```bash
codex plugin marketplace add dwaynemac/padma-ai-plugins
```

Después:

1. Abrí el catálogo con `/plugins` en Codex CLI o desde **Plugins** en la app de ChatGPT/Codex.
2. Elegí **PADMA AI Plugins**.
3. Instalá el plugin que quieras usar.
4. Iniciá una tarea nueva para que el agente cargue sus skills y herramientas.

### Actualizar en Codex

Ejecutá este comando en la terminal:

```bash
codex plugin marketplace upgrade padma-ai-plugins
```

Codex comprueba la revisión de Git del marketplace. Si hay una revisión nueva,
actualiza el catálogo local y refresca los archivos de los plugins que ya tenés
instalados desde ese marketplace. Después, iniciá una sesión nueva de Codex para
cargar los cambios. Si la app de escritorio sigue mostrando la versión anterior,
reiniciá la app.
[Referencia de Codex CLI](https://learn.chatgpt.com/docs/cli/reference#codex-plugin-marketplace) · [Implementación de la actualización en Codex](https://github.com/openai/codex/blob/rust-v0.170.0/codex-rs/core-plugins/src/manager.rs#L3139-L3184)

## Instalar el marketplace en Claude Code

Necesitás una versión reciente de Claude Code con soporte para plugins.

```bash
claude plugin marketplace add dwaynemac/padma-ai-plugins
claude plugin install crm@padma-ai-plugins
claude plugin install money@padma-ai-plugins
claude plugin install learn@padma-ai-plugins
claude plugin install ebooks@padma-ai-plugins
claude plugin install padma@padma-ai-plugins
```

El plugin `padma` coordina CRM, Money y Learn: no declara servidores MCP. Para
usar un solo producto, instalá únicamente su plugin:

```bash
claude plugin install money@padma-ai-plugins
# o
claude plugin install crm@padma-ai-plugins
```

Iniciá o reiniciá Claude Code para cargar las skills y herramientas del plugin.
Si ya tenés una sesión abierta, también podés ejecutar `/reload-plugins`.

### Actualizar en Claude Code

**Actualización automática.** Claude Code la desactiva por defecto para
marketplaces de terceros como `padma-ai-plugins`. Para activarla, abrí `/plugin`
en una sesión interactiva y elegí **Marketplaces** → **padma-ai-plugins** →
**Enable auto-update**. Después del primer mensaje de una sesión, Claude Code
espera hasta diez minutos antes de refrescar el catálogo y actualizar en disco
los plugins instalados. Cuando te avise que hay una actualización, ejecutá
`/reload-plugins` para aplicarla en esa sesión o cargala al volver a iniciar
Claude Code.
[Actualizaciones de plugins en Claude Code](https://code.claude.com/docs/en/plugins/install#keep-plugins-updated) · [Cuándo se ejecutan](https://code.claude.com/docs/en/plugins/loading#when-auto-update-runs)

**Actualización manual.** Para actualizar el catálogo y los plugins instalados
desde PADMA en una sola operación, elegí `/plugin` → **Marketplaces** →
**padma-ai-plugins** → **Update marketplace**. Para hacerlo desde la terminal,
refrescá el catálogo y después actualizá cada plugin instalado que quieras
poner al día. Por ejemplo, para `money`:

```bash
claude plugin marketplace update padma-ai-plugins
claude plugin update money@padma-ai-plugins
```

El primer comando refresca el catálogo. El segundo actualiza la copia de
`money` en disco. Para cargar cambios hechos desde la terminal, ejecutá
`/reload-plugins` en la sesión abierta o volvé a iniciar Claude Code. Si hiciste
los cambios desde el panel `/plugin`, Claude Code intenta aplicarlos al cerrar
el panel y te avisa si queda una recarga pendiente.
[Comandos de plugins de Claude Code](https://code.claude.com/docs/en/plugins/cli-reference#plugin-marketplace-update) · [Recarga de plugins](https://code.claude.com/docs/en/plugins/cli-reference#reload-plugins)

### Cambios en los servidores MCP remotos

PADMA despliega los cambios de herramientas y lógica de CRM, Money y Learn
en sus servidores MCP. Para recibir cambios en los archivos del plugin, como
skills, comandos o la configuración de conexión MCP, actualizá el plugin en tu
cliente con los pasos de arriba. Cada despliegue del servidor y cada publicación
del plugin tienen su propio ciclo de actualización.

## Plugins disponibles

### Learn DeROSE

Como alumno, elegí [`learn-derose`](plugins/learn-derose/skills/learn-derose/SKILL.md)
e iniciá sesión en Learn. Probá «¿Qué clases tengo disponibles mañana?» o
«¿A qué hora es mi próxima reserva?». Para reservar o cancelar necesitás
autorizar también la escritura. Si una cancelación es tardía, revisá el
impacto sobre tu cuota antes de confirmarla. Si se corta la conexión,
el asistente tiene instrucciones de consultar el estado antes de dar por
hecha una reserva o cancelación.

El servidor de alumnos usa `https://learn.derose.app/mcp/student`.
Los clientes locales necesitan registro OAuth con retorno a localhost y PKCE.
Para ChatGPT usamos el [paquete portable de alumnos](docs/learn-derose-publication.md).
El plugin docente sigue disponible por separado.

### Learn

Conecta al teacher con la administración de sus escuelas en
[Learn](https://learn.derose.app/) mediante el servidor MCP `learn` y la skill
`padma-learn`. Requiere que Learn tenga habilitado su MCP docente y que Accounts
admita el scope `learn`; instalar este paquete no despliega esos cambios.

Permite administrar publicaciones con contenido y enlaces suministrados,
alumnos y accesos, suscripciones, cursos con módulos y sus miembros, reservas y check-ins.
Incluye reportes estructurados de check-ins, reservas, distribución de check-ins
y clases por instructor, conservando permisos, períodos y filtros de `/admin`.

Para cambiar el acceso de un alumno desde una fecha futura, usá `padma-learn`.
La skill puede programar el fin del permiso actual y el inicio de uno vinculado
a la plantilla nueva cuando el cambio se resuelve por vigencia de grants.
Los cambios de precio se gestionan por separado. Consultá
[el flujo de cambio programado](plugins/learn/skills/padma-learn/references/mcp-operations.md#cambiar-una-plantilla-de-acceso-desde-una-fecha-futura).

Cuando el servidor conectado expone las tools de precios para invitados, permite
consultar y cambiar el default escolar, listar templates de pago elegibles y
configurar cada clase para heredar, ser sin costo o usar un template específico.
Las lecturas muestran el precio efectivo; sin cobro se conserva la confirmación
manual. Actualizar el plugin no despliega estas capacidades en Learn.

Cuando el servidor conectado anuncia las tools de módulos, permite crearlos,
renombrarlos, reordenarlos y eliminarlos, además de asignar o quitar contenido
de cada módulo. Eliminar un módulo conserva sus publicaciones en el curso sin
módulo. Estas operaciones requieren el soporte correspondiente desplegado en
Learn; el plugin comprueba las tools y campos disponibles antes de usarlos.

Las operaciones de suscripciones respetan las reglas existentes de Stripe,
MercadoPago y suscripciones manuales. Podés consultar aumentos programados,
otros cambios pendientes y el historial de cambios de suscripciones.

No administra cuentas de teachers ni configuración global; no automatiza
duplicación avanzada, híbridos, reuniones Zoom ni grabaciones. Las reservas
personales de alumnos usan su integración propia.

#### Configurar el acceso

1. Instalá `learn` e iniciá una tarea nueva.
2. Conectá el MCP mediante Accounts OAuth con tu usuario de PADMA habilitado
   como docente en Learn. El cliente descubre CIMD/DCR y usa PKCE; no configures
   un Client ID ni un Client Secret compartidos.
3. Autorizá las escuelas necesarias con `openid profile account learn`.
4. Verificá con `Listá mis escuelas autorizadas de Learn.` y después consultá
   `get_account_context` de la escuela seleccionada. El teacher debe existir y
   conservar su vinculación en Learn.

El recurso predeterminado es `https://learn.derose.app/mcp`; la alternativa
PADMA es `https://learn.padm.am/mcp`. Al cambiar el endpoint, la URL configurada,
el resource OAuth y la dependencia de la skill deben coincidir. Cada recurso
requiere su grant: una conexión CRM o Money no autoriza Learn.

Toda escritura usa `request_id` para reintentos; las modificaciones y
eliminaciones comprueban la revisión vigente con `expected_updated_at`.
La skill enseña a releer el resultado y distinguir cambios locales, efectos
confirmados por gateways y sincronizaciones pendientes.
Consultá el [contrato de operaciones](plugins/learn/skills/padma-learn/references/mcp-operations.md)
y la [guía de reportes](plugins/learn/skills/padma-learn/references/reports.md).

### eBooks

El plugin `ebooks` conecta con el MCP de producción de DeROSE eBooks. Podés
consultar el catálogo autorizado, buscar pasajes y obtener citas con enlaces
a la edición y la ubicación en el lector. Usá
[buscar-y-citar-ebooks](plugins/ebooks/skills/buscar-y-citar-ebooks/SKILL.md)
cuando quieras verificar una cita o buscar referencias sobre un tema.
La skill usa búsqueda semántica para preguntas y temas, y búsqueda por
palabras para términos y frases concretas. Verifica cada cita con el MCP.
La skill puede leer una obra completa para fundamentar respuestas o crear
contenido original. Ofrece citas breves y enlaces al lector, y rechaza la
entrega del libro íntegro, incluso en fragmentos sucesivos.
Si hace falta conectar la cuenta de DeROSE eBooks, te lo indica antes de
continuar.

También incluye la skill de
[nombres de ásanas de Swásthya Yôga](plugins/ebooks/skills/asana-names-swasthya-yoga/SKILL.md),
que verifica la grafía y las variantes con referencias incluidas en el plugin.
Podés usar esas referencias sin conectarte al MCP de eBooks.

En Codex, conectá DeROSE eBooks e iniciá sesión cuando se abra el lector.
Codex descubre la configuración de OAuth y registra su cliente. Para
autorizarlo, necesitás acceso vigente al catálogo completo de DeROSE eBooks.
Otros clientes pueden requerir un registro previo de su URL de retorno.
La primera entrega de texto, incluso en un extracto de búsqueda, puede
registrar el uso de la obra.

### PADMA

Coordina los plugins CRM, Money y Learn para trabajar con la situación
comercial, financiera y educativa de una escuela sin perder los límites entre
productos. No declara servidores MCP propios: las herramientas son provistas
por los plugins `crm`, `money` y `learn`, instalados por separado.

Permite:

- ubicar cada pregunta en su fuente de verdad dentro de PADMA;
- buscar o registrar contactos y comunicaciones, y analizar métricas comerciales mediante CRM;
- consultar y administrar las operaciones financieras disponibles en Money;
- relacionar un contacto confirmado en CRM con su registro, docente, Learn ID, LTV, plan actual y movimientos de Money mediante el `padma_id` compartido;
- preparar panoramas combinados con períodos, organizaciones y fuentes claras;
- relacionar alumnos de Learn con contactos CRM y Money mediante vínculos verificados;
- consultar accesos, suscripciones, cursos y asistencia mediante la skill docente de Learn;
- reconocer capacidades no disponibles o plugins que faltan.

El plugin incluye la skill `padma-assistant`, una versión orientada al usuario
final del mapa de ecosistema que usan los developers. Evita detalles de
repositorios, modelos y rutas internas; enseña al agente a elegir el MCP
correcto y a no mezclar tenants, identificadores, monedas ni fechas.

#### Análisis integral de contactos y escuelas

- **Un contacto.** Reuní su relación con la escuela y sus comunicaciones en
  CRM junto con las tareas pendientes asociadas. Revisá sus accesos habilitados,
  el estado de sus suscripciones y los cambios programados en Learn, y sus
  planes, movimientos recientes y meses vencidos impagos en Money.
  [Análisis de un contacto](plugins/padma/skills/padma-assistant/references/cross-product-workflows.md#analisis-de-un-contacto)
- **La escuela.** Cruzá métricas de captación, asistencia y finanzas para
  entender qué cambió en el período que te interesa. Si necesitás actuar sobre
  casos concretos, pedí una lista ordenada según tu objetivo.
  [Panorama de la escuela](plugins/padma/skills/padma-assistant/references/cross-product-workflows.md#panorama-de-la-escuela)

`padma` indica las fuentes, los períodos y los datos que quedaron sin verificar.

#### Elegir el modo de instalación

- Instalá `crm`, `money` y/o `learn` según los productos que necesites consultar.
- Agregá `padma` para coordinar los productos instalados.
- Para un único producto, instalá sólo su plugin.

#### Configurar el acceso

1. Instalá `padma` y los plugins de producto necesarios, e iniciá una tarea nueva.
2. Conectá cada MCP cuando el cliente lo solicite. Cada servidor tiene su
   propio recurso y grant OAuth; seguí la configuración de su plugin.
3. Autorizá las organizaciones necesarias en cada producto.
4. Si usás CRM, verificá con `Listá las cuentas de CRM que tengo autorizadas.`
5. Si usás Money, verificá con `Listá los negocios de Money que tengo autorizados.`
6. Si usás Learn, verificá con `Listá mis escuelas autorizadas de Learn.` y
   consultá `get_account_context` de la escuela elegida.
7. Para un análisis combinado, seleccioná la organización de cada producto de
   forma independiente; nombres parecidos no prueban que sean el mismo tenant.

#### Relacionar un contacto entre CRM y Money

1. Buscá el contacto dentro de la cuenta CRM seleccionada y conservá el
   `padma_id` devuelto.
2. Seleccioná el negocio Money de forma independiente mediante
   `list_businesses`; el `padma_id` no reemplaza al `business_id`.
3. Usá `search_contacts` de Money con `padma_id` para verificar una coincidencia
   exacta dentro de ese negocio. La coincidencia incluye `id`, `name`,
   `padma_id` y `status`, y puede incluir `teacher`, `learn_id`, `ltv` y
   `current_plan`; cada uno puede ser nulo independientemente.
4. Usá `search_movements` con `contact_padma_id`, un período explícito y el
   mismo `business_id` para consultar directamente sus movimientos.
5. No envíes `contact_id` y `contact_padma_id` juntos, y recorré
   `next_cursor` cuando la búsqueda tenga más páginas.

Que no haya coincidencia en un negocio no prueba que el contacto no exista en
otro. CRM sigue siendo la fuente de relación y actividad del contacto; Money,
la fuente de planes y movimientos financieros.

#### Relacionar un alumno de Learn con CRM y Money

1. Seleccioná por separado la escuela Learn, la cuenta CRM y el negocio Money
   entre las organizaciones autorizadas por cada MCP.
2. Si partís de Learn, confirmá el alumno con `list_users` y `get_user` usando
   su `user_id`. El `id` del acceso escolar es `accounts_user_id`; no lo uses
   como ID de alumno. Una invitación pendiente puede no tener `user_id`.
3. Buscá candidatos en CRM con `response_fields: ["learn_user_id"]` y verificá
   que ese campo coincida con el `user_id` de Learn. Si partís de CRM, usá ese
   campo en Learn `get_user` para verificar su acceso en la escuela seleccionada.
4. Usá el `padma_id` del contacto CRM confirmado para consultar su contacto o
   movimientos en Money, como en el recorrido anterior.
5. Si partís de Money, verificá primero su `padma_id` en CRM y continuá hacia
   Learn. Contrastá cualquier `learn_id` de Money con el vínculo CRM y la
   consulta Learn; no deduzcas el vínculo por nombre o email solamente.

Si falta un vínculo o hay resultados contradictorios, el agente informa qué
parte no pudo confirmar. La consulta no crea ni fusiona contactos, invita
alumnos ni modifica vínculos. Learn es la fuente del acceso y actividad
educativa actual; el resumen guardado en CRM y los planes Money no prueban ese
acceso. Consultá el [workflow completo](plugins/padma/skills/padma-assistant/references/cross-product-workflows.md#relacionar-un-alumno-de-learn-con-crm-y-money).

### Money

Conecta el agente con [PADMA Money](https://money.derose.app/) mediante su servidor MCP oficial.

Permite:

- descubrir y seleccionar entre los negocios autorizados por OAuth;
- revisar [cotizaciones mensuales](plugins/money/skills/padma-money/references/mcp-operations.md#cotizaciones-mensuales), detectar faltantes, comparar valores con el proveedor y guardarlos con confirmación;
- consultar saldos de cuentas al cierre de una fecha, en la zona horaria del negocio y la moneda de cada cuenta;
- consultar cuentas, categorías, contactos enriquecidos con docente, Learn ID, LTV y plan actual, y movimientos;
- identificar planes con o sin deuda de pagos en un rango mensual inclusivo de hasta 36 meses, incluidos planes ya terminados;
- consultar y ajustar [lo previsto para un mes específico de un plan](plugins/money/skills/padma-money/references/mcp-operations.md#expectativa-de-un-mes-de-un-plan)
- buscar contactos por `padma_id` exacto y movimientos por `contact_padma_id`;
- filtrar movimientos por una o más categorías junto con todas sus subcategorías;
- analizar gastos, ingresos, períodos y posibles anomalías;
- crear, corregir, dividir y eliminar movimientos financieros;
- prorratear gastos en meses sucesivos, subdividir movimientos y revertir esas divisiones de forma segura;
- administrar cuentas, categorías y sus presupuestos mensuales en cualquiera de las monedas soportadas, movimientos recurrentes, planes y automatizaciones, incluida la eliminación segura de reglas recurrentes;
- aplicar confirmación, idempotencia y verificación en operaciones de escritura.

Para empezar, usá `$configuracion-inicial-money`. El agente pregunta cómo cobra y paga la escuela, qué saldos controla y qué quiere comparar al cierre. Revisa lo que ya existe y muestra cómo quedarían un cobro y un gasto. Solo crea las cuentas y categorías que confirmes.

El plugin incluye la skill `padma-money`, que enseña al agente el modelo financiero de Money, sus workflows seguros y las limitaciones reales de las herramientas disponibles.

Para consultar un saldo por fecha, usá `get_account_balance` con el `account_id` de `list_accounts` y una fecha `YYYY-MM-DD`. Incluye ese día completo; admite cuentas archivadas y excluye pendientes. Consultá el [contrato y ejemplo](plugins/money/skills/padma-money/references/mcp-operations.md#saldo-de-cuenta-en-get_account_balance).

Para buscar deuda de planes, usá `search_plans` con `has_debt: true` y ambas
fechas `from`/`to` en formato `YYYY-MM-DD`. Los días se normalizan al mes. Para
buscar planes activos en una fecha puntual, usá `active_on` en una consulta
aparte. Un mes activo impago cuenta desde el día siguiente al vencimiento en la
zona horaria del negocio, o desde el segundo día del mes cuando el plan no tiene
día de vencimiento configurado. `has_debt: false` devuelve el complemento entre
los planes activos en el rango. Omitirlo permite buscar todos esos planes.
Por defecto, el seguimiento de mensualidades respeta el mes de inicio del control de deuda de cada negocio. Para revisar también meses anteriores dentro del rango, usá `include_historical_debt: true`.
El filtro devuelve planes y la revisión de mensualidades consulta cada mes
para identificar los impagos. Consultá el [contrato completo y los ejemplos](plugins/money/skills/padma-money/references/mcp-operations.md#deuda-de-pagos-en-search_plans).

#### Configurar el acceso

1. Instalá el plugin e iniciá una tarea nueva.
2. Cuando el cliente lo solicite, conectá Money e iniciá sesión mediante OAuth.
   El cliente descubre automáticamente el método de registro OAuth compatible
   (CIMD o DCR); no configures un Client ID ni un Client Secret compartidos.
3. Autorizá el acceso a una o más cuentas. Money limitará cada operación a los negocios habilitados que también puedas usar localmente.
4. Probá la conexión con: `Listá los negocios de Money que tengo autorizados.`

El `mcp.json` portable declara OAuth explícitamente para los hosts de OpenAI.
El plugin no requiere una API key ni una variable de entorno. El cliente administra la sesión OAuth; no pegues códigos de autorización ni tokens en prompts, archivos del repositorio, logs o URLs.

Si una instalación anterior tenía un Client ID OAuth estático, actualizá el
plugin, eliminá esa configuración y desconectá/reconectá Money para que el
cliente use DCR.

### CRM

Conecta el agente con [PADMA CRM](https://crm.derose.app/) mediante su servidor
MCP oficial.

Permite:

- descubrir y seleccionar cuentas autorizadas por OAuth;
- buscar contactos por identidad, cumpleaños, estado, vínculo con la cuenta, actividad, fechas y motivos de baja;
- agregar o quitar etiquetas existentes de un contacto cuando el servidor expone `add_contact_tags` y `remove_contact_tags` (CRM MCP 1.19.0 o posterior), conservando las demás asignaciones y sin borrar etiquetas;
- descubrir etiquetas, métodos de marketing, motivos de baja y listas guardadas antes de usarlos;
- agregar o quitar métodos de marketing existentes de un contacto con `add_contact_marketing_methods` y `remove_contact_marketing_methods`, cuando el servidor expone el contrato de CRM MCP 2.1.0;
- consultar los métodos asignados al contacto con `get_contact` y `response_fields: ["marketing_methods"]`, o ver los de cada comunicación en `get_contact_history`, incluidos los archivados de la cuenta seleccionada;
- consultar una lista guardada respetando sus filtros, orden y columnas configuradas, incluida la edad calculada sin exponer la fecha de nacimiento; inspeccionar sus reglas mediante `list.filters` cuando el servidor las expone;
- agregar un contacto a una lista mediante una etiqueta existente cuando sus reglas de inclusión lo permiten, comprobar las demás condiciones y verificar la pertenencia después de asignarla;
- descubrir propiedades personalizadas y consultar valores seleccionados del contacto;
- consultar datos operativos del contacto dentro de la cuenta seleccionada;
- consultar bajo demanda el identificador de usuario de Learn y el resumen de actividad y riesgo de abandono calculado por Learn;
- recorrer el historial de actividad del contacto con paginación segura;
- crear contactos o reutilizar coincidencias exactas de email o teléfono sin reemplazar datos existentes;
- crear propiedades de sistema o de texto personalizadas sin duplicar valores normalizados;
- crear comunicaciones idempotentes bajo el usuario autenticado;
- corregir campos editables de una comunicación existente sin cambiar su contacto, autor ni metadatos de idempotencia;
- consultar campañas de email, crear y editar borradores, enviar una prueba y confirmar un envío inmediato o programado cuando el servidor expone las herramientas de CRM MCP 2.3.0. Consultá el [contrato de campañas](plugins/crm/skills/padma-crm/references/mcp-operations.md#email-campaigns);
- configurar y probar el [asistente de WhatsApp](plugins/crm/skills/padma-crm/references/mcp-operations.md#whatsapp-assistant) como administrador con CRM MCP 2.4.0. Podés ajustar las instrucciones, los datos de la escuela, las derivaciones y el público, y elegir el modo de cada línea. Activar respuestas automáticas requiere confirmar cada número;
- listar conversaciones de WhatsApp Business, leer su historial sin marcarlas como leídas y consultar nuevos mensajes entrantes en líneas habilitadas para MCP (CRM MCP 2.2.0);
- responder con texto en conversaciones existentes, agregar o quitar reacciones y consultar el estado de envío y entrega, según los permisos y la ventana de respuesta de 24 horas. Consultá el [contrato de WhatsApp Business](plugins/crm/skills/padma-crm/references/mcp-operations.md#whatsapp-business).
- crear comentarios visibles para la cuenta en el contacto seleccionado;
- listar y administrar proyectos operativos compartidos, sus miembros y el orden de sus secciones según el rol del usuario;
- crear y ordenar secciones de proyectos con `create_operations_project_section` y `reorder_operations_project_sections` (CRM MCP 1.20.0 o posterior), con permiso de escritura y rol admin o director; descubrir y reutilizar las secciones existentes, enviar la lista completa de IDs al ordenar y verificar cada cambio mediante lectura, sin mover tareas;
- listar, filtrar por proyecto y sección, asignar colaboradores, crear, editar, completar, reabrir y eliminar tareas operativas según los permisos del usuario, incluidos los accesos de colaboradores y miembros de proyecto;
- asignar una misma tarea a varios proyectos de la cuenta, mover su sección en uno sin alterar los demás y quitar asociaciones concretas sin borrar la tarea;
- consultar comentarios y cambios de tareas operativas en orden cronológico y publicar comentarios con autoría autenticada y paginación segura;
- configurar recurrencias diarias, semanales, mensuales o anuales y obtener la siguiente tarea al completar una ocurrencia;
- leer series mensuales persistidas y su fecha de actualización;
- comparar métricas con el mes anterior y el promedio de los tres meses previos;
- analizar contactos y conversión por método de marketing durante un rango mensual;
- analizar bajas por motivo durante un rango mensual;
- revisar las cinco etapas actuales de seguimiento comercial y abrir la lista de contactos de cada etapa;
- analizar el funnel histórico de procura, visitas, visitas perfil y matrículas durante un período.

El plugin incluye la skill `padma-crm`, que enseña al agente a preservar el
aislamiento entre cuentas, paginar búsquedas, minimizar la exposición de datos
personales y distinguir estadísticas faltantes de valores cero.

El agente prioriza e intenta primero el MCP. Si le pedís explícitamente usar el
navegador para CRM, puede acceder a la interfaz oficial después de comprobar e
intentar el MCP disponible, incluso si sus herramientas no están expuestas.
Por ejemplo: “Usá el navegador para consultar la lista de seguimiento de alumnos
en mi cuenta seleccionada”. Antes verifica identidad, cuenta y permisos en la
sesión de CRM. La excepción mantiene el alcance solicitado, la minimización de
datos y las confirmaciones de escritura; no permite eludir denegaciones,
autenticación, permisos ni restricciones de documentos gubernamentales. Sin esa
solicitud no cambia automáticamente de vía. Money y Learn conservan acceso solo por MCP.

#### Configurar el acceso

1. Instalá el plugin e iniciá una tarea nueva.
2. Cuando el cliente lo solicite, conectá CRM e iniciá sesión mediante OAuth.
   El cliente registrará automáticamente un cliente público mediante DCR; no
   configures un Client ID ni un Client Secret compartidos.
3. Autorizá una o más cuentas habilitadas. El hostname del MCP selecciona el
   recurso OAuth, pero no restringe la marca de las cuentas autorizadas.
4. Probá la conexión con: `Listá las cuentas de CRM que tengo autorizadas.`
5. Elegí una cuenta devuelta y verificá una llamada real, por ejemplo:
   `Mostrame las definiciones de estadísticas mensuales de esta cuenta.`

El plugin no requiere una API key ni una variable de entorno. El cliente
administra la sesión OAuth. Las escrituras disponibles permiten crear o
reutilizar contactos, agregar o quitar asignaciones de etiquetas existentes, crear propiedades, crear o corregir comunicaciones,
crear comentarios y gestionar proyectos y tareas operativas autorizadas.
También permiten consultar la actividad de cada tarea: comentarios, creación,
ediciones, movimientos y finalización, del más antiguo al más reciente.
Se pueden publicar comentarios; no se pueden editar ni eliminar mediante MCP.

## Ejemplos

### PADMA

- “Mostrame la situación integral de este contacto. ¿Qué sabemos de su relación con la escuela, su acceso, su asistencia y sus pagos?”
- “Dame un panorama comercial, financiero y de asistencia de mi escuela este trimestre.”
- “¿La mejora del funnel coincide con mayores ingresos? Separá hechos de interpretación.”
- “Buscá este contacto en CRM y revisá si tiene movimientos relacionados en Money.”
- “Tomá el `padma_id` de este contacto de CRM y listá sus movimientos de Money del último año.”
- “Tomá el `padma_id` de este contacto de CRM y mostrame su docente, Learn ID, LTV y plan actual en Money.”
- “¿Qué parte de esta consulta corresponde a CRM, Money o Learn?”

### Money

- “Compará la cotización de USD a ARS de noviembre con la del proveedor sin guardar cambios.”
- “Mostrame el saldo de la cuenta Caja al cierre del 31 de octubre de 2026.”
- “Mostrame los planes con deuda de pagos de enero a marzo de 2026, incluidos los que ya terminaron.”
- “Buscá este contacto y mostrame su docente, Learn ID, LTV y plan actual.”
- “¿Cuánto gastamos el mes pasado, separado por categoría?”
- “Mostrame los movimientos de esta categoría y todas sus subcategorías.”
- “Configurá un presupuesto mensual para esta categoría después de mostrarme el cambio.”
- “Buscá movimientos sin categoría y proponé cómo clasificarlos.”
- “Registrá este gasto después de mostrarme exactamente qué vas a crear.”
- “Eliminá este movimiento después de mostrarme sus datos y pedirme confirmación.”
- “Eliminá esta recurrencia después de mostrarme la regla y confirmar que los movimientos ya generados se conservan.”
- “Prorrateá este gasto en seis meses, empezando por su mes de reporte actual.”
- “Dividí este movimiento entre materiales y honorarios, conservando el total.”
- “Revertí esta división si ninguna de sus partes cambió.”
- “Compará este mes con el anterior y explicá las variaciones relevantes.”
- “Revisá esta cuenta contra el extracto y listá las diferencias sin modificar nada.”

### CRM

- “Buscá a Ana por email en la cuenta de Cerviño.”
- “¿Quién cumple años hoy en esta cuenta?”
- “Mostrame los contactos dados de baja por mudanza.”
- “Mostrame los contactos de esta lista guardada con sus columnas configuradas.”
- “Mostrame la edad actual de este contacto sin devolver su fecha de nacimiento.”
- “Mostrame la actividad reciente de este contacto.”
- “Mostrame el resumen de actividad de Learn de este contacto.”
- “Listá las propiedades personalizadas disponibles y mostrame el apodo de este contacto.”
- “Agregá la etiqueta existente que seleccioné a este contacto.”
- “Quitá esta etiqueta del contacto sin borrar la etiqueta de la cuenta.”
- “Agregá este teléfono al contacto que acabo de seleccionar.”
- “Registrá a Ana como prospect con este email y teléfono.”
- “Guardá esta llamada saliente en el contacto que acabo de seleccionar.”
- “Corregí el medio y la fecha de esta comunicación.”
- “Probá cómo respondería el asistente de WhatsApp si alguien pide una clase de prueba. Mostrame el resultado sin guardar cambios.”
- “Mostrame las conversaciones no leídas de WhatsApp Business de esta cuenta.”
- “Mostrame los métodos de marketing de este contacto y en qué comunicación se registraron.”
- “Agregá el método de marketing Instagram al contacto que seleccioné.”
- “Agregá este comentario al contacto que acabo de seleccionar.”
- “Listá los proyectos operativos disponibles en esta cuenta.”
- “Creá una sección en este proyecto operativo y ordená sus secciones como te indiqué.”
- “Mostrame todas mis tareas operativas activas, incluidas las de más adelante.”
- “Mostrame las tareas operativas que no tienen proyecto.”
- “Asigná esta tarea a dos proyectos y mostrame en qué sección quedó en cada uno.”
- “Mové esta tarea a otra sección del proyecto seleccionado, conservando sus otros proyectos.”
- “Creá una tarea para llamar a este contacto mañana y asignásela a esta persona.”
- “Completá esta tarea; si te pido eliminarla, mostrame sus datos y confirmá antes.”
- “Mostrame los comentarios y cambios de esta tarea operativa en orden cronológico.”
- “Publicá este mensaje en la tarea operativa que acabo de seleccionar.”
- “Mostrame alumnos y bajas mes a mes durante el último año.”
- “Compará la efectividad de este mes con el mes anterior.”
- “Compará la conversión por método de marketing de los últimos seis meses.”
- “Mostrame las bajas agrupadas por motivo durante el último año.”
- “Mostrame cuántos contactos necesitan seguimiento ahora en cada etapa y abrí la lista de Perfil.”
- “Analizá el funnel histórico de conversión de los últimos seis meses.”

## Estructura

```text
.agents/plugins/marketplace.json   catálogo de Codex
.claude-plugin/marketplace.json    catálogo de Claude Code
plugins/                           plugins instalables
portable/                          manifiestos portables de CRM, PADMA Learn, Learn DeROSE y Money
  padma/
    .codex-plugin/plugin.json      manifiesto de Codex
    .claude-plugin/plugin.json     manifiesto de Claude Code
  money/                           integración MCP con PADMA Money
  crm/                             integración MCP con PADMA CRM
  learn/                           integración MCP docente con Learn
```

Los catálogos no son intercambiables: cada cliente usa un esquema de
`marketplace.json` distinto. Los manifiestos específicos sólo describen el
empaquetado; el contenido compartido permanece en `skills/` y `.mcp.json`.

Las skills específicas de un producto viajan dentro de su plugin. Las skills
independientes podrán publicarse bajo `skills/` cuando no necesiten MCP ni otro
componente adicional.

## Seguridad y alcance

- Cada integración debe respetar la lista de organizaciones autorizadas por sus credenciales y usar cualquier selector de organización solo dentro de esa lista.
- Los secretos deben permanecer fuera del repositorio.
- El agente debe mostrar y confirmar cambios financieros cuando el usuario todavía no haya autorizado la operación exacta.
- Los datos personales de CRM deben limitarse a lo necesario para responder la solicitud y nunca mezclarse entre cuentas.
- Las reglas de negocio, permisos e invariantes siguen viviendo en las aplicaciones PADMA; las skills orientan al agente, no reemplazan esas protecciones.

## Contribuir

Consultá [CONTRIBUTING.md](CONTRIBUTING.md) para agregar o actualizar un plugin o una skill.

## Documentación relacionada

- [Plugins de Codex](https://developers.openai.com/codex/plugins)
- [Crear y distribuir plugins](https://developers.openai.com/codex/plugins/build)
- [Plugins de Claude Code](https://code.claude.com/docs/en/plugins)
- [Marketplaces de Claude Code](https://code.claude.com/docs/en/plugin-marketplaces)

## Publicación de PADMA CRM en ChatGPT

El plan, los requisitos pendientes y la verificación están en [docs/crm-publication.md](docs/crm-publication.md). El paquete está en preparación; esta documentación no implica publicación ni aprobación.
