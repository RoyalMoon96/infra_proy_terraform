#!/bin/bash

# Script para actualizar la configuración del frontend después del deploy
# Uso: ./update-frontend-config.sh

echo "🔍 Obteniendo URL del backend..."
BACKEND_URL=$(terraform output -raw backend_url)

if [ -z "$BACKEND_URL" ]; then
    echo "❌ Error: No se pudo obtener la URL del backend"
    echo "Asegúrate de haber ejecutado 'terraform apply' primero"
    exit 1
fi

echo "✅ Backend URL: https://$BACKEND_URL"

# Actualizar app settings del frontend
echo "🔄 Actualizando configuración del frontend..."
az webapp config appsettings set \
    --name proy-escalable-frontend \
    --resource-group rg-proy-escalable-dev \
    --settings BACKEND_URL="https://$BACKEND_URL"

echo "♻️  Reiniciando frontend..."
az webapp restart \
    --name proy-escalable-frontend \
    --resource-group rg-proy-escalable-dev

echo "✅ Frontend actualizado correctamente!"
echo "🌐 Frontend URL: https://$(terraform output -raw frontend_url)"
echo ""
echo "📝 Recuerda actualizar tu archivo frontend/config.js con:"
echo "const CONFIG = {"
echo "  BACKEND_URL: \"https://$BACKEND_URL\","
echo "  ENV: \"production\""
echo "};"