@echo off
chcp 65001 > nul
:: 65001 - UTF-8

cd /d "%~dp0"
call service.bat status_zapret
call service.bat check_updates
call service.bat load_youtube_ws
call service.bat load_user_lists
echo:

set "BIN=%~dp0bin\"
set "LISTS=%~dp0lists\"
set "LUA=%~dp0lua\"
cd /d %BIN%

start "zapret: %~n0" /min "%BIN%winws2.exe" --wf-tcp-out=80,443,2053,2083,2087,2096,8443,8800,8080,8081,10012,30000,32000,40000 --wf-udp-out=443,19294-19344,50000-50100,10000-10100,8080,8081,10012,30000,32000,40000 %YoutubeWSOptions% ^

--lua-init=@"%LUA%blobs.lua" ^
--lua-init=@"%LUA%zapret-lib.lua" ^
--lua-init=@"%LUA%zapret-antidpi.lua" ^

--template=i ^
--ipset-exclude="%LISTS%ipset-exclude.txt" --ipset-exclude="%LISTS%ipset-exclude-user.txt" ^
--new ^

--template=h ^
--hostlist-exclude="%LISTS%list-exclude.txt" --hostlist-exclude="%LISTS%list-exclude-user.txt" ^
--import=i ^
--new ^

%YoutubeWSProfile% ^
--name="Domain Quic" ^
--filter-udp=443 ^
--hostlist="%LISTS%list-general.txt"         --hostlist="%LISTS%list-general-user.txt" ^
--import=h ^
--payload=quic_initial ^
--lua-desync=fake:blob=quic_google:repeats=11 ^
--new ^

--name="Discord Voice" ^
--filter-udp=19294-19344,50000-50100 ^
--filter-l7=discord,stun ^
--payload=discord_ip_discovery ^
--lua-desync=fake:blob=stun:repeats=3 ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=3 ^
--payload=stun ^
--lua-desync=fake:blob=ACTIVE_DISCORD:repeats=3 ^
--new ^

--name="Discord Media" ^
--filter-tcp=2053,2083,2087,2096,8443 ^
--hostlist-domains=discord.media ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_google:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=681:seqovl_pattern=tls_google ^
--new ^

--name="Youtube" ^
--filter-tcp=443 ^
--hostlist="%LISTS%list-google.txt" ^
--payload=tls_client_hello ^
--lua-desync=hostfakesplit:host=www.google.com:tcp_ts=-600000:ip_id=zero ^
--new ^

--name="GearUP" ^
--filter-tcp=80,443 ^
--hostlist-domains=gearupportal.com --hostlist-domains=guinfra.com --hostlist-domains=gearupbooster.com ^
--out-range=-n3 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:tcp_seq=-10000:repeats=6 ^
--lua-desync=multisplit:pos=sni ^
--new ^

--name="Domain TLS" ^
--filter-tcp=80,443 ^
--hostlist="%LISTS%list-general.txt"         --hostlist="%LISTS%list-general-user.txt" ^
--import=h ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun:tcp_ts=-600000:repeats=8 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=8 ^
--lua-desync=multisplit:pos=1:seqovl=661:seqovl_pattern=tls_sferum ^
--new ^

--name="GGST Park TCP" ^
--filter-tcp=8800 ^
--out-range=-n5 ^
--payload=tls_client_hello ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6 ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--payload=http_req ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6 ^
--payload=unknown ^
--lua-desync=fake:blob=stun2:tcp_ts=-600000:repeats=6:payload=all ^
--lua-desync=fake:blob=tls_sferum:tcp_ts=-600000:repeats=6:payload=all ^
--new ^

--name="Endfield TCP" ^
--filter-tcp=8080,8081,10012,30000,32000,40000 ^
--out-range=-n6 ^
--payload=all ^
--lua-desync=fake:blob=tls_sferum:ip_ttl=5:tcp_ts=-600000:repeats=8:payload=all ^
--new ^

--name="Endfield UDP" ^
--filter-udp=10000-10100,8080,8081,10012,30000,32000,40000 ^
--out-range=-n3 ^
--payload=all ^
--lua-desync=fake:blob=ACTIVE_GAME:repeats=12:payload=all
