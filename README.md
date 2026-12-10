# TaskFlow

Aplicación móvil de gestión de tareas hecha con Flutter. Proyecto del curso de Desarrollo móvil con Flutter, Universidad Laica Eloy Alfaro de Manabí.

Autor: Juan David Mendoza Vélez

## Problema y usuario objetivo

Problema: necesito organizar actividades académicas y saber cuáles faltan.

Usuario objetivo: estudiante que planifica entregas semanales.

## Funcionalidades

- Lista de tareas obtenida desde una API REST.
- Detalle de cada tarea, con prioridad y estado.
- Crear, editar el título y eliminar tareas, con confirmación antes de eliminar.
- Estados de la lista: carga, datos, vacío y error con botón Reintentar.
- Mensajes de error comprensibles (sin conexión, tiempo agotado, respuesta HTTP).
- Búsqueda por título y filtro "Solo pendientes".
- Configuración: nombre del usuario guardado en el dispositivo.

## Requisitos

- Flutter SDK (el proyecto se probó con Flutter estable 3.47.8).
- Android SDK y Android Studio.
- Un emulador o un teléfono Android con depuración USB.
- Conexión a internet para consultar la API.
- En Windows: activar el Modo de desarrollador (Configuración > Sistema > Para programadores), porque los plugins de Flutter necesitan enlaces simbólicos.

## Instalación

Clonar el repositorio, instalar las dependencias y ejecutar la app con un dispositivo conectado:

    git clone https://github.com/jutdavid/TaskFlow.git
    cd TaskFlow
    flutter pub get
    flutter run

Para ver los dispositivos disponibles: `flutter devices`.

## Dónde empezar a leer el código

- `lib/main.dart`: punto de entrada; crea el repositorio y el ViewModel.
- `lib/app/taskflow_app.dart`: rutas de la aplicación.
- `lib/features/tasks/`: todo lo relacionado con tareas.
- `lib/core/`: tema, errores, preferencias y configuración.
- `test/`: pruebas automáticas.

## Arquitectura

Se usa MVVM con Provider. El flujo de datos es:

    Vista -> ViewModel -> Repository -> TaskApiService -> API

Estructura de carpetas:

    lib/
      main.dart
      app/taskflow_app.dart
      core/
        app_theme.dart
        task_failure.dart
        user_preferences.dart
        settings_screen.dart
      features/tasks/
        domain/task.dart
        data/task_repository.dart
        data/remote_task_repository.dart
        data/local_task_repository.dart
        data/task_api_service.dart
        presentation/tasks_view_model.dart
        presentation/task_list_screen.dart
        presentation/task_detail_screen.dart
        presentation/task_form_screen.dart
        presentation/task_search_controls.dart
    test/

Responsabilidades:

- Modelo (`Task`): representa una tarea; no conoce widgets.
- Vista: pantallas que muestran datos y reciben toques.
- ViewModel (`TasksViewModel`): guarda el estado de la pantalla y ofrece acciones. Avisa a la vista con `notifyListeners()`.
- Repository: esconde de dónde vienen los datos. `RemoteTaskRepository` usa la API y `LocalTaskRepository` guarda datos en memoria como respaldo.
- Service (`TaskApiService`): único que conoce HTTP, URL y Dio.

Paquetes principales: `dio` (HTTP), `provider` (estado), `go_router` (rutas) y `shared_preferences` (preferencias).

Rutas: `/` lista, `/task/:id` detalle, `/new` formulario y `/settings` configuración.

## API y limitaciones

TaskFlow usa JSONPlaceholder, una API pública de práctica: https://jsonplaceholder.typicode.com

Operaciones usadas:

- `GET /todos?userId=2`: listar las tareas del usuario 2.
- `POST /todos`: crear una tarea.
- `PATCH /todos/:id`: actualizar el título.
- `DELETE /todos/:id`: eliminar una tarea.

