---
name: buscar-y-citar-ebooks
description: Buscá pasajes, verificá citas textuales y compará obras autorizadas mediante el MCP de DeROSE eBooks. Usala cuando el usuario pida pasajes, citas o fuentes en el lector, incluso si solo indica un tema.
---

# Buscar y citar en DeROSE eBooks

Usá las herramientas del servidor MCP `ebooks` como única fuente del catálogo, los pasajes y los enlaces al lector. No recurras a la web, al lector en el navegador ni a llamadas HTTP manuales, aunque el MCP falle o no devuelva resultados.

1. Para explorar el catálogo, usá `list_books`. Para verificar las ediciones o el índice de una obra, usá `get_book` con el `book_id` devuelto por el MCP. Si necesitás seguir consultando esos listados, pasá el `next_cursor` como `cursor` a la misma herramienta.
2. Buscá el término o una frase breve con `search`. Si no encontrás un pasaje útil, probá variantes o buscá en el idioma de la obra cuando lo conozcas. Usá los resultados para orientar la búsqueda y llamá a `fetch` con el `id` elegido para verificar el texto en contexto. Seguí `metadata.next_id` si el pasaje continúa.
3. Citá el pasaje tal como aparece en `fetch`. Incluí el título y, cuando estén disponibles, autoría, edición, sección y página. Usá la `url` devuelta por `fetch` para abrir el pasaje en el lector. En PDF, identificá el número que devuelve el MCP como página del PDF. Si traducís o parafraseás, indicá que es una traducción o paráfrasis.

Si las herramientas de `ebooks` no están disponibles o la sesión requiere OAuth, explicá el impedimento y pedile al usuario que conecte o reconecte DeROSE eBooks antes de continuar. Si el MCP deniega el acceso, indicá que la cuenta necesita una invitación al MCP y acceso vigente al catálogo. Si la búsqueda no devuelve un pasaje accesible o `fetch` no permite verificarlo, explicá qué faltó para respaldar la cita.

Los extractos de búsqueda y la lectura de texto pueden registrar el primer uso de la obra. Para una consulta que solo pida catálogo o datos bibliográficos, usá `list_books` o `get_book`.
