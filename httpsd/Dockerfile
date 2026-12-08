# httpsd: HTTPS-es Apache (httpd) webszerver oktatáshoz
# Induláskor önaláírt tanúsítványt készít (ha nincs saját),
# a HTTP-t (80) átirányítja HTTPS-re (443).
# Építés a repó gyökeréből: docker build -f httpsd/Dockerfile -t httpsd .
FROM httpd:alpine

LABEL org.opencontainers.image.title="httpsd" \
      org.opencontainers.image.description="HTTPS-es Apache webszerver oktatáshoz: önaláírt tanúsítvány induláskor, HTTP -> HTTPS átirányítás"

RUN apk add --no-cache openssl

# A gyári httpd.conf-ban bekapcsoljuk az SSL-hez, az átirányításhoz és az
# SSI-hez (bemutató oldal) kellő modulokat, és betöltjük a saját beállításunkat.
RUN sed -i \
      -e 's/^#\(LoadModule .*mod_ssl.so\)/\1/' \
      -e 's/^#\(LoadModule .*mod_socache_shmcb.so\)/\1/' \
      -e 's/^#\(LoadModule .*mod_rewrite.so\)/\1/' \
      -e 's/^#\(LoadModule .*mod_include.so\)/\1/' \
      /usr/local/apache2/conf/httpd.conf \
 && echo 'Include conf/extra/httpsd.conf' >> /usr/local/apache2/conf/httpd.conf

COPY httpsd/httpsd.conf /usr/local/apache2/conf/extra/httpsd.conf
COPY httpsd/html/ /usr/local/apache2/htdocs/
COPY kozos/tanusitvany.sh /usr/local/bin/tanusitvany.sh
RUN chmod +x /usr/local/bin/tanusitvany.sh

# A tanúsítvány neve (CN). Lehet a szerver IP-címe vagy domainneve is.
ENV SERVER_NAME=webszerver \
    CERT_DIR=/etc/ssl/webszerver

EXPOSE 80 443
ENTRYPOINT ["/usr/local/bin/tanusitvany.sh"]
CMD ["httpd-foreground"]
