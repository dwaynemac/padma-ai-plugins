# Suscripciones de alumnos

La suscripción de Learn regula el acceso educativo y puede estar vinculada a
cobros externos. Consultá la escuela, el alumno, el estado, el proveedor de pago,
el importe y la moneda antes de interpretar una suscripción.

- Usá `list_subscriptions` y `get_subscription` para consultar suscripciones
  existentes y `list_subscription_payments` para consultar su historial de pagos.
  Conservá la escuela y el ID de suscripción durante la consulta.
- Separá el estado que muestra Learn del resultado confirmado por el proveedor.
  Una solicitud o una sincronización pendiente no confirma un cobro ni un
  reembolso.

## Cambios programados

- Usá `list_subscription_updates(pending: true)` para consultar qué está
  programado. Si el pedido se refiere a una suscripción, pasá su
  `subscription_id` verificado. Para el historial completo, omití `pending` e
  identificá los cambios aplicados por `updated_subscription_at` y los
  reemplazados por `superseded_at`. Conservá los filtros y seguí `next_cursor`.
- Para cambios de precio, mostrá el importe previsto (`new_amount_cents`)
  y la fecha programada (`run_update_on`). Si el usuario pide solo aumentos
  pendientes, compará con el importe vigente de la suscripción. Un cambio
  pendiente puede tener su fecha programada en el pasado.

## Eliminar registros locales

Para eliminar un registro local autorizado, usá `delete_subscription` o
`delete_subscription_update` con su revisión vigente. Verificá que el usuario
haya pedido esa eliminación concreta. Si pide cancelar la suscripción con el
proveedor, llevalo a la interfaz de Learn para realizar la cancelación.

## Operar en la interfaz de Learn

Pedile al usuario que entre en **Administración** de la escuela correcta, o abrí
la sección desde su sesión si tenés navegador y te lo autoriza. Confirmá escuela,
alumno y registro con las lecturas del MCP.

| Operación | Dónde encontrarla |
| --- | --- |
| Importar, editar, sincronizar, pausar, reactivar o cancelar una suscripción | **Suscripciones**. Abrí la suscripción existente o buscá la opción de importación. Las acciones disponibles dependen del proveedor, estado y permisos. |
| Programar un cambio, editarlo o ejecutarlo ahora | Abrí la suscripción y buscá su historial de **Cambios programados**. |
| Revisar un cobro o ubicar el pago a reembolsar | Abrí la suscripción y revisá el historial de pagos. Identificá el pago por referencia, importe y moneda antes de derivar la acción al usuario. |
| Configurar precios de reservas de invitados | En la configuración de la escuela, buscá la sección de **Reservas de invitados** para definir el precio por defecto. Para una clase concreta, abrí la publicación y revisá sus opciones para heredar el precio, ofrecerla sin costo o elegir otro. |

El navegador puede ayudarte a encontrar la pantalla, verificar los datos y
acompañar al usuario en pasos permitidos. Para iniciar o confirmar compras,
cobros, reembolsos, altas de suscripción u otras operaciones restringidas,
cedé el control al usuario para que las complete en Learn. Evitá enlaces
directos a checkout o páginas que inicien transacciones. Una vez que el usuario
termine, podés consultar nuevamente el estado y reportar lo que figure
confirmado.
