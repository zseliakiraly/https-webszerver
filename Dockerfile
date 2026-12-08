# HTTPS-es webszerver oktatáshoz
# Nginx, ami induláskor önaláírt tanúsítványt készít (ha nincs saját),
# a HTTP-t (80) átirányítja HTTPS-re (443).
FROM nginx:alpine

LABEL org.opencontainers.image.title="https-webszerver" \
      org.opencontainers.image.description="Nginx webszerver oktatáshoz: induláskor önaláírt tanúsítványt készít, HTTP -> HTTPS átirányítással"

RUN apk add --no-cache openssl

COPY default.conf /etc/nginx/conf.d/default.conf
COPY 15-tanusitvany.sh /docker-entrypoint.d/15-tanusitvany.sh
COPY html/ /usr/share/nginx/html/

RUN chmod +x /docker-entrypoint.d/15-tanusitvany.sh

# A tanúsítvány neve (CN). Lehet a szerver IP-címe vagy domainneve is.
ENV SERVER_NAME=webszerver

EXPOSE 80 443
