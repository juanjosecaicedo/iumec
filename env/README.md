# Probar contra la API local

1. Copia `local.example.json` como `local.json` (Git lo ignora) y pon el `PUBLIC_API_KEY` del `.env` de Laravel.
2. Pon en `API_BASE_URL` la dirección según dónde corra la app, sin barra final:

| Dónde corre la app | `API_BASE_URL` |
|---|---|
| Teléfono Android por USB | `http://localhost:8000` y `adb reverse tcp:8000 tcp:80` |
| Emulador Android | `http://10.0.2.2` |
| Teléfono por wifi | `http://IP_DE_TU_PC` (misma red) |
| Escritorio o web en tu PC | `http://localhost` |

Si Laravel usa otro `APP_PORT`, cambia el puerto de la API.

3. Ejecuta `flutter run --dart-define-from-file=env/local.json`, o elige **iumec (API local)** en VS Code y pulsa F5.

Al cambiar `local.json`, detén la app y vuelve a ejecutarla: el *hot reload* no basta. Sin ese archivo, la app usa producción.

## En la API

- Aplica las migraciones: `docker compose exec laravel.test php artisan migrate`.
- Deja corriendo `docker compose exec laravel.test php artisan queue:work`: el código de acceso se envía por cola. También procesa los trabajos que ya estén pendientes.
- Con `MAIL_HOST=mailpit` y `MAIL_PORT=1025`, los correos se ven en http://localhost:8025.

## Cuidado

- Lo que se pasa con `dart-define` queda dentro de la app y se puede extraer. No pongas `WEB_PROXY_SECRET`.
- Las notificaciones push usan el proyecto de Firebase configurado. Con credenciales y datos de producción en la API local, podrías avisar a usuarios reales.
- HTTP sin cifrar solo está permitido en las compilaciones de depuración de Android.
