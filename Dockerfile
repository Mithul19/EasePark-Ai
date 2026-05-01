# Stage 1: Build the React Application
FROM node:20-alpine AS frontend-builder
WORKDIR /app

# Copy package files and install dependencies
COPY package.json package-lock.json* ./
# Fallback to bun/npm install depending on what's available
RUN npm install

# Copy project files and build
COPY . .
RUN npm run build

# Stage 2: Serve the frontend using Nginx
FROM nginx:alpine AS production

# Copy frontend build
COPY --from=frontend-builder /app/dist /usr/share/nginx/html

# Copy custom nginx config if we had one, but default is fine for basic react SPA (with index.html fallback)
# Actually, let's create a small nginx config for React Router fallback
RUN echo 'server { \
    listen 80; \
    location / { \
        root /usr/share/nginx/html; \
        index index.html index.htm; \
        try_files $uri $uri/ /index.html; \
    } \
}' > /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
