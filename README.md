
## Alcance de TaskFlow

Problema: necesito organizar actividades académicas y saber cuáles faltan.
Usuario objetivo: estudiante que planifica entregas semanales.

### Historias de usuario y criterios de aceptación

1. Como estudiante, quiero listar mis tareas para ver qué debo hacer.
   Criterio: la lista muestra título, prioridad y estado de cada tarea.
2. Como estudiante, quiero abrir una tarea para leer su descripción.
   Criterio: al tocar una tarjeta aparece el detalle de la tarea elegida.
3. Como estudiante, quiero crear una tarea para registrar un pendiente.
   Criterio: el formulario guarda una tarea válida y la lista la muestra.
4. Como estudiante, quiero editar una tarea para corregir sus datos.
   Criterio: los cambios guardados aparecen en lista y detalle.
5. Como estudiante, quiero eliminar una tarea terminada para limpiar la lista.
   Criterio: después de confirmar, la tarea desaparece de la lista.

### Modelo de datos

Task: id (entero único), title (texto), description (texto),
priority (Alta, Media o Baja), isCompleted (verdadero/falso),
userId (entero que identifica al usuario de prueba).

### Pantallas previstas

- Lista: tarjetas de tareas y acción para crear.
- Detalle: información completa y futuras acciones de editar o eliminar.
- Formulario: campos de título, descripción y prioridad.

### Requisitos no funcionales

- La navegación debe tener textos comprensibles.
- Un id inexistente debe mostrar un mensaje en vez de cerrar la app.

### Contrato de API que necesitaremos

- GET /tasks: listar tareas
- GET /tasks/:id: consultar detalle
- POST /tasks: crear tarea
- PATCH /tasks/:id: actualizar tarea
- DELETE /tasks/:id: eliminar tarea

La API concreta se elegirá después. Estas rutas son requisitos, no
direcciones de un servidor ya conectado.

## API de tareas

TaskFlow lee sus tareas de JSONPlaceholder, una API pública de práctica.

- URL exacta: https://jsonplaceholder.typicode.com/todos?userId=2
- Método: GET
- Parámetro userId: filtra las tareas de un usuario. En TaskFlow la constante `TaskApiService.userId` vale 2.
- Campos que llegan de la API: `userId`, `id`, `title` y `completed`.
- Valores que TaskFlow completa por defecto: `description` ("Sin descripción (API)") y `priority` ("Sin prioridad (API)"), porque la API no los entrega.
- Marcar una tarea como completada es un cambio local: se guarda solo en memoria y se pierde al reiniciar la app, porque JSONPlaceholder no guarda cambios.
- Arquitectura: `TaskApiService` (HTTP con Dio) -> `RemoteTaskRepository` -> `TasksViewModel` -> pantallas.


## Estados de la lista de tareas

La pantalla de tareas distingue cuatro situaciones:

- Carga: se muestra un indicador de progreso mientras la petición está pendiente.
- Éxito: se muestra una tarjeta por cada tarea recibida de la API.
- Vacío: la API responde correctamente pero sin tareas. Se muestra un mensaje y el botón Actualizar.
- Error: la petición falla y se muestra un mensaje con el botón Reintentar.

Cómo provoqué cada estado:

- Éxito: con internet, `userId = 2` devuelve tareas.
- Vacío: cambié temporalmente `TaskApiService.userId` a 9999, un usuario que no existe, y la API devolvió una lista vacía. Luego restauré el valor 2.
- Error: apagué el WiFi y los datos del celular y pulsé actualizar. Al reactivar internet, el botón Reintentar recuperó la lista sin reiniciar la app.

Una lista vacía es una respuesta válida; un error significa que no se sabe qué tareas hay.


## Formulario de tareas

La pantalla "Nueva tarea" (ruta `/new`) permite preparar una tarea con título, descripción, prioridad y una fecha límite opcional.

- Título: obligatorio, mínimo 3 caracteres.
- Descripción: opcional, máximo 200 caracteres.
- Prioridad: Alta, Media o Baja (por defecto Media).
- Fecha límite: opcional, elegida con `showDatePicker`; no es necesaria para guardar.

Guardar devuelve un borrador (`TaskDraft`) a la lista y muestra un mensaje de confirmación. Todavía no envía datos a la API; la creación con POST se implementará en la sesión 10.


