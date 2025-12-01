Estructura Completa del Proyecto Terraform
📁 Árbol de Directorios
terraform/
│
├── providers.tf                    # Configuración de providers de Terraform
├── main.tf                         # Recursos principales y módulos
├── variables.tf                    # Definiciones de variables
├── outputs.tf                      # Outputs del proyecto
├── terraform.tfvars                # ⚠️ Valores de variables (NO SUBIR A GIT)
├── .gitignore                      # Archivos a ignorar en git
├── README.md                       # Documentación principal
├── Makefile                        # Comandos útiles automatizados
├── update-frontend-config.sh       # Script helper (opcional)
│
└── modules/                        # Directorio de módulos
    │
    ├── app-service-plan/           # Módulo: App Service Plan
    │   ├── main.tf                 # Recurso del App Service Plan
    │   ├── variables.tf            # Variables del módulo
    │   └── outputs.tf              # Outputs del módulo
    │
    ├── webapp/                     # Módulo: Web App (reutilizable)
    │   ├── main.tf                 # Recurso de Linux Web App
    │   ├── variables.tf            # Variables del módulo
    │   └── outputs.tf              # Outputs del módulo
    │
    └── autoscale/                  # Módulo: Autoscaling
        ├── main.tf                 # Configuración de autoscaling
        ├── variables.tf            # Variables del módulo
        └── outputs.tf              # Outputs del módulo
📄 Descripción de Archivos
Raíz del Proyecto
providers.tf
Define la versión de Terraform requerida (>= 1.13.4)
Configura el provider de Azure (azurerm ~> 4.54.0)
Configura las features del provider
main.tf
Resource Group: Crea el grupo de recursos principal
Módulo App Service Plan: Instancia el plan S1 para Linux
Módulo Backend WebApp: Configura la webapp del backend con Docker
Módulo Frontend WebApp: Configura la webapp del frontend con Docker
Módulo Autoscale: Configura el autoscaling para el App Service Plan
variables.tf
Define todas las variables del proyecto:

Configuración del proyecto (nombre, región, environment)
Credenciales de Docker Hub
Nombres de las imágenes Docker
Variables de entorno del backend
Configuración de autoscaling
Tags para recursos
outputs.tf
Expone información útil después del deployment:

URLs de backend y frontend
IDs de recursos
Nombres de recursos
Configuración de autoscaling
terraform.tfvars ⚠️ SENSIBLE
Contiene los valores reales de las variables:

Token de Docker Hub (sensible)
Nombres de proyecto
Configuración específica del ambiente
NUNCA subir este archivo a git
.gitignore
Previene que archivos sensibles se suban a git:

terraform.tfvars
Estados de Terraform (.tfstate)
Archivos temporales
Configuraciones locales
README.md
Documentación completa del proyecto:

Guía de uso paso a paso
Comandos para deployment
Instrucciones para probar autoscaling
Troubleshooting
Best practices
Makefile
Automatiza comandos comunes:

make init, make plan, make apply
make logs-backend, make logs-frontend
make restart-backend, make restart-frontend
make load-test, make monitor
Y más...
update-frontend-config.sh
Script helper para:

Obtener la URL del backend automáticamente
Actualizar las app settings del frontend
Reiniciar el frontend
🔧 Módulos
modules/app-service-plan/
Crea un App Service Plan de Linux optimizado para Docker.

Recursos creados:

azurerm_service_plan: Plan S1 (o el SKU especificado)
Variables importantes:

sku_name: Define el tier del plan (default: S1)
os_type: Fijo en "Linux"
Outputs:

id: ID del App Service Plan (usado por otros módulos)
name: Nombre del plan
kind: Tipo del plan
modules/webapp/
Módulo reutilizable para crear Web Apps con Docker.

Recursos creados:

azurerm_linux_web_app: Web App de Linux con container
Características:

Configuración de Docker Registry (Docker Hub)
Variables de entorno (app_settings)
CORS configurado
HTTPS obligatorio
Always On habilitado
CI/CD de Docker habilitado
Variables importantes:

