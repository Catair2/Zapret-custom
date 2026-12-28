TG WS Proxy (Flowseal/tg-ws-proxy) --onedir build for Zapret service.bat menu item 4.
Source: https://github.com/Flowseal/tg-ws-proxy (MIT, see LICENSE)
Built with PyInstaller --onedir --noconsole: Python and dependencies live in _internal\.
Unlike --onefile builds, it does NOT unpack anything into %TEMP% and starts a single process.

Files:
- tg-ws-proxy.exe   : standalone bridge entry point (no Python needed on target PC)
- _internal\       : bundled Python runtime and libraries (do not delete)
- local-config.json : configuration read by tg-ws-proxy.exe next to itself

Config fields (local-config.json):
  host / port : local listen address for Telegram MTProto proxy (default 127.0.0.1:1443)
  secret      : 32 hex MTProto secret (in Telegram use dd<secret>)
  dc_ip       : DCs routed directly via Telegram WS on 149.154.167.220 (keep only 4:149.154.167.220)
  no_cfproxy  : false = enable Cloudflare fallback for other DCs (needed for stickers/voice/media)
  no_secure   : true = Cloudflare fallback over port 80 (works when CF TLS/443 is blocked by DPI)
  no_h2       : true = disable HTTP/2 media multiplexing (used only with TLS)
  pool_size   : idle WebSocket pool size for direct DCs

After editing local-config.json restart via bypass/service.bat -> 4 -> Disable -> Enable.
Logs (tg-ws-proxy.log, stdout.log) are written next to the exe and ignored by git.

Telegram Desktop setup: Settings -> Advanced -> Connection type -> Proxy -> MTProto
  Server: 127.0.0.1, Port: 1443, Secret: dd<secret from local-config.json>
