@echo off
setlocal EnableExtensions DisableDelayedExpansion
rem ==============================================================================
rem High-Performance 30 FPS Profile for:
rem   CPU : Intel Core i5-13400F (6 P-cores + 4 E-cores, 16 threads) & mid-range CPUs
rem   GPU : NVIDIA GeForce RTX 4060 8 GB / RTX 5060 8 GB (Ada Lovelace / Blackwell)
rem   RAM : 16 GB - 32 GB DDR4 / DDR5
rem   OS  : Windows 10 / 11 64-bit (Direct3D 12 SM 6.6 bindless heaps)
rem
rem Designed for stable 30 FPS gameplay, cutscenes, and heavy open-world rendering
rem with calibrated 3D directional ambient lighting, anti-fog clamp, and low CPU stall.
rem ==============================================================================

if not "%~1"=="" if /i not "%~1"=="pareto-residency" (
  echo Usage: Play-VIctory-RTX5060.cmd [pareto-residency] 1>&2
  exit /b 2
)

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
  echo Set VICTORY_GAME_DIR or configure game_dir in victory.toml. 1>&2
  exit /b 2
)
if not exist "%VICTORY_GAME_DIR%\game_scarlett_master.exe" (
  echo game_scarlett_master.exe not found in VICTORY_GAME_DIR: "%VICTORY_GAME_DIR%" 1>&2
  exit /b 2
)

rem Prefer locally built release binary, fall back to pre-built release binary
set "runner=%~dp0target\release\victory.exe"
if not exist "%runner%" set "runner=%~dp0victory-3d-rtx-pareto-residency.exe"
if not exist "%runner%" (
  echo Build first: cargo build --release --locked -p victory 1>&2
  exit /b 2
)

rem ==============================================================================
rem 1. Ambient Lighting & Atmospheric Fog Controls
rem ==============================================================================
rem - VICTORY_AMBIENT=1: Estimates directional indirect bounce light using surface normals,
rem   preserving facial curves, cheekbones, lips, skin textures, and clothing folds.
rem - VICTORY_AMBIENT_FLOOR=0.42: Fills bounce-only interior spaces (prologue cell & diner)
rem   with warm diffuse light so characters and room details never plunge into black silhouettes.
rem - VICTORY_AMBIENT_AIR=0.3 & MARCH=0.3: Clamps volumetric atmospheric scattering and in-scatter,
rem   completely eliminating blinding white fog blowout in daylight cutscene transitions.
rem - VICTORY_AMBIENT_SETTLE=100,1.5: Adapts lighting within 100 ms on scene changes; jump factor 1.5
rem   triggers instantaneous adaptation across cutscene camera angle cuts.
rem - VICTORY_AMBIENT_MOST=2.0: Restricts probe light to 2x estimate, preventing sky light leaking into rooms.
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=1"
if not defined VICTORY_AMBIENT_FLOOR set "VICTORY_AMBIENT_FLOOR=0.42"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0.3"
if not defined VICTORY_AMBIENT_MARCH set "VICTORY_AMBIENT_MARCH=0.3"
if not defined VICTORY_AMBIENT_SETTLE set "VICTORY_AMBIENT_SETTLE=100,1.5"
if not defined VICTORY_AMBIENT_MOST set "VICTORY_AMBIENT_MOST=2.0"
if not defined VICTORY_CACHE_DIR set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\cache-pareto"

rem ==============================================================================
rem 2. Resolution, Scaling & 30 FPS Frame Pacing
rem ==============================================================================
rem - 1920x1080 1080p output with 0.55 render scale (1056x594 internal) with console neural upscaler 6
rem   reconstructs to sharp Full HD while cutting GPU rasterization from 42 ms down to ~18 ms,
rem   sustaining stable 20-30 FPS in heavy open-world areas.
rem - VICTORY_FRAME_INTERVAL_MS=33.333 patches the title's internal frame rate counter,
rem   display interval table, and frame limiter for stable, stutter-free 30 FPS pacing.
if not defined VICTORY_OUTPUT set "VICTORY_OUTPUT=1920x1080"
if not defined VICTORY_RENDER_SCALE set "VICTORY_RENDER_SCALE=0.55"
if not defined VICTORY_UPSCALER set "VICTORY_UPSCALER=6"
if not defined VICTORY_HAIR set "VICTORY_HAIR=1"
if not defined VICTORY_FRAME_INTERVAL_MS set "VICTORY_FRAME_INTERVAL_MS=33.333"

