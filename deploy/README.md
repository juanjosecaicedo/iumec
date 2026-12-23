# Compilación y despliegue (CI)

Cada push a `main` ejecuta `.github/workflows/release.yml`:

1. **Web (PWA)**: `flutter build web`, imagen Docker `ghcr.io/juanjosecaicedo/iumec-web` (etiquetas `latest`, `X.Y.Z-N` y `sha-…`) y aviso a Coolify para desplegarla.
2. **Android**: APK y AAB firmados (si están los secretos de firma).
3. **Release en GitHub** `vX.Y.Z+N` con el APK y un zip de la web. El APK se puede instalar directo en Android, sin tienda.

Las pruebas no corren en GitHub, para ahorrar minutos de Actions: corre `flutter analyze` y `flutter test` en tu equipo antes de fusionar a `main`.

También se puede lanzar a mano en GitHub → Actions → Release → *Run workflow*.

## 1. Secretos y variables en GitHub

GitHub → el repositorio → *Settings* → *Secrets and variables* → *Actions*.

**Secretos** (*Secrets*):

| Nombre | Qué es |
|---|---|
| `COOLIFY_WEBHOOK` | URL de despliegue del recurso en Coolify (paso 2.4). Sin ella, la imagen se publica pero no se despliega. |
| `COOLIFY_TOKEN` | Token de la API de Coolify con permiso de despliegue (paso 2.4). |
| `ANDROID_KEYSTORE_BASE64` | El keystore de subida en base64: `base64 -w0 upload-keystore.jks` (macOS: `base64 -i upload-keystore.jks`). Sin él, no se compila Android. |
| `ANDROID_KEYSTORE_PASSWORD` | Contraseña del keystore (`storePassword` de `android/key.properties`). |
| `ANDROID_KEY_ALIAS` | Alias de la llave (`keyAlias`). |
| `ANDROID_KEY_PASSWORD` | Contraseña de la llave (`keyPassword`). |

**Variables** (*Variables*, opcionales):

| Nombre | Qué es |
|---|---|
| `API_BASE_URL` | API a la que habla la app, sin barra final. Vacía: la de producción de `api_constants.dart`. |
| `PUBLIC_API_KEY` | Clave pública de la API. Vacía: la de `api_constants.dart`. |
| `FLUTTER_VERSION` | Versión exacta de Flutter (p. ej. `3.41.0`). Vacía: la última estable. |

No pongas aquí nada secreto que la app no deba llevar: lo que se pasa con `dart-define` queda dentro de la web y del APK.

## 2. Coolify

1. **Acceso a la imagen.** El repositorio es privado, así que la imagen en GHCR también. Elige una:
   - En el servidor de Coolify: `docker login ghcr.io -u juanjosecaicedo` con un *Personal access token (classic)* que solo tenga `read:packages`.
   - O hazla pública: GitHub → tu perfil → *Packages* → `iumec-web` → *Package settings* → *Change visibility*. La web ya es pública de todas formas.
2. **Nuevo recurso:** *+ New* → *Docker Image* → `ghcr.io/juanjosecaicedo/iumec-web:latest`.
3. **Configuración:** puerto expuesto `80`; dominio con `https://` (por ejemplo `https://app.iumec.31.97.100.33.sslip.io`); *Health check* en `/healthz`. Una PWA solo se puede instalar con HTTPS, y Coolify lo da con Let's Encrypt.
4. **Despliegue desde GitHub:** en el recurso, *Webhooks* → copia el *Deploy Webhook* en el secreto `COOLIFY_WEBHOOK`. En *Keys & Tokens* → *API tokens* crea un token con permiso de despliegue y guárdalo en `COOLIFY_TOKEN`.
5. Haz un push a `main` (o lanza el workflow a mano) y revisa en Actions que el paso *Desplegar en Coolify* termine en verde.

La API ya acepta peticiones de cualquier origen (CORS por defecto de Laravel), así que la web funciona sin cambios en el backend.

## 3. Instalar la app web

- **Android (Chrome):** abre el dominio → menú ⋮ → *Instalar app*.
- **iPhone/iPad (Safari):** abre el dominio → *Compartir* → *Agregar a inicio*. Las notificaciones push en iPhone solo funcionan con la app agregada al inicio (iOS 16.4 o superior) y después de aceptar el permiso.
- **Computador (Chrome/Edge):** ícono de instalar en la barra de direcciones.

La app instalada se actualiza sola: cada visita revisa si hay un despliegue nuevo y, sin conexión, abre lo último que cargó.

## Probar la imagen en local

```bash
flutter build web --release --no-web-resources-cdn
docker build -f deploy/web/Dockerfile -t iumec-web .
docker run --rm -p 8080:80 iumec-web   # http://localhost:8080
```
