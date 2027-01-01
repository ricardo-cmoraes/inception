
FROM alpine:3.20

RUN apk update && apk add --no-cache \
	php82 \
	php82-fpm \
	php82-mysqli \
	php82-phar \
	php82-iconv \
	php82-curl \
	php82-mbstring \
	php82-openssl \
	php82-xml \
	php82-zip \
	php82-json \
	php82-dom \
	php82-exif \
	php82-fileinfo \
	php82-ctype \
	php82-tokenizer \
	curl

RUN ln -sf /usr/bin/php82 /usr/bin/php

RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar
RUN	chmod +x wp-cli.phar
RUN	mv wp-cli.phar /usr/local/bin/wp

RUN sed -i 's/listen = 127.0.0.1:9000/listen = 9000/g' /etc/php82/php-fpm.d/www.conf

COPY tools/setup_wp.sh /usr/local/bin/setup_wp.sh
RUN chmod +x /usr/local/bin/setup_wp.sh

EXPOSE 9000

ENTRYPOINT ["/usr/local/bin/setup_wp.sh"]
CMD ["php-fpm82", "-F"]