rem ==============================================================================
rem 3. Asynchronous GPU Submission & Memory Scratch Pools
rem ==============================================================================
rem - Async submission prevents submission prep from blocking the title's render and simulation threads.
rem - SCRATCH_SPARE_MB=128 & SEND_SPARE_MB=128 pool scratch upload chunks, eliminating dozens of 4 MB
rem   allocations and memory frees every frame during open-world traversal.
if not defined VICTORY_ASYNC_SUBMIT set "VICTORY_ASYNC_SUBMIT=1"
if not defined VICTORY_SUBMIT_FRAMES set "VICTORY_SUBMIT_FRAMES=1"
if not defined VICTORY_SCRATCH_SPARE_MB set "VICTORY_SCRATCH_SPARE_MB=128"
if not defined VICTORY_SEND_SPARE_MB set "VICTORY_SEND_SPARE_MB=128"
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=1"
if not defined VICTORY_WIDE_BACK set "VICTORY_WIDE_BACK=1"
if not defined VICTORY_CARD_REHASH_RUNS set "VICTORY_CARD_REHASH_RUNS=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_CARD_STEPS set "VICTORY_CARD_STEPS=2"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_MAP_THREADS set "VICTORY_MAP_THREADS=1"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=1"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=1"
if not defined VICTORY_LIBRARY_STORE_LATER set "VICTORY_LIBRARY_STORE_LATER=1"
if not defined VICTORY_PIPELINE_WAIT_MS set "VICTORY_PIPELINE_WAIT_MS=0"
if not defined VICTORY_PIPELINE_BOOK set "VICTORY_PIPELINE_BOOK=1"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"

rem ==============================================================================
rem 4. DirectStorage & Texture Streaming Staging Budgets
rem ==============================================================================
rem - 6 DirectStorage workers + 512 MB NVMe staging prevents cutscene and world pop-in.
rem - VICTORY_D3D12_BACKGROUND=0 stops background shader recompiler threads from starving CPU cores.
rem - VICTORY_TEXTURE_GUARD=0 eliminates pixelated colour-noise artifacts on skin/decals.
rem - STAGE_MS=12 caps texture detiling per frame to 12 ms, completely eliminating CPU hitches.
rem - TEXTURE_CATCHUP=0 strictly caps open-world staging time to 12 ms (prevents 3x time explosion in dense areas).
rem - STAGE_MB=48 stages up to 48 MB progressively per frame without choking CPU submission.
rem - WIDE_REFRESH=1 enforces parallel host-copy refreshes across CPU cores.
if not defined VICTORY_DSTORAGE_WORKERS set "VICTORY_DSTORAGE_WORKERS=6"
if not defined VICTORY_DSTORAGE_STAGING_MB set "VICTORY_DSTORAGE_STAGING_MB=512"
if not defined VICTORY_D3D12_BACKGROUND set "VICTORY_D3D12_BACKGROUND=0"
if not defined VICTORY_TEXTURE_GUARD set "VICTORY_TEXTURE_GUARD=0"
if not defined VICTORY_EARLY_TEXTURES_MS set "VICTORY_EARLY_TEXTURES_MS=10"
if not defined VICTORY_TEXTURE_STAGE_MS set "VICTORY_TEXTURE_STAGE_MS=12"
if not defined VICTORY_TEXTURE_CATCHUP set "VICTORY_TEXTURE_CATCHUP=0"
if not defined VICTORY_TEXTURE_STAGE_MB set "VICTORY_TEXTURE_STAGE_MB=48"
if not defined VICTORY_TEXTURE_KEEP set "VICTORY_TEXTURE_KEEP=2"
if not defined VICTORY_RECHECK_SOON set "VICTORY_RECHECK_SOON=0"
if not defined VICTORY_WIDE_REFRESH set "VICTORY_WIDE_REFRESH=1"

