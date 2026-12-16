FROM alpine:3.20

RUN apk update && apk add --no-cache nginx

RUN mkdir -p /run/nginx

RUN mv /etc/nginx/http.d/default.conf /etc/nginx/http.d/default.conf.orig
COPY config/nginx.conf /etc/nginx/http.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
