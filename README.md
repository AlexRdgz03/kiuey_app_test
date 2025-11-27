# ORDENES DE PROUCCION API --- README

API para la gestión de órdenes de producción, tareas y reportes.\
Incluye autorización por roles (Pundit), paginación, búsquedas
avanzadas, correo en background (Sidekiq) y servicios adicionales para
órdenes urgentes.

## Requisitos

Asegúrate de tener instalado:

-   Ruby \>= 3.3
-   Rails \>= 7.2
-   Redis (necesario para Sidekiq)
-   Bundler
-   PostgreSQL o MySQL (según tu DB)
-   Node + Yarn (si tu proyecto usa assets)

## Instalación


Instalar las gemas:

``` bash
bundle install
```

Crear y migrar la base de datos:

``` bash
rails db:create db:migrate
```

Correr Seed para crear usuario y ProductionOrder de pruebas
``` bash
rails db:seed
```


##  Ejecutar el servidor Rails

``` bash
rails s
```

La API estará disponible en:

    http://localhost:3000

## Ejecutar Sidekiq (background jobs)

### 1. Iniciar Redis

**MacOS (Homebrew):**

``` bash
brew services start redis
```

**Linux:**

``` bash
sudo systemctl start redis
```

### 2. Iniciar Sidekiq

``` bash
bundle exec sidekiq
```

## Reporte de órdenes urgentes (correo automático)

El job:

``` ruby
UrgentOrdersReportJob.perform_later
```

envía un reporte por correo a cada **responsable**, que incluye:

-   Órdenes urgentes
-   Cuyo deadline está dentro de los próximos **7 días**

Para probarlo manualmente:

``` bash
rails c
```

``` ruby
UrgentOrdersReportJob.perform_later
```

## Rutas de prueba para ransack
    http://localhost:3000/?q[type_eq]=UrgentOrder
    http://localhost:3000/?q[status_eq]=pending
    http://localhost:3000/?q[tasks_description_cont]=Corte