rem ==============================================================================
rem 5. VRAM Allocations for 8 GB GPUs (RTX 4060 / 5060)
rem ==============================================================================
rem - CARD_BUFFERS_MB=1024 keeps scratch neural upscaler & compute buffers in VRAM,
rem   avoiding heavy GPU-to-CPU copy-backs.
rem - LEVELS_ON_DEMAND=1 allocates card memory only for texture mip levels the title holds,
rem   saving ~2.5 - 3.0 GB of VRAM.
rem - CARD_ROOM_FOR_TARGETS_MB=2048 guarantees room for all render targets and G-buffer.
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=1"
if not defined VICTORY_LEVELS_MIN_KB set "VICTORY_LEVELS_MIN_KB=4096"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=64"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=1024"
if not defined VICTORY_TEXTURE_BUDGET_MB set "VICTORY_TEXTURE_BUDGET_MB=4096"
if not defined VICTORY_READBACK_POOL set "VICTORY_READBACK_POOL=1"
if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=2048"
if not defined VICTORY_TEXTURE_ROOM_PERCENT set "VICTORY_TEXTURE_ROOM_PERCENT=90"

rem ==============================================================================
rem 6. Hybrid CPU Thread Scheduling (Intel Core i5-13400F: 6 P-Cores + 4 E-Cores)
rem ==============================================================================
rem - FAST_CORES=2 assigns critical submit and landing threads to high-performance P-cores
rem   using Windows CPU sets, letting background helper threads run on efficient E-cores.
rem - 4 threads each for LAND, UNDER, VIEW, and PIPELINE balances submission across 16 threads.
if not defined VICTORY_FAST_CORES set "VICTORY_FAST_CORES=2"
if not defined VICTORY_LAND_THREADS set "VICTORY_LAND_THREADS=4"
if not defined VICTORY_UNDER_THREADS set "VICTORY_UNDER_THREADS=4"
if not defined VICTORY_VIEW_THREADS set "VICTORY_VIEW_THREADS=4"
if not defined VICTORY_PIPELINE_WORKERS set "VICTORY_PIPELINE_WORKERS=4"
if not defined VICTORY_WIDE_SPIN set "VICTORY_WIDE_SPIN=0"

rem ==============================================================================
rem 7. Renderer Ports & Multi-Threaded Command List Translation
rem ==============================================================================
rem - Ports 6 & 7 save 2-5 ms per frame safely on NVIDIA.
rem - VICTORY_THIN=1 + THIN_THREADS=5: Multi-threaded command list translation.
rem   In open world, the title issues 45,000-60,000 list calls (8,000-12,000 draws).
rem   Synchronous translation (THIN=0) burns 160-190 ms of CPU time on 1 core, causing
rem   catastrophic FPS drops (6-8 FPS) when cutscenes end. THIN=1 translates calls
rem   in parallel across 5 threads on the i5-13400F, dropping CPU time to ~25 ms.
rem - VICTORY_JOIN_PARTS=8 joins submission parts together, reducing CPU submission overhead.
if not defined VICTORY_PORT_GUARD set "VICTORY_PORT_GUARD=1"
if not defined VICTORY_PORT_JOURNAL set "VICTORY_PORT_JOURNAL=1"
if not defined VICTORY_THIN set "VICTORY_THIN=1"
if not defined VICTORY_THIN_THREADS set "VICTORY_THIN_THREADS=5"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=8"
if not defined VICTORY_PORT_CONSTANTS set "VICTORY_PORT_CONSTANTS=0"
if not defined VICTORY_PORT_CBV set "VICTORY_PORT_CBV=0"

rem ==============================================================================
rem 8. Watchdog Poke & Diagnostic Session Logging
rem ==============================================================================
rem Reset watchdog timer when compile passes take time
if not defined VICTORY_POKE set "VICTORY_POKE=b99f876b74d4a77f@71b6330:1"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=victory_gpu::host=info,victory_gpu::queue::behind=info,victory_gpu::tiles=info,victory_gpu::residency=info,victory_gpu::texture::ahead=info,victory_gpu::texback=info,victory_gpu::ambient=info,warn"
if not defined VICTORY_LOG_FILE if not defined VICTORY_LOG_DIR set "VICTORY_LOG_DIR=%~dp0logs"

"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-x --execute
exit /b %errorlevel%
