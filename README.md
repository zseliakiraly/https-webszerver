# https-webszerver

Két webszerver image oktatáshoz, amelyek **HTTPS-en is kiszolgálnak**, beállítás nélkül:

| Image | Alap | Mintája |
|---|---|---|
| `ghcr.io/zseliakiraly/httpsd` | Apache (`httpd:alpine`) | `httpd` |
| `ghcr.io/zseliakiraly/nginxs` | Nginx (`nginx:alpine`) | `nginx` |

Mindkettő:

- induláskor **önaláírt tanúsítványt** készít (ha nem adsz sajátot),
- a **HTTP-t (80)** átirányítja **HTTPS-re (443)**,
- a bemutató oldalon kiírja a szerver adatait, a TLS verziót és a titkosítást.

Tananyag: [Szerverek és felhőszolgáltatások](https://szf.zseli.hu/kontenerek/docker)

## Indítás

```bash
docker run -d --name webszerver -p 80:80 -p 443:443 ghcr.io/zseliakiraly/httpsd
# vagy
docker run -d --name webszerver -p 80:80 -p 443:443 ghcr.io/zseliakiraly/nginxs
```

Böngészőben: `https://szerver.ip`

A böngésző figyelmeztet („A kapcsolat nem privát”), mert a tanúsítványt nem egy hitelesítésszolgáltató írta alá. **Speciális → Tovább az oldalra**. A kapcsolat ettől még titkosított.

## Beállítások

| Mit | httpsd | nginxs |
|---|---|---|
| Saját weboldal | `-v ~/html:/usr/local/apache2/htdocs:ro` | `-v ~/html:/usr/share/nginx/html:ro` |
| Név a tanúsítványban (IP vagy domain) | `-e SERVER_NAME=1.2.3.4` | `-e SERVER_NAME=1.2.3.4` |
| Saját tanúsítvány (`server.crt`, `server.key`) | `-v ~/cert:/etc/ssl/webszerver:ro` | `-v ~/cert:/etc/ssl/webszerver:ro` |
| Saját beállítás | `-v ~/httpsd.conf:/usr/local/apache2/conf/extra/httpsd.conf:ro` | `-v ~/default.conf:/etc/nginx/conf.d/default.conf:ro` |

A tanúsítvány a konténerben marad: újraindításkor (`docker restart`) ugyanaz, új konténernél új készül.

## Fájlok

| Fájl | Mire jó |
|---|---|
| `kozos/tanusitvany.sh` | Induláskor tanúsítványt készít `openssl`-lel, ha nincs |
| `httpsd/Dockerfile` | Apache image: a gyári `httpd.conf`-ban bekapcsolja a `mod_ssl`, `mod_socache_shmcb`, `mod_rewrite`, `mod_include` modult |
| `httpsd/httpsd.conf` | 80 → átirányítás, 443 SSL virtuális hoszt |
| `nginxs/Dockerfile` | Nginx image |
| `nginxs/default.conf` | 80 → átirányítás, 443 SSL szerver |
| `*/html/index.html` | Bemutató oldal |

## Építés

A GitHub Actions minden `main`-re küldéskor, és hetente egyszer (az alap image-ek frissítései miatt) újraépíti mindkettőt amd64-re és arm64-re, és feltölti a ghcr.io-ra.

Helyben, a repó gyökeréből:

```bash
docker build -f httpsd/Dockerfile -t httpsd .
docker build -f nginxs/Dockerfile -t nginxs .
```
