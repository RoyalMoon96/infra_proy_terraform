🚀 Guía Rápida de Deployment
Pre-requisitos ✅
Antes de empezar, asegúrate de tener:

 Terraform v1.13.4 instalado
 Azure CLI instalado y configurado
 Cuenta de Docker Hub con tus imágenes publicadas
 Token de Docker Hub generado
Paso 1: Preparar el Proyecto 📁
bash
# Crear la estructura de carpetas
mkdir -p terraform/modules/{app-service-plan,webapp,autoscale}

# Navegar al directorio
cd terraform
Copia todos los archivos que te proporcioné en su ubicación correspondiente según la estructura.

Paso 2: Verificar Azure CLI 🔐
bash
# Login en Azure (si no lo has hecho)
az login

# Verificar la suscripción activa
az account show

# (Opcional) Cambiar de suscripción si es necesario
az account set --subscription "NOMBRE_O_ID_DE_TU_SUSCRIPCION"
Paso 3: Configurar Docker Hub Token 🐳
Ve a Docker Hub → Account Settings → Security
Click en "New Access Token"
Dale un nombre (ej: "azure-terraform")
Copia el token generado
Paso 4: Crear terraform.tfvars 📝
Crea el archivo terraform.tfvars con este contenido:

hcl
# terraform.tfvars
project_name        = "proy-escalable"
environment         = "dev"
location            = "West US 3"
resource_group_name = "rg-proy-escalable-dev"

# Docker Hub credentials
docker_registry_username = "diegooa0"
docker_registry_password = "TU_TOKEN_DE_DOCKER_HUB_AQUI"  # ⚠️ Pega tu token aquí

# Imágenes Docker (ajusta si usas otros tags)
backend_image  = "diegooa0/backend:latest"
frontend_image = "diegooa0/frontend:latest"

# Autoscaling (sensible para pruebas)
autoscale_min_instances           = 1
autoscale_max_instances           = 3
autoscale_cpu_threshold_scale_out = 50
autoscale_cpu_threshold_scale_in  = 30
⚠️ IMPORTANTE: Reemplaza TU_TOKEN_DE_DOCKER_HUB_AQUI con tu token real.

Paso 5: Inicializar Terraform 🏗️
bash
# Inicializar Terraform (descarga providers)
terraform init

# Deberías ver: "Terraform has been successfully initialized!"
Paso 6: Validar Configuración ✅
bash
# Validar sintaxis
terraform validate

# Formatear archivos (opcional pero recomendado)
terraform fmt -recursive
Paso 7: Ver el Plan de Ejecución 👀
bash
# Ver qué se va a crear
terraform plan

# Deberías ver algo como:
# Plan: 6 to add, 0 to change, 0 to destroy
Revisa que todo se vea correcto. Deberías ver:

1 Resource Group
1 App Service Plan
2 Linux Web Apps (backend y frontend)
1 Monitor Autoscale Setting
Paso 8: Aplicar la Configuración 🚀
bash
# Aplicar los cambios
terraform apply

# Escribe 'yes' cuando te lo pida
Este proceso tomará 3-5 minutos. Verás el progreso en tiempo real.

Paso 9: Verificar el Deployment ✨
bash
# Ver los outputs
terraform output

# Deberías ver algo como:
# backend_url = "proy-escalable-backend.azurewebsites.net"
# frontend_url = "proy-escalable-frontend.azurewebsites.net"
Probar las URLs:
bash
# Probar backend
curl https://proy-escalable-backend.azurewebsites.net

# Probar frontend
open https://proy-escalable-frontend.azurewebsites.net
Paso 10: Verificar en Azure Portal 🌐
Ve a portal.azure.com
Busca el Resource Group: rg-proy-escalable-dev
Deberías ver todos los recursos creados
Ver Autoscaling:
Click en proy-escalable-asp (App Service Plan)
En el menú izquierdo: Scale out (App Service plan)
Verás las reglas de autoscaling configuradas
🧪 Paso 11: Probar el Autoscaling
Opción 1: Generar carga con Apache Bench
bash
# Instalar Apache Bench
# macOS:
brew install httpd

# Ubuntu/Debian:
sudo apt-get install apache2-utils

# Generar carga (10,000 peticiones, 100 concurrentes)
ab -n 10000 -c 100 https://proy-escalable-backend.azurewebsites.net/
Opción 2: Script de Node.js
Crea load-test.js:

javascript
const https = require('https');

console.log('🚀 Iniciando prueba de carga...');
console.log('⏱️  Duración: 5 minutos');

function makeRequest() {
  https.get('https://proy-escalable-backend.azurewebsites.net/api/movies', (res) => {
    res.on('data', () => {});
  }).on('error', (e) => {
    console.error('Error:', e.message);
  });
}

let requestCount = 0;
const interval = setInterval(() => {
  for(let i = 0; i < 100; i++) {
    makeRequest();
    requestCount++;
  }
  console.log(`📊 Peticiones enviadas: ${requestCount}`);
}, 1000);

