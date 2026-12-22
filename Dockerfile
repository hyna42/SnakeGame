FROM nginx:1.31-alpine

# Version injectée au build : docker build --build-arg VERSION=1.1.23 .
ARG VERSION=dev

COPY index.html style.css script.js /usr/share/nginx/html/
COPY assets/ /usr/share/nginx/html/assets/

# Remplace le marqueur __VERSION__ du HTML par la vraie version
RUN sed -i "s/__VERSION__/${VERSION}/g" /usr/share/nginx/html/index.html
