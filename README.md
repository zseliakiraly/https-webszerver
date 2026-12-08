# https-webszerver

Nginx webszerver oktatáshoz, ami **HTTPS-en is kiszolgál**, beállítás nélkül:

- induláskor **önaláírt tanúsítványt** készít (ha nem adsz sajátot),
- a **HTTP-t (80)** átirányítja **HTTPS-re (443)**,
- a bemutató oldal kiírja a szerver adatait, a TLS verziót és a titkosítást.

Tananyag: [Szerverek és felhőszolgáltatások](https://szf.zseli.hu/kontenerek/docker)

## Indítás

```bash
docker run -d --name webszerver -p 80:80 -p 443:443 ghcr.io/zseliakiraly/https-webszerver
```

Böngészőben: `https://szerver.ip`

A böngésző figyelmeztet („A kapcsolat nem privát”), mert a tanúsítványt nem egy hitelesítésszolgáltató írta alá. **Speciális → Tovább az oldalra**. A kapcsolat ettől még titkosított.

## Beállítások

| Mit | Hogyan |
|---|---|
| Saját weboldal | `-v ~/html:/usr/share/nginx/html:ro` |
| Név a tanúsítványban (IP vagy domain) | `-e SERVER_NAME=1.2.3.4` |
| Saját tanúsítvány | `-v ~/cert:/etc/nginx/cert:ro` (benne `server.crt` és `server.key`) |
| Saját nginx beállítás | `-v ~/default.conf:/etc/nginx/conf.d/default.conf:ro` |

Példa saját weboldallal:

```bash
mkdir ~/html
echo '<h1>Szia!</h1>' > ~/html/index.html
docker run -d --name webszerver -p 80:80 -p 443:443 \
  -v ~/html:/usr/share/nginx/html:ro \
  ghcr.io/zseliakiraly/https-webszerver
```

A bemutató oldalon a `{{szerver_nev}}`, `{{szerver_cim}}`, `{{kliens_cim}}`, `{{protokoll}}`, `{{titkositas}}` és `{{ido}}` jelölők a szerver adataira cserélődnek, ezek a saját oldaladban is működnek.

## Fájlok

| Fájl | Mire jó |
|---|---|
| `Dockerfile` | Az image receptje: `nginx:alpine` + `openssl` |
| `default.conf` | Nginx beállítás: 80 → átirányítás, 443 SSL |
| `15-tanusitvany.sh` | Induláskor tanúsítványt készít, ha nincs |
| `html/index.html` | Bemutató oldal |

## Építés

A GitHub Actions minden `main`-re küldéskor, és hetente egyszer (nginx frissítések miatt) újraépíti, és feltölti a `ghcr.io/zseliakiraly/https-webszerver:latest` címre (amd64 és arm64).

Helyben:

```bash
docker build -t https-webszerver .
```