setTimeout(() => {
  clearInterval(interval);
  console.log('✅ Prueba completada!');
  console.log(`📈 Total de peticiones: ${requestCount}`);
}, 300000);
Ejecuta:

bash
node load-test.js
Monitorear el Autoscaling:
bash
# Opción 1: En Azure Portal
# Ve a: App Service Plan → Scale out → Run history

# Opción 2: Desde CLI
az monitor metrics list \
  --resource /subscriptions/$(az account show --query id -o tsv)/resourceGroups/rg-proy-escalable-dev/providers/Microsoft.Web/serverfarms/proy-escalable-asp \
  --metric "CpuPercentage" \
  --interval PT1M
Deberías ver:

CPU subir gradualmente
Después de ~5 minutos con CPU > 50%, se agrega una instancia
Cuando baja la carga, después de ~5 minutos con CPU < 30%, se reduce
📊 Usando el Makefile (Opcional)
Si creaste el Makefile:

bash
# Ver todos los comandos disponibles
make help

# Comandos útiles:
make apply          # Aplicar cambios
make outputs        # Ver outputs
make urls           # Ver URLs de las apps
make logs-backend   # Ver logs en tiempo real
make restart-all    # Reiniciar ambas apps
make load-test      # Prueba de carga
🔄 Actualizar las Imágenes Docker
Cuando actualices tus imágenes en Docker Hub:

bash
# Opción 1: Reiniciar manualmente
az webapp restart --name proy-escalable-backend --resource-group rg-proy-escalable-dev
az webapp restart --name proy-escalable-frontend --resource-group rg-proy-escalable-dev

# Opción 2: Usar Makefile
make restart-all
O espera unos minutos, Azure detectará automáticamente la nueva imagen (gracias a DOCKER_ENABLE_CI=true).

📝 Ver Logs en Tiempo Real
bash
# Logs del backend
az webapp log tail --name proy-escalable-backend --resource-group rg-proy-escalable-dev

# Logs del frontend
az webapp log tail --name proy-escalable-frontend --resource-group rg-proy-escalable-dev
🔧 Modificar la Configuración
Si necesitas cambiar algo:

Edita el archivo correspondiente (variables.tf, terraform.tfvars, etc.)
Ejecuta:
bash
   terraform plan    # Ver qué va a cambiar
   terraform apply   # Aplicar los cambios
Ejemplos comunes:
Cambiar el threshold de CPU:

hcl
# En terraform.tfvars
autoscale_cpu_threshold_scale_out = 70  # Era 50
Cambiar número máximo de instancias:

hcl
# En terraform.tfvars
autoscale_max_instances = 5  # Era 3
Actualizar variable de entorno del backend:

hcl
# En variables.tf
variable "backend_env_vars" {
  default = {
    # ... otras vars ...
    JWT_EXPIRES_IN = "7d"  # Cambiar de 1d a 7d
  }
}
Luego:

bash
terraform apply
🗑️ Limpiar Todo (Destruir Infraestructura)
Cuando termines tus pruebas:

bash
# Ver qué se va a eliminar
terraform plan -destroy

# Destruir todos los recursos
terraform destroy

# Escribe 'yes' para confirmar
Esto eliminará:

Resource Group
App Service Plan
Ambas Web Apps
Configuración de Autoscaling
💰 Esto detendrá los costos de Azure

🆘 Troubleshooting Rápido
Error: "docker_registry_password is required"
bash
# Verifica que terraform.tfvars tenga el token
cat terraform.tfvars | grep docker_registry_password
Error: "Error creating Resource Group"
bash
# Verifica que estés logueado en Azure
az account show

# Si no, haz login
az login
Las WebApps no inician
bash
# Ver los logs
az webapp log tail --name proy-escalable-backend --resource-group rg-proy-escalable-dev

# Verificar que la imagen exista en Docker Hub
docker pull diegooa0/backend:latest
No se ve el autoscaling
bash
# Verifica que el App Service Plan sea S1 o superior
az appservice plan show --name proy-escalable-asp --resource-group rg-proy-escalable-dev --query sku

# Genera más carga, debe superar el 50% de CPU por 5 minutos
📞 Siguiente Paso
Una vez que todo esté funcionando:

✅ Verifica que ambas URLs funcionen
✅ Prueba el autoscaling con carga
✅ Monitorea en Azure Portal
✅ Ajusta los parámetros según tus necesidades
✅ Cuando termines, ejecuta terraform destroy para limpiar
🎉 ¡Listo!
Tu infraestructura con autoscaling está funcionando. Ahora puedes:

Integrar esto con tu pipeline de Azure DevOps
Agregar más configuraciones (SSL custom, domains, etc.)
Configurar alertas y monitoring avanzado
Escalar a producción con parámetros más robustos
