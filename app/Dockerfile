FROM ghcr.io/cirruslabs/flutter:3.35.3 AS build
WORKDIR /app
COPY pubspec.yaml pubspec.lock ./
RUN flutter pub get
COPY . .
# O endereço da API é gravado no app na hora da compilação.
ARG API_URL=http://localhost:5011
RUN flutter build web --release --dart-define=API_URL=${API_URL}

FROM nginx:alpine
COPY --from=build /app/build/web /usr/share/nginx/html
EXPOSE 80
