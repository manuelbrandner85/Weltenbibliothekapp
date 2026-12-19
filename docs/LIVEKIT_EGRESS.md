# LiveKit Egress: Aufnahme und Mitsenden (TikTok)

Stand 19.12.2026. Der App- und Worker-Code ist fertig, aber **auf dem VPS
läuft noch kein Egress-Dienst**. Solange `LIVEKIT_EGRESS_READY` nicht `true`
ist, zeigt die App im Regieraum nur den Hinweis „noch nicht eingerichtet“,
und der Worker lehnt `recording/start` und `stream/start` mit 503 ab. Diese
Schritte macht ein Mensch auf dem VPS; Claude fasst den VPS nicht an.

## Was der Code schon kann

| Teil | Wo | Was |
|---|---|---|
| Status | `GET /api/livekit/egress/status` | `{ ready }` aus `LIVEKIT_EGRESS_READY` |
| Aufnahme | `POST /api/livekit/recording/start` `{ token }` | nur Leitung oder Team, Raum aus dem LiveKit-Token, Layout „speaker“ |
| Stopp | `POST /api/livekit/recording/stop` `{ token, egressId }` | prüft, dass die Aufnahme zu diesem Raum gehört |
| Mitsenden | `POST /api/livekit/stream/start` `{ token, serverUrl, streamKey }` | nur `rtmp://`/`rtmps://`, keine privaten Adressen, Schlüssel wird nie zurückgegeben oder gespeichert |
| Momente | `POST /api/livekit/moment` `{ token, label }` | Tabelle `live_moments`, später Sprungmarken |
| Replay-Zeile | Webhook `egress_ended` | schreibt `live_recordings` (Titel aus dem Bühnenthema, Leitung, Teilnehmerzahl, Sprungmarken) |
| Replay-Liste | App, Live-Karte | erscheint erst, wenn es Zeilen in `live_recordings` gibt |

## 1. Datenbank

Migration `supabase/migrations/20261219_v196_live_recordings.sql` einspielen
(Supabase SQL-Editor oder `supabase db push`). Sie legt `live_recordings`
(alle Angemeldeten lesen, nur `service_role` schreibt) und `live_moments`
(nur `service_role`) an, beide mit RLS.

## 2. Speicher für die Videos (Cloudflare R2, kostenlos bis 10 GB)

1. Cloudflare-Dashboard → R2 → Bucket `wb-live-recordings` anlegen.
2. Öffentlichen Zugriff einschalten (r2.dev-Adresse oder eigene Domain) und
   die Adresse notieren, z. B. `https://pub-xxxx.r2.dev`.
3. R2 → „API-Token verwalten“ → Token mit *Objekt lesen und schreiben* nur
   für diesen Bucket. Access-Key und Secret notieren (nicht ins Git).

## 3. Redis und Egress auf dem VPS

Egress spricht über Redis mit dem LiveKit-Server. Neue Container mit Suffix
`-wb`, nichts Bestehendes ändern (siehe `LIVEKIT_SERVER_SETUP.md`).

In `/opt/livekit-wb/docker-compose.yaml` ergänzen:

```yaml
  redis-wb:
    image: redis:7-alpine
    restart: unless-stopped
    network_mode: host
    command: ["redis-server", "--bind", "127.0.0.1", "--port", "6380"]

  egress-wb:
    image: livekit/egress:latest
    restart: unless-stopped
    network_mode: host
    cap_add: [SYS_ADMIN]
    environment:
      EGRESS_CONFIG_FILE: /etc/egress.yaml
    volumes:
      - ./egress.yaml:/etc/egress.yaml:ro
```

`/opt/livekit-wb/egress.yaml` (Werte aus `credentials.txt`):

```yaml
api_key: <LIVEKIT_API_KEY>
api_secret: <LIVEKIT_API_SECRET>
ws_url: wss://livekit-wb.deine-domain.de
redis:
  address: 127.0.0.1:6380
health_port: 9091
log_level: info
```

In `/opt/livekit-wb/livekit.yaml` ergänzen:

```yaml
redis:
  address: 127.0.0.1:6380
webhook:
  api_key: <LIVEKIT_API_KEY>
  urls:
    - https://weltenbibliothek-api.brandy13062.workers.dev/api/livekit/webhook
```

Dann `cd /opt/livekit-wb && docker compose up -d redis-wb egress-wb livekit-wb`.
Prüfen: `curl -s localhost:9091` antwortet, `docker logs egress-wb` zeigt
„service ready“. Egress braucht etwa 2 CPU-Kerne und 2 GB RAM je Aufnahme.

## 4. Worker einstellen

```bash
cd workers
npx wrangler secret put LIVEKIT_EGRESS_S3_ENDPOINT   # https://<account-id>.r2.cloudflarestorage.com
npx wrangler secret put LIVEKIT_EGRESS_S3_BUCKET     # wb-live-recordings
npx wrangler secret put LIVEKIT_EGRESS_S3_ACCESS_KEY
npx wrangler secret put LIVEKIT_EGRESS_S3_SECRET
```

In `workers/wrangler.toml` unter `[vars]`:

```toml
LIVEKIT_RECORDINGS_PUBLIC_BASE = "https://pub-xxxx.r2.dev"
LIVEKIT_EGRESS_READY           = "true"
```

`npx wrangler deploy`. Ab jetzt zeigt der Regieraum „Aufnahme starten“ und
„Mitsenden starten“.

## 5. Prüfen

1. Live öffnen, als Leitung im Regieraum „Aufnahme starten“, eine Minute
   reden, „Moment merken“, „Aufnahme stoppen“.
2. Nach dem Webhook steht eine Zeile in `live_recordings`
   (`recording_url` = öffentliche R2-Adresse), die Live-Karte zeigt
   „Aufzeichnungen“.
3. Mitsenden: in TikTok LIVE Studio/Profi-Konto Server-Adresse und
   Stream-Schlüssel kopieren, im Regieraum eintragen. TikTok verlangt dafür
   ein freigeschaltetes Konto; ohne Freischaltung bleibt nur der Knopf
   „In TikTok live gehen“ (öffnet die TikTok-App).

## Ohne Egress

Alles andere im Live (Bühne, Talkshow, Veranstaltung, Tafel, Rundgang,
Faktencheck, KI-Hilfe, Untertitel, Mitschrift ins Archiv) läuft ohne Egress.
