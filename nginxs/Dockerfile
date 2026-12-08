# nginxs: HTTPS-es Nginx webszerver oktatáshoz
# Induláskor önaláírt tanúsítványt készít (ha nincs saját),
# a HTTP-t (80) átirányítja HTTPS-re (443).
# Építés a repó gyökeréből: docker build -f nginxs/Dockerfile -t nginxs .
FROM nginx:alpine

LABEL org.opencontainers.image.title="nginxs" \
      org.opencontainers.image.description="HTTPS-es Nginx webszerver oktatáshoz: önaláírt tanúsítvány induláskor, HTTP -> HTTPS átirányítás"

RUN apk add --no-cache openssl

COPY nginxs/default.conf /etc/nginx/conf.d/default.conf
COPY nginxs/html/ /usr/share/nginx/html/
# Az nginx image a /docker-entrypoint.d/ szkriptjeit indulás előtt lefuttatja
COPY kozos/tanusitvany.sh /docker-entrypoint.d/15-tanusitvany.sh
RUN chmod +x /docker-entrypoint.d/15-tanusitvany.sh

# A tanúsítvány neve (CN). Lehet a szerver IP-címe vagy domainneve is.
ENV SERVER_NAME=webszerver \
    CERT_DIR=/etc/ssl/webszerver

EXPOSE 80 443
