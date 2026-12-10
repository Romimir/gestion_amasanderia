# Gestión Amasandería — Piloto Mobile-First

Aplicación móvil desarrollada en **Flutter** bajo arquitectura **MVVM + Offline-First** para gestionar pedidos, pagos y estados de entrega con sincronización multidispositivo en tiempo real.

> **Ruta Seleccionada (PDS3 - 2026-02):**  
> Este proyecto adopta la **Ruta 1: "Enterprise Readiness" (BaaS / Cloud)** utilizando **Supabase** (Auth, PostgreSQL y Realtime), base de datos local en **SQLite**, sincronización en segundo plano con **Workmanager**, notificaciones locales e **internacionalización (`ES / EN`)**.

---

## Arquitectura (MVVM + Offline-First)

La aplicación separa la interfaz (`Screens`), la lógica de estado (`ViewModels`) y la persistencia (`SQLite` + `Supabase`), permitiendo seguir operando sin conexión a internet y sincronizando automáticamente al recuperar señal.

```mermaid
flowchart LR
    UI[Screens / Widgets] <--> VM[ViewModels<br/>Order / Auth / Locale]
    VM <--> SQLite[(SQLite Local)]
    VM <--> Supa[Supabase Cloud<br/>Auth / DB / Realtime]
    Worker[Workmanager<br/>Background Sync] <--> SQLite
    Worker --> Supa
```

---

## Modelo de Datos (Cloud y Caché Local)

```mermaid
erDiagram
    AUTH_USERS ||--o{ PEDIDOS_CLOUD : "crea / edita"
    PEDIDOS_CLOUD ||--o{ PEDIDOS_SQLITE : "sincroniza"

    AUTH_USERS {
        uuid id PK
        string email
    }

    PEDIDOS_CLOUD {
        int8 id PK
        text cliente
        text telefono
        text descripcion
        numeric total
        text estadoPago
        text estadoEntrega
        timestamptz fechaEntrega
        text creadoPor
        text editadoPor
    }

    PEDIDOS_SQLITE {
        int id PK
        text cliente
        text descripcion
        real total
        text estadoPago
        text estadoEntrega
        text fechaEntrega
        text estadoSync
    }
```

---

## Matriz de Servicios y Operaciones BaaS

| Servicio | Operación | Uso en la App | Respaldo Offline |
| :--- | :--- | :--- | :--- |
| **Supabase Auth** | `signInWithPassword` / `signOut` | Login seguro y protección de rutas privadas. | Mantiene sesión persistida en el teléfono. |
| **PostgreSQL** | `SELECT` (`obtenerPedidos`) | Carga inicial y actualización de lista de pedidos. | Si no hay red o supera 8s, lee desde SQLite. |
| **PostgreSQL** | `INSERT` (`insertarPedido`) | Agenda nuevos pedidos en la nube. | Guarda con `estadoSync = pendiente_crear`. |
| **PostgreSQL** | `UPDATE` (`actualizarPedido`) | Edita datos o cambia estado de entrega/pago. | Guarda con `estadoSync = pendiente_actualizar`. |
| **PostgreSQL** | `DELETE` (`eliminarPedido`) | Elimina pedidos de la base de datos. | Registra el ID en `pedidos_eliminados`. |
| **Realtime** | Canal `public:pedidos` | Escucha cambios en vivo de otros dispositivos. | Se reconecta al reabrir la app (`resumed`). |

---

## Seguridad (Variables de Entorno y RLS)

* **Credenciales protegidas:** Las llaves `Supabase_URL` y `Supabase_Publishable_Key` se cargan desde un archivo `.env` ignorado en Git.
* **Row Level Security (RLS):** Solo usuarios autenticados pueden leer, crear, editar o eliminar registros en la tabla `pedidos`:

    ALTER TABLE public.pedidos ENABLE ROW LEVEL SECURITY;

    CREATE POLICY "Acceso usuarios autenticados"
    ON public.pedidos FOR ALL TO authenticated
    USING (true) WITH CHECK (true);

    ALTER PUBLICATION supabase_realtime ADD TABLE public.pedidos;

---

## Decisiones Técnicas Destacadas

* **Prevención de duplicados offline:** Para evitar que el `Timer` en primer plano y `Workmanager` suban el mismo pedido dos veces al volver el internet, se implementó una reserva transaccional en SQLite cambiando el estado a `subiendo` antes de enviar a Supabase.
* **Reconexión de WebSocket:** Al volver a abrir la app desde segundo plano (`AppLifecycleState.resumed`), se reinicia la suscripción Realtime para asegurar que las notificaciones lleguen tras el ahorro de batería de Android.
* **Internacionalización (`i18n`):** Textos desacoplados en `app_es.arb` y `app_en.arb` mediante `flutter_localizations` con cambio dinámico en pantalla.

---

## Cómo Ejecutar el Proyecto

1. **Clonar e instalar dependencias:**

        git clone https://github.com/Romimir/gestion_amasanderia
        cd gestion_amasanderia
        flutter pub get
        flutter gen-l10n

2. **Crear archivo `.env` en la raíz con tus credenciales de Supabase:**

        Supabase_URL = https://proyecto.supabase.com
        Supabase_Publishable_Key = LlavePublicaSupabase

3. **Ejecutar:**

        flutter run