Terraform - Movie Rental App con Autoscaling
Infraestructura como código para desplegar aplicación de renta de películas en Azure con autoescaling.

📋 Requisitos Previos
Terraform v1.13.4 o superior
Azure CLI instalado y configurado
Cuenta de Docker Hub con imágenes publicadas
Suscripción activa de Azure
🏗️ Estructura del Proyecto
terraform/
├── main.tf                 # Configuración principal
├── variables.tf            # Definición de variables
├── outputs.tf              # Outputs del proyecto
├── providers.tf            # Configuración de providers
├── terraform.tfvars        # Valores de variables (NO subir a git)
├── .gitignore
└── modules/
    ├── app-service-plan/   # Módulo para App Service Plan
    ├── webapp/             # Módulo para Web Apps
    └── autoscale/          # Módulo para Autoscaling
🚀 Despliegue
1. Clonar e inicializar
bash
cd terraform
terraform init
2. Configurar credenciales de Docker Hub
Edita terraform.tfvars y agrega tu token de Docker Hub:

hcl
docker_registry_password = "TU_TOKEN_AQUI"
3. Revisar el plan de ejecución
bash
terraform plan
4. Aplicar la configuración
bash
terraform apply
Escribe yes cuando te lo solicite.

5. Obtener las URLs
bash
terraform output
📊 Características de Autoscaling
El autoscaling está configurado con valores muy sensibles para pruebas:

Instancias mínimas: 1
Instancias máximas: 3
Escala hacia arriba: Cuando CPU > 50%
Escala hacia abajo: Cuando CPU < 30%
Ventana de tiempo: 5 minutos
Cooldown: 5 minutos entre escalados
Métricas monitoreadas:
CPU Percentage: Principal métrica para escalar
HTTP Queue Length: Escala si hay más de 10 peticiones en cola
🧪 Probar el Autoscaling
Opción 1: Usar Apache Bench (ab)
bash
# Instalar Apache Bench (si no lo tienes)
# macOS: brew install httpd
# Ubuntu: sudo apt-get install apache2-utils

# Generar carga en el backend
ab -n 10000 -c 100 https://proy-escalable-backend.azurewebsites.net/
Opción 2: Usar wrk
bash
# Instalar wrk
# macOS: brew install wrk

# Generar carga sostenida por 2 minutos
wrk -t12 -c400 -d120s https://proy-escalable-backend.azurewebsites.net/
Opción 3: Generar carga desde Node.js
Crea un archivo load-test.js:

javascript
const https = require('https');

function makeRequest() {
  https.get('https://proy-escalable-backend.azurewebsites.net/api/movies', (res) => {
    // Consume response
    res.on('data', () => {});
  }).on('error', (e) => {
    console.error(e);
  });
}

// Hacer 100 peticiones cada segundo por 5 minutos
const interval = setInterval(() => {
  for(let i = 0; i < 100; i++) {
    makeRequest();
  }
}, 1000);

setTimeout(() => {
  clearInterval(interval);
  console.log('Prueba de carga finalizada');
}, 300000); // 5 minutos
Ejecuta: node load-test.js

📈 Monitorear el Autoscaling
En Azure Portal:
Ve a tu Resource Group: rg-proy-escalable-dev
Selecciona el App Service Plan: proy-escalable-asp
En el menú lateral: Scale out (App Service plan)
Verás el gráfico de instancias y reglas de autoscaling
Pestaña Run history muestra los eventos de escalado
Desde CLI:
bash
# Ver métricas de CPU
az monitor metrics list \
  --resource /subscriptions/YOUR_SUBSCRIPTION/resourceGroups/rg-proy-escalable-dev/providers/Microsoft.Web/serverfarms/proy-escalable-asp \
  --metric "CpuPercentage" \
  --start-time 2025-11-30T00:00:00Z \
  --interval PT1M

# Ver historial de autoscaling
az monitor autoscale show \
  --resource-group rg-proy-escalable-dev \
  --name proy-escalable-backend-autoscale
🔧 Actualizar las Imágenes Docker
Cuando actualices tus imágenes en Docker Hub:

bash
# Reiniciar las webapps para que tomen la nueva imagen
az webapp restart --name proy-escalable-backend --resource-group rg-proy-escalable-dev
az webapp restart --name proy-escalable-frontend --resource-group rg-proy-escalable-dev
O habilita CI/CD automático (ya está configurado con DOCKER_ENABLE_CI = "true").

🗑️ Destruir la Infraestructura
bash
terraform destroy
📝 Variables Importantes
Puedes ajustar estas variables en terraform.tfvars:

Variable	Descripción	Valor por defecto
project_name	Nombre base del proyecto	proy-escalable
autoscale_min_instances	Instancias mínimas	1
autoscale_max_instances	Instancias máximas	3
autoscale_cpu_threshold_scale_out	% CPU para escalar arriba	50
autoscale_cpu_threshold_scale_in	% CPU para escalar abajo	30
🔐 Seguridad
NUNCA subas terraform.tfvars a git (ya está en .gitignore)
Las credenciales de Docker Hub están marcadas como sensitive
Las variables de BD están en variables de entorno
HTTPS está habilitado por defecto
💡 Ajustes para Producción
Cuando pases a producción, ajusta estos valores:

hcl
autoscale_cpu_threshold_scale_out = 70  # Más conservador
autoscale_cpu_threshold_scale_in  = 40
autoscale_max_instances           = 10  # Más capacidad
🐛 Troubleshooting
Error: "docker_registry_password is required"
Asegúrate de tener el token en terraform.tfvars

Las webapps no inician
Verifica los logs:

bash
az webapp log tail --name proy-escalable-backend --resource-group rg-proy-escalable-dev
El autoscaling no funciona
Verifica que el SKU sea S1 o superior
Genera suficiente carga (>50% CPU por 5 minutos)
Revisa el historial en Azure Portal
📚 Recursos
Terraform Azure Provider
Azure App Service Autoscaling
Docker Hub