docker_image: Imagen de Docker (ej: diegooa0/backend:latest)
docker_registry_username: Usuario de Docker Hub
docker_registry_password: Token de Docker Hub (sensible)
app_settings: Map de variables de entorno
Outputs:

id: ID de la Web App
name: Nombre de la Web App
default_hostname: URL completa de la webapp
outbound_ip_addresses: IPs de salida
modules/autoscale/
Configura autoscaling automático basado en métricas.

Recursos creados:

azurerm_monitor_autoscale_setting: Configuración de autoscaling
Reglas configuradas:

Scale Out por CPU: Aumenta instancias cuando CPU > threshold
Scale In por CPU: Reduce instancias cuando CPU < threshold
Scale Out por HTTP Queue: Aumenta si hay peticiones en cola
Variables importantes:

min_instances: Mínimo de instancias (default: 1)
max_instances: Máximo de instancias (default: 3)
cpu_threshold_scale_out: % CPU para escalar arriba (default: 50)
cpu_threshold_scale_in: % CPU para escalar abajo (default: 30)
Configuración de timing:

time_grain: PT1M (verifica cada minuto)
time_window: PT5M (ventana de 5 minutos)
cooldown: PT5M (5 minutos entre escalados)
Outputs:

id: ID de la configuración de autoscaling
name: Nombre de la configuración
🔄 Flujo de Deployment
1. terraform init
   └─> Descarga providers y módulos

2. terraform plan
   └─> Muestra qué se va a crear/modificar

3. terraform apply
   ├─> Crea Resource Group
   ├─> Crea App Service Plan
   ├─> Crea Backend WebApp
   │   └─> Configura Docker + Variables de entorno
   ├─> Crea Frontend WebApp
   │   └─> Configura Docker + Variables de entorno
   └─> Configura Autoscaling
       └─> Define reglas y thresholds

4. terraform output
   └─> Muestra URLs y recursos creados
🎯 Recursos Creados en Azure
Después de terraform apply, tendrás:

Resource Group: rg-proy-escalable-dev
App Service Plan: proy-escalable-asp (S1, Linux)
Backend Web App: proy-escalable-backend
Container: diegooa0/backend:latest
URL: https://proy-escalable-backend.azurewebsites.net
Frontend Web App: proy-escalable-frontend
Container: diegooa0/frontend:latest
URL: https://proy-escalable-frontend.azurewebsites.net
Autoscale Setting: proy-escalable-backend-autoscale
Min: 1 instancia
Max: 3 instancias
Reglas: CPU y HTTP Queue
🔐 Variables de Entorno Configuradas
Backend
PORT=4000
DB_HOST=proyectofdiegoorozco.mysql.database.azure.com
DB_USER=DiegoO3
DB_PASSWORD=Diego,93
DB_NAME=movie_rental_app
DB_PORT=3306
JWT_SECRET=MiSuperSecretoParaTokens123
JWT_EXPIRES_IN=1d
FRONTEND_URL=https://proy-escalable-frontend.azurewebsites.net
WEBSITES_ENABLE_APP_SERVICE_STORAGE=false
DOCKER_ENABLE_CI=true
Frontend
BACKEND_URL=https://proy-escalable-backend.azurewebsites.net
ENV=production
WEBSITES_ENABLE_APP_SERVICE_STORAGE=false
DOCKER_ENABLE_CI=true
📊 Cómo Funciona el Autoscaling
     CPU > 50%            CPU < 30%
         ↓                    ↓
    ┌─────────┐         ┌─────────┐
    │ Scale   │         │ Scale   │
    │   UP    │         │  DOWN   │
    └─────────┘         └─────────┘
         ↓                    ↓
   +1 instancia          -1 instancia
         ↓                    ↓
   Cooldown 5min         Cooldown 5min
Condiciones:

Monitorea cada 1 minuto
Ventana de decisión: 5 minutos
Actúa si el promedio en 5 min supera threshold
Espera 5 minutos antes de escalar nuevamente
🚨 Archivos que NUNCA debes subir a Git
terraform.tfvars          # Contiene credenciales
*.tfstate                 # Estado de Terraform (puede tener info sensible)
*.tfstate.backup          # Backup del estado
.terraform/               # Archivos descargados de providers
✅ Ya están en .gitignore
