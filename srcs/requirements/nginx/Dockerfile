FROM alpine:3.20

RUN apk update && apk add --no-cache nginx openssl

RUN mkdir -p /run/nginx /etc/nginx/ssl
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/inception.key \
    -out /etc/nginx/ssl/inception.crt \
    -subj "/C=BR/ST=SP/L=SaoPaulo/O=42/OU=42SP/CN=rida-cos.42.fr"

RUN mv /etc/nginx/http.d/default.conf /etc/nginx/http.d/default.conf.orig
COPY config/nginx.conf /etc/nginx/http.d/default.conf

EXPOSE 443

CMD ["nginx", "-g", "daemon off;"]
