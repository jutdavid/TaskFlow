# Presentación escrita de TaskFlow

## 1. Proyecto

- Repositorio: https://github.com/jutdavid/TaskFlow
- APK: https://github.com/jutdavid/TaskFlow/releases (archivo `app-release.apk`)
- Problema que resuelve: una persona tiene actividades académicas dispersas y necesita saber cuáles siguen pendientes. TaskFlow reúne las tareas en una lista, permite abrir su detalle, crear, editar y eliminar tareas, y buscar o filtrar por estado.
- Usuario objetivo: estudiante que planifica entregas semanales.
- Historial: el repositorio muestra al menos 16 commits del curso.

## 2. Resultado de la aplicación

![Listado remoto de tareas](capturas/01-lista.png)

Lista de tareas obtenida de la API con el icono de estado, el título y la prioridad. Tocar una tarjeta abre su detalle.

![Detalle de una tarea](capturas/02-detalle.png)

Detalle de la tarea elegida, con descripción, prioridad, estado y acciones para marcarla, editar su título o eliminarla con confirmación.

![Formulario y validación](capturas/03-formulario.png)

Formulario de nueva tarea. Valida que el título exista y tenga al menos 3 caracteres antes de enviar, y deshabilita Guardar mientras espera la respuesta.

![Error recuperable y Reintentar](capturas/04-error.png)

Error de conexión explicado con un mensaje comprensible. El botón Reintentar repite la consulta sin reiniciar la aplicación.

## 3. Cómo funciona

- Arquitectura: View -> ViewModel -> Repository -> TaskApiService -> API. Las pantallas solo dibujan y llaman al ViewModel; el ViewModel guarda el estado y avisa con Provider; el Repository oculta el origen de los datos; el Service es el único que conoce HTTP.
- API y endpoints utilizados: JSONPlaceholder (https://jsonplaceholder.typicode.com). `GET /todos?userId=2` para listar, `POST /todos` para crear, `PATCH /todos/:id` para editar el título y `DELETE /todos/:id` para eliminar.
- Flujo comprobado: listar las tareas, abrir el detalle, crear, editar y eliminar una tarea, provocar un error sin internet y recuperarlo con Reintentar, buscar por título, filtrar por pendientes y guardar el nombre del usuario.
- Pruebas: `flutter analyze` termina sin problemas y `flutter test` pasa todas las pruebas. Las pruebas usan un repositorio falso en memoria, por lo que no dependen de internet.
- Limitación conocida: JSONPlaceholder simula las escrituras. Responde con éxito pero no guarda los cambios, por lo que al recargar la lista las tareas vuelven a su estado original. La API no entrega descripción ni prioridad, y esos datos de las tareas creadas viven solo en la aplicación.
