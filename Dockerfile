FROM nginx:1.31-alpine
COPY index.html style.css script.js /usr/share/nginx/html/
COPY assets/  /usr/share/nginx/html/assets/