## CRUD de tareas

TaskFlow permite crear, editar y eliminar tareas, y actualiza la lista tras cada respuesta de la API.

- Crear: `POST /todos` con `title`, `completed` y `userId`.
- Editar el título: `PATCH /todos/:id` con `title` y `completed`.
- Eliminar: `DELETE /todos/:id`, con un diálogo de confirmación previo.

Importante: JSONPlaceholder simula las escrituras. Responde con éxito (HTTP 200 o 201) pero no guarda los cambios, por lo que al recargar la lista las tareas vuelven a su estado original. La API siempre devuelve el id 201 al crear, así que el repositorio asigna un id propio cuando ese ya existe. Las tareas creadas en la app no existen en el servidor, por lo que no se les envía PATCH.

La descripción y la prioridad no forman parte de la API de práctica: se conservan solo de forma local.

La app solo muestra un mensaje de éxito después de recibir la respuesta; si la petición falla, muestra un mensaje de error.


## Manejo de errores

TaskFlow traduce los errores técnicos de la red a mensajes comprensibles mediante `TaskFailure`, definido en `lib/core/task_failure.dart`. La vista nunca muestra el error técnico; este queda solo en la consola.

- Sin conexión: "Revisa tu conexión a internet."
- Tiempo agotado: "El servidor tardó demasiado en responder."
- Respuesta HTTP 4xx o 5xx: "La API no pudo atender la solicitud (HTTP 404)." o "El servidor tuvo un problema (HTTP 500)."
- Datos inesperados: "La API devolvió datos inesperados."

La traducción ocurre en `RemoteTaskRepository`; el ViewModel guarda el mensaje y la lista ofrece el botón Reintentar para recuperar la carga.

Control de envíos: el ViewModel tiene la bandera `isSaving`. Mientras se crea, edita o elimina una tarea, los botones se deshabilitan para evitar solicitudes duplicadas. Si la creación falla, el formulario permanece abierto y conserva lo escrito.

Cómo provoqué los errores: apagué el WiFi y los datos para el error de conexión, y cambié temporalmente la ruta `/todos` por `/ruta-inexistente` para obtener un HTTP 404. Después restauré la ruta original.


## Pruebas

TaskFlow incluye pruebas automáticas que no dependen de internet. Usan `FakeTaskRepository`, un repositorio en memoria que reemplaza a la API real.

- `test/task_model_test.dart`: comprueba que `Task.fromJson` convierte `completed` y completa los campos que la API no entrega.
- `test/tasks_view_model_test.dart`: comprueba el estado vacío, el mensaje de error y la carga de tareas.
- `test/task_widgets_test.dart`: comprueba que el formulario exige un título y que la lista muestra el estado vacío y el error con el botón Reintentar.

Para ejecutarlas: `flutter test`


## Preferencias del usuario

La pantalla de Configuración (ruta `/settings`, icono de engranaje en la lista) permite guardar el nombre mostrado. TaskFlow lo recuerda al cerrar y volver a abrir la aplicación.

- Paquete: `shared_preferences` (API `SharedPreferencesAsync`).
- Clave: `user_name`. Si no hay nada guardado, se usa el nombre inicial "Estudiante".
- Clase: `UserPreferences` en `lib/core/user_preferences.dart`.

Es una preferencia local y no sensible. No es una sesión autenticada: la API de práctica no exige autenticación, por lo que no se guardan contraseñas ni tokens.


## Búsqueda y filtros

La lista de tareas permite buscar por título, filtrar por estado y recuperar la lista completa.

- Buscar por título: compara el texto con el título sin distinguir mayúsculas.
- Solo pendientes: oculta las tareas completadas. Se puede combinar con la búsqueda.
- Limpiar filtros: borra el texto y apaga el filtro para volver a la lista completa.
- Sin resultados: si ninguna tarea cumple los filtros se muestra "No hay resultados para estos filtros.". Es distinto del estado vacío de la API.

El filtro solo cambia lo que se muestra: `TasksViewModel.visibleTasks` es una lista derivada y la lista original (`tasks`) no se modifica, por lo que no hace falta volver a consultar la API.

Accesibilidad: los botones de icono tienen `tooltip`, los iconos de estado tienen etiqueta para lectores de pantalla ("Completada" o "Pendiente") y el estado no depende solo del color.
