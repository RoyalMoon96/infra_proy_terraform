.PHONY: help init plan apply destroy logs-backend logs-frontend restart-backend restart-frontend monitor clean

help: ## Muestra esta ayuda
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | sort | awk 'BEGIN {FS = ":.*?## "}; {printf "\033[36m%-20s\033[0m %s\n", $$1, $$2}'

init: ## Inicializa Terraform
	terraform init

plan: ## Muestra el plan de ejecución
	terraform plan

apply: ## Aplica la configuración
	terraform apply

deploy: apply ## Alias para apply
	@echo "✅ Deployment completado!"

destroy: ## Destruye toda la infraestructura
	terraform destroy

logs-backend: ## Ver logs del backend en tiempo real
	az webapp log tail --name proy-escalable-backend --resource-group rg-proy-escalable-dev

logs-frontend: ## Ver logs del frontend en tiempo real
	az webapp log tail --name proy-escalable-frontend --resource-group rg-proy-escalable-dev

restart-backend: ## Reinicia el backend
	az webapp restart --name proy-escalable-backend --resource-group rg-proy-escalable-dev
	@echo "✅ Backend reiniciado"

restart-frontend: ## Reinicia el frontend
	az webapp restart --name proy-escalable-frontend --resource-group rg-proy-escalable-dev
	@echo "✅ Frontend reiniciado"

restart-all: restart-backend restart-frontend ## Reinicia ambas webapps
	@echo "✅ Todas las aplicaciones reiniciadas"

monitor: ## Abre Azure Monitor para el App Service Plan
	@echo "🔗 Abriendo Azure Portal..."
	@echo "https://portal.azure.com/#@/resource/subscriptions/YOUR_SUBSCRIPTION_ID/resourceGroups/rg-proy-escalable-dev/providers/Microsoft.Web/serverfarms/proy-escalable-asp/scaleOut"

outputs: ## Muestra los outputs de Terraform
	terraform output

urls: ## Muestra las URLs de las aplicaciones
	@echo "🌐 URLs de las aplicaciones:"
	@echo "Frontend: https://$(shell terraform output -raw frontend_url)"
	@echo "Backend:  https://$(shell terraform output -raw backend_url)"

load-test: ## Ejecuta prueba de carga básica (requiere apache-bench)
	@echo "🚀 Iniciando prueba de carga..."
	@BACKEND_URL=$$(terraform output -raw backend_url); \
	ab -n 5000 -c 100 https://$$BACKEND_URL/

validate: ## Valida la sintaxis de Terraform
	terraform validate

format: ## Formatea los archivos .tf
	terraform fmt -recursive

clean: ## Limpia archivos temporales
	rm -rf .terraform/
	rm -f .terraform.lock.hcl
	rm -f terraform.tfstate.backup
	@echo "✅ Archivos temporales eliminados"

status: ## Muestra el estado de las webapps
	@echo "📊 Estado de las aplicaciones:"
	@az webapp show --name proy-escalable-backend --resource-group rg-proy-escalable-dev --query "state" -o tsv | xargs echo "Backend: "
	@az webapp show --name proy-escalable-frontend --resource-group rg-proy-escalable-dev --query "state" -o tsv | xargs echo "Frontend:"

ssh-backend: ## Conecta por SSH al backend
	az webapp ssh --name proy-escalable-backend --resource-group rg-proy-escalable-dev

ssh-frontend: ## Conecta por SSH al frontend
	az webapp ssh --name proy-escalable-frontend --resource-group rg-proy-escalable-dev