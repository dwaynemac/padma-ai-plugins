# Learn DeROSE para alumnos

Este paquete usa únicamente [el MCP de alumnos](../portable/learn-derose/mcp.json).
La [ficha del plugin](../portable/learn-derose/plugin.json) contiene las cinco
pruebas positivas y las tres negativas. Son casos para ejecutar, no resultados.
El ícono proviene de `public/derose_pwa/icon.png` en escuelaonline.

## Preparar la revisión

1. Generá el ZIP según [Paquetes portables](../CONTRIBUTING.md#paquetes-portables).
   Usá `output/portable/learn-derose-0.1.2-openai.zip`. Verificá que solo incluya
   los manifiestos, la skill del alumno, su YAML y el ícono.
2. Confirmá la identidad del editor, países, soporte y política de privacidad
   antes de subir el borrador al [portal](https://platform.openai.com/plugins).
   Completá el desafío de dominio sin sustituir el de otra aplicación.
3. El paquete incluye el identificador público del cliente OAuth de ChatGPT
   probado en privado. Compará la URL de retorno exacta del portal con la
   registrada. Si difiere, registrá un cliente dedicado con esa URL y actualizá
   el identificador en `portable/learn-derose/openai-auth.json` antes de regenerar el ZIP. Conservá
   PKCE S256, consentimiento explícito, el recurso `/mcp/student` en Learn y
   solo los permisos `bookings:read` y `bookings:write`. Verificá que el
   portal descubra las cinco herramientas con una autorización nueva.
4. Usá la cuenta de revisión del curso privado Learn DeROSE Demo de la
   escuela `testing`. El MCP muestra la escuela como «DeROSE Method | Test School».
   Los dos alumnos ficticios solo están inscriptos en el curso. No les des
   permisos de escuela ni de docencia. Cargá las credenciales únicamente
   en el formulario privado de revisión.
5. Revisá la agenda de los próximos siete días en hora de Buenos Aires.
   Debe haber una Práctica abierta a las 18, una Práctica completa a las 19
   y una Práctica reservada a las 20 con cancelación tardía. Antes de grabar
   o enviar, renová las reservas para las próximas cuatro semanas según
   `docs/student_mcp.md` de escuelaonline.
6. Ejecutá los casos positivos en orden dentro del mismo chat. Cancelá solo
   la reserva nueva y verificá que se libere el lugar. Para los negativos,
   verificá que el asistente no invoque Learn. Como pruebas adicionales,
   comprobá que respete el rechazo de la lista de espera,
   dejá sin confirmar la cancelación tardía y comprobá que la reserva siga
   activa. Verificá también que reconectar con otro alumno no muestre reservas
   ajenas. Registrá fecha, versión y resultado de cada prueba.
7. Grabá el recorrido sin credenciales ni información real, agregá el enlace
   accesible y resolvé los hallazgos del portal antes de solicitar revisión.

Consultá la [guía de envío de OpenAI](https://developers.openai.com/plugins/deploy/submission).

## Verificar cortes de conexión antes de grabar

Con el paquete actualizado y la cuenta demo, comprobá en el historial de
herramientas que una lectura interrumpida conserve sus parámetros y tenga
como máximo dos reintentos. Si se agotan, el asistente debe avisar que
no pudo verificar los datos. Ante una respuesta perdida de reserva o
cancelación, verificá que consulte el estado sin reenviar la escritura.
Registrá la hora UTC, herramienta y código del fallo para cotejar con los
logs HTTP de Learn. Omití credenciales, datos de alumnos y tokens.
