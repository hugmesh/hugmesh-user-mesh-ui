# hugmesh-user-mesh-ui — builds the Mesh dashboard native-federation REMOTE
# (src → dist/user-mesh) and serves it via nginx with CORS so the
# hugmesh.net host can fetch its remoteEntry.json cross-origin.
# Intended to be deployed to the hugmesh-frontend namespace, fronted by the
# fe-gateway at /user-mesh (StripPrefix=1) once the host-side wiring lands.
# Casdoor ROLE_MESH-gated by the host's guard; the mesh-bff/user-bff re-check
# server-side.
# Angular CLI 22 requires Node >= 24.15.
# The build stage runs on the builder's own processor: what it makes (a jar or static
# files) is the same for every architecture. Only the final stage is per platform.
FROM --platform=$BUILDPLATFORM node:24-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm ci
COPY . .
RUN npm run build:user-mesh

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist/user-mesh/browser /usr/share/nginx/html
EXPOSE 80
