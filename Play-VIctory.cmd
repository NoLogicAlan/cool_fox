@echo off
setlocal EnableExtensions DisableDelayedExpansion
if not "%~1"=="" if /i not "%~1"=="pareto-residency" (
  echo Usage: Play-VIctory.cmd pareto-residency 1>&2
  exit /b 2
)
rem The title's folder: VICTORY_GAME_DIR, else game_dir in victory.toml.
set "_cfg_game_dir="
if not defined VICTORY_GAME_DIR if exist "%~dp0victory.toml" (
  for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%~dp0victory.toml") do (
    for /f "tokens=1" %%K in ("%%A") do if /i "%%K"=="game_dir" (
      for /f "tokens=* delims= " %%V in ("%%B") do set "_cfg_game_dir=%%~V"
    )
  )
)
if defined _cfg_game_dir set "VICTORY_GAME_DIR=%_cfg_game_dir:'=%"
if not defined VICTORY_GAME_DIR (
  echo Set VICTORY_GAME_DIR or game_dir in victory.toml to the folder containing your title executable. 1>&2
  exit /b 2
)
if not exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" (
  echo game_scarlett_master.exe not found in VICTORY_GAME_DIR: "%VICTORY_GAME_DIR%" 1>&2
  exit /b 2
)
set "runner=%~dp0target\release\victory.exe"
if not exist "%runner%" set "runner=%~dp0victory-3d-rtx-pareto-residency.exe"
if not exist "%runner%" (
  echo Extract the Windows release or run cargo build --release --locked -p victory. 1>&2
  exit /b 2
)
rem Resolution & Upscaler (1280x720 is a valid title mode; with 0.667 render scale cuts fillrate by >60% on 8GB cards; upscaler 6 avoids FFX latency)
if not defined VICTORY_OUTPUT set "VICTORY_OUTPUT=1280x720"
if not defined VICTORY_RENDER_SCALE set "VICTORY_RENDER_SCALE=0.667"
if not defined VICTORY_UPSCALER set "VICTORY_UPSCALER=6"
rem Hair strands, simulation passes & accessories rendering
if not defined VICTORY_HAIR set "VICTORY_HAIR=1"
rem Ambient lighting & volumetric air/fog march ceiling (prevents purple veil & window blowout; shade=0 eliminates horizontal face bands)
rem AMBIENT_MOST=2.0 reduces max probe cap to cut GPU work and tamp overly bright sky-leaked probes
rem AMBIENT_AIR=0.3 and AMBIENT_MARCH=0.3 eliminate blinding white fog blowout in daylight transitions
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=1"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0.3"
if not defined VICTORY_AMBIENT_MARCH set "VICTORY_AMBIENT_MARCH=0.3"
if not defined VICTORY_AMBIENT_SHADE set "VICTORY_AMBIENT_SHADE=0.0,0.0"
if not defined VICTORY_AMBIENT_SETTLE set "VICTORY_AMBIENT_SETTLE=100,1.5"
if not defined VICTORY_AMBIENT_MOST set "VICTORY_AMBIENT_MOST=2.0"
rem AMBIENT_FLOOR=0.42 fills bounce-lit interior rooms (e.g. prologue prison cell & hallways)
if not defined VICTORY_AMBIENT_FLOOR set "VICTORY_AMBIENT_FLOOR=0.42"
rem World geometry & room wall rendering (leave default: full scissors overwrites interior room walls with outdoor sky)
rem set "VICTORY_SCISSOR_TEST=full"
if not defined VICTORY_CACHE_DIR set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\cache-pareto"
rem DirectStorage streaming & staging (accelerates geometry/wall streaming to eliminate missing cutscene walls)
rem 768 MB staging buffer (was 512) prevents frame-22-style texture stripe corruption under heavy streaming load
if not defined VICTORY_DSTORAGE_STAGING_MB set "VICTORY_DSTORAGE_STAGING_MB=768"
if not defined VICTORY_DSTORAGE_WORKERS set "VICTORY_DSTORAGE_WORKERS=6"
rem Memory trimming & VRAM management (prevents 99% RAM stall & NVMe pagefile thrashing)
rem 4096 MB texture budget (was 3584) gives more headroom before eviction on the RTX 4060 8GB
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=1"
if not defined VICTORY_TEXTURE_KEEP set "VICTORY_TEXTURE_KEEP=2"
if not defined VICTORY_TEXTURE_SWEEP set "VICTORY_TEXTURE_SWEEP=part"
if not defined VICTORY_TEXTURE_BUDGET_MB set "VICTORY_TEXTURE_BUDGET_MB=4096"
if not defined VICTORY_TEXTURE_STAGE_MB set "VICTORY_TEXTURE_STAGE_MB=256"
rem RECHECK_SOON=0 rechecks dynamic texture updates every 4 frames instead of every frame, cutting staging churn
if not defined VICTORY_RECHECK_SOON set "VICTORY_RECHECK_SOON=0"
if not defined VICTORY_STAGING_IDLE_MS set "VICTORY_STAGING_IDLE_MS=2000"
if not defined VICTORY_WINDOW_IDLE_MS set "VICTORY_WINDOW_IDLE_MS=2000"
if not defined VICTORY_LIST_IDLE_TRIM_S set "VICTORY_LIST_IDLE_TRIM_S=10"
if not defined VICTORY_READ_KEEP_MB set "VICTORY_READ_KEEP_MB=256"
if not defined VICTORY_SCRATCH_SPARE_MB set "VICTORY_SCRATCH_SPARE_MB=128"
if not defined VICTORY_SEND_SPARE_MB set "VICTORY_SEND_SPARE_MB=128"
rem CPU multi-threaded list translation (tuned for i5-13400F: 6 P-cores + 4 E-cores)
if not defined VICTORY_THIN set "VICTORY_THIN=1"
if not defined VICTORY_THIN_THREADS set "VICTORY_THIN_THREADS=6"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=8"
if not defined VICTORY_ASYNC_SUBMIT set "VICTORY_ASYNC_SUBMIT=1"
rem FAST_CORES=2: keeps submit/landing on fast P-cores, allowing helpers to run on E-cores without core contention
if not defined VICTORY_FAST_CORES set "VICTORY_FAST_CORES=2"
if not defined VICTORY_D3D12_BACKGROUND set "VICTORY_D3D12_BACKGROUND=0"
if not defined VICTORY_TITLE_PRIORITIES set "VICTORY_TITLE_PRIORITIES=0"
rem GPU buffer acceleration & pipelined relay (stage 2 ensures readbacks land before present to render all room walls)
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=512"
if not defined VICTORY_CARD_STEPS set "VICTORY_CARD_STEPS=2"
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=1"
if not defined VICTORY_RELAY set "VICTORY_RELAY=2"
if not defined VICTORY_LATE_WAIT set "VICTORY_LATE_WAIT=2"
if not defined VICTORY_WIDE_BACK set "VICTORY_WIDE_BACK=1"
if not defined VICTORY_CARD_REHASH_RUNS set "VICTORY_CARD_REHASH_RUNS=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_MAP_THREADS set "VICTORY_MAP_THREADS=1"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=1"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_TEXTURE_GUARD set "VICTORY_TEXTURE_GUARD=0"
rem Walls trace (logs exact scissor rectangles and culling dispatches if room walls are culled)
if not defined VICTORY_WALLS_TRACE set "VICTORY_WALLS_TRACE=1"
rem Chromatic aberration fringe suppression (red/green left-edge fringing visible in Lucia outdoor close-ups)
if not defined VICTORY_CHROMATIC set "VICTORY_CHROMATIC=0"
rem Renderer ports 6 & 7 (write-guard lock sharing, journal split) save 2-5 ms per frame
if not defined VICTORY_PORT_GUARD set "VICTORY_PORT_GUARD=1"
if not defined VICTORY_PORT_JOURNAL set "VICTORY_PORT_JOURNAL=1"
if not defined VICTORY_PORT_CONSTANTS set "VICTORY_PORT_CONSTANTS=0"
if not defined VICTORY_PORT_CBV set "VICTORY_PORT_CBV=0"
if not defined VICTORY_LIBRARY_STORE_LATER set "VICTORY_LIBRARY_STORE_LATER=1"
if not defined VICTORY_PIPELINE_WAIT_MS set "VICTORY_PIPELINE_WAIT_MS=0"
if not defined VICTORY_PIPELINE_WORKERS set "VICTORY_PIPELINE_WORKERS=4"
if not defined VICTORY_SCREEN_WAIT_MS set "VICTORY_SCREEN_WAIT_MS=0"
if not defined VICTORY_PIPELINE_BOOK set "VICTORY_PIPELINE_BOOK=1"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"
rem The title ends itself (a write to 0 at +0x23cf683) when its main loop has
rem not ticked for 30 s, as while its first frames wait for their compute
rem pipelines: while bit 0 of title+0x71b6330 is set its watchdog starts over.
if not defined VICTORY_POKE set "VICTORY_POKE=b99f876b74d4a77f@71b6330:1"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=warn"
rem Series X, not S: on an 8 GB card series-s drops the head/skin meshes (faces
rem render as eyes and teeth only); series-x renders them. Verified 2026-11-26.
rem Every session logs to logs\session-<date>-<time>.log beside this launcher
rem (the newest 20 are kept), so a run can be looked at after the window is
rem closed. Set VICTORY_LOG_FILE yourself to log elsewhere.
if not defined VICTORY_LOG_FILE (
  if not exist "%~dp0logs" mkdir "%~dp0logs"
  for /f %%t in ('powershell -NoProfile -Command "Get-Date -Format yyyyMMdd-HHmmss"') do set "VICTORY_LOG_FILE=%~dp0logs\session-%%t.log"
  powershell -NoProfile -Command "Get-ChildItem -LiteralPath '%~dp0logs' -Filter 'session-*.log' | Sort-Object LastWriteTime -Descending | Select-Object -Skip 19 | Remove-Item -Force"
)
echo Logging to "%VICTORY_LOG_FILE%"
"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-x --execute
exit /b %errorlevel%
