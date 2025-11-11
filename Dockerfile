# -------- Etapa de Build --------
# Usa una imagen de node como base
FROM node:22-alpine AS builder
WORKDIR /app

# Copia los archivos package.json y package-lock.json (o yarn.lock)
COPY package*.json ./

# Instala las dependencias de desarrollo
RUN npm ci

# Copia el resto del código de la aplicación
COPY . .

# Construye la aplicación Next.js
RUN npm run build

# -------- Etapa de Producción --------
# Usa la misma imagen base pero con un nombre diferente para el runner
FROM node:22-alpine AS runner
WORKDIR /app

# Copia los archivos de la etapa de build a la etapa de producción
# Puedes optimizar esto copiando solo la carpeta .next
COPY --from=builder /app/.next ./.next

# Copia la carpeta node_modules (para producción)
COPY --from=builder /app/node_modules ./node_modules

# Copia el archivo package.json
COPY --from=builder /app/package.json ./package.json

# Expón el puerto 3000 (puerto predeterminado de Next.js)
EXPOSE 3000

# Define el comando para ejecutar la aplicación en modo de producción
CMD ["npm", "start"]