Campos JSON que entrega la API: `userId`, `id`, `title` y `completed`. La clase `Task` tiene seis campos; la API no entrega `description` ni `priority`, así que la app muestra "Sin descripción (API)" y "Sin prioridad (API)" para las tareas del servidor.

Limitaciones conocidas:

- JSONPlaceholder simula las escrituras. Responde con éxito (HTTP 200 o 201) pero no guarda los cambios, por lo que al recargar la lista las tareas vuelven a su estado original.
- Al crear, la API siempre devuelve el id 201. El repositorio asigna un id propio si ese ya existe en la lista.
- Las tareas creadas en la app no existen en el servidor, por lo que no se les envía PATCH.
- Marcar una tarea como completada es un cambio local: se guarda solo en memoria y se pierde al reiniciar.
- La descripción y la prioridad de las tareas creadas solo viven en la app.
- La fecha límite del formulario es opcional y todavía no se guarda en la tarea.
- El nombre del usuario es una preferencia local, no una sesión autenticada. La API no exige autenticación, así que no se guardan contraseñas ni tokens.

## Estados de la lista de tareas

- Carga: indicador de progreso mientras la petición está pendiente.
- Éxito: una tarjeta por cada tarea recibida.
- Vacío: la API responde correctamente pero sin tareas; se muestra un mensaje y el botón Actualizar.
- Error: la petición falla; se muestra un mensaje y el botón Reintentar.

Una lista vacía es una respuesta válida; un error significa que no se sabe qué tareas hay.

Cómo provoqué cada estado: con `userId = 9999` la API devuelve una lista vacía, y apagando el WiFi y los datos se obtiene el error de conexión. Después restauré el valor `userId = 2`.

## Búsqueda, filtros y accesibilidad

- Buscar por título: compara el texto sin distinguir mayúsculas.
- Solo pendientes: oculta las tareas completadas y se combina con la búsqueda.
- Limpiar filtros: borra el texto y apaga el filtro.
- Sin resultados: se muestra "No hay resultados para estos filtros.".

El filtro solo cambia lo que se muestra: `visibleTasks` es una lista derivada y la lista original no se modifica.

Los botones de icono tienen `tooltip` y los iconos de estado tienen etiqueta para lectores de pantalla, de modo que el estado no depende solo del color.

## Manejo de errores

`TaskFailure` traduce los errores técnicos a mensajes para el usuario:

- Sin conexión: "Revisa tu conexión a internet."
- Tiempo agotado: "El servidor tardó demasiado en responder."
- Respuesta HTTP 4xx o 5xx: "La API no pudo atender la solicitud (HTTP 404)." o "El servidor tuvo un problema (HTTP 500)."
- Datos inesperados: "La API devolvió datos inesperados."

La traducción ocurre en `RemoteTaskRepository`. Mientras se crea, edita o elimina una tarea, la bandera `isSaving` deshabilita los botones para evitar envíos duplicados.

## Pruebas

Las pruebas no dependen de internet: usan `FakeTaskRepository`, un repositorio en memoria.

- `test/task_model_test.dart`: conversión de JSON a `Task`.
- `test/tasks_view_model_test.dart`: estado vacío, error y carga.
- `test/task_filter_test.dart`: búsqueda y filtro.
- `test/task_widgets_test.dart`: validación del formulario, estado vacío y error en la lista.

Para ejecutar el formato, el análisis y las pruebas:

    dart format lib test
    flutter analyze
    flutter test

## Capturas

Lista de tareas:

![Lista de tareas](docs/capturas/lista.png)

Detalle de una tarea:

![Detalle de tarea](docs/capturas/detalle.png)

Formulario de nueva tarea:

![Formulario](docs/capturas/formulario.png)

Manejo de errores:

![Error de conexión](docs/capturas/error.png)

Búsqueda y filtros:

![Filtros](docs/capturas/filtros.png)

Configuración:

![Configuración](docs/capturas/configuracion.png)
