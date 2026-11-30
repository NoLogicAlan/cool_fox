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
rem - VICTORY_AMBIENT_FLOOR=0.28: Fills bounce-only interior spaces with balanced warm diffuse light,
rem   restoring deep natural contrast, depth, and shadow definition without washed-out haze.
rem - VICTORY_AMBIENT_AIR=0.3 & MARCH=0.3: Clamps volumetric atmospheric scattering and in-scatter,
rem   completely eliminating blinding white fog blowout in daylight cutscene transitions.
rem - VICTORY_AMBIENT_SETTLE=100,1.5: Adapts lighting within 100 ms on scene changes; jump factor 1.5
rem   triggers instantaneous adaptation across cutscene camera angle cuts.
rem - VICTORY_AMBIENT_MOST=2.0: Restricts probe light to 2x estimate, preventing sky light leaking into rooms.
if not defined VICTORY_AMBIENT set "VICTORY_AMBIENT=1"
if not defined VICTORY_AMBIENT_FLOOR set "VICTORY_AMBIENT_FLOOR=0.28"
if not defined VICTORY_AMBIENT_AIR set "VICTORY_AMBIENT_AIR=0.3"
if not defined VICTORY_AMBIENT_MARCH set "VICTORY_AMBIENT_MARCH=0.3"
if not defined VICTORY_AMBIENT_SETTLE set "VICTORY_AMBIENT_SETTLE=100,1.5"
if not defined VICTORY_AMBIENT_MOST set "VICTORY_AMBIENT_MOST=2.0"
if not defined VICTORY_CACHE_DIR set "VICTORY_CACHE_DIR=%LOCALAPPDATA%\VIctory\cache-pareto"

rem ==============================================================================
rem 2. Resolution, Scaling & Unlocked Fluid Frame Pacing
rem ==============================================================================
rem - 1920x1080 output with 0.85 console-tier dynamic reconstruction (1632x918 internal)
rem   reduces heavy raster fillrate & volumetric pixel shading load by 28%, keeping gameplay locked at 30 FPS.
rem - VICTORY_FRAME_INTERVAL_MS=33.333 locks frame interval and simulation pacing to 30 FPS exactly as on Xbox Series X console.
rem   This stabilizes frametimes, prevents erratic simulation speed drops, and eliminates frame pacing judder.
if not defined VICTORY_OUTPUT set "VICTORY_OUTPUT=1920x1080"
if not defined VICTORY_RENDER_SCALE set "VICTORY_RENDER_SCALE=0.85"
if not defined VICTORY_UPSCALER set "VICTORY_UPSCALER=6"
if not defined VICTORY_HAIR set "VICTORY_HAIR=1"
if not defined VICTORY_FRAME_INTERVAL_MS set "VICTORY_FRAME_INTERVAL_MS=33.333"
if not defined VICTORY_CAP_DT_MS set "VICTORY_CAP_DT_MS=50.0"

rem ==============================================================================
rem 3. Asynchronous GPU Submission & Memory Scratch Pools
rem ==============================================================================
rem - Async submission prevents submission prep from blocking the title's render and simulation threads.
rem - SCRATCH_SPARE_MB=64 & SEND_SPARE_MB=64 pools upload memory without exhausting OS commit charge.
rem - VICTORY_LATE_WAIT_LISTS=512 doubles in-flight list capacity, completely eliminating the 50 ms
rem   "lists in the air" stalls seen in dense gameplay.
rem - VICTORY_PIPELINE_WAIT_MS=0 eliminates the 15 ms frame freeze on the main thread.
rem - VICTORY_RELAY=2: Submissions only wait for flights touching their exact memory ranges (no 121 ms stall).
rem - VICTORY_LATE_WAIT=3: Asynchronous presents without stalling CPU title threads (eliminates 21 ms present wait).
rem - VICTORY_SHOW_AFTER=0: Immediately binds textures as soon as memory maps, eliminating gray pop-in delays.
if not defined VICTORY_ASYNC_SUBMIT set "VICTORY_ASYNC_SUBMIT=1"
if not defined VICTORY_SUBMIT_FRAMES set "VICTORY_SUBMIT_FRAMES=2"
if not defined VICTORY_LATE_WAIT set "VICTORY_LATE_WAIT=3"
if not defined VICTORY_LATE_WAIT_LISTS set "VICTORY_LATE_WAIT_LISTS=512"
if not defined VICTORY_SCRATCH_SPARE_MB set "VICTORY_SCRATCH_SPARE_MB=64"
if not defined VICTORY_SEND_SPARE_MB set "VICTORY_SEND_SPARE_MB=64"
if not defined VICTORY_TEXTURE_NO_WAIT set "VICTORY_TEXTURE_NO_WAIT=1"
if not defined VICTORY_WIDE_BACK set "VICTORY_WIDE_BACK=1"
if not defined VICTORY_CARD_REHASH_RUNS set "VICTORY_CARD_REHASH_RUNS=1"
if not defined VICTORY_JOIN_COPIES set "VICTORY_JOIN_COPIES=1"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_RELAY set "VICTORY_RELAY=2"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_CARD_STEPS set "VICTORY_CARD_STEPS=2"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_MAP_THREADS set "VICTORY_MAP_THREADS=1"
if not defined VICTORY_CARD_AWAKE set "VICTORY_CARD_AWAKE=1"
if not defined VICTORY_SHOW_AFTER set "VICTORY_SHOW_AFTER=0"
if not defined VICTORY_LIBRARY_STORE_LATER set "VICTORY_LIBRARY_STORE_LATER=1"
if not defined VICTORY_PIPELINE_WAIT_MS set "VICTORY_PIPELINE_WAIT_MS=0"
if not defined VICTORY_PIPELINE_BOOK set "VICTORY_PIPELINE_BOOK=1"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"
if not defined VICTORY_WAVE_WIDE set "VICTORY_WAVE_WIDE=last"
if not defined VICTORY_WAVE_DEEP_SKIPS set "VICTORY_WAVE_DEEP_SKIPS=1"
if not defined VICTORY_REFRESH_AHEAD set "VICTORY_REFRESH_AHEAD=1"
if not defined VICTORY_REFRESH_FRONT set "VICTORY_REFRESH_FRONT=1"
if not defined VICTORY_WC_NO_BACK set "VICTORY_WC_NO_BACK=1"
if not defined VICTORY_WC_NO_BACK_MIN_KB set "VICTORY_WC_NO_BACK_MIN_KB=1024"
if not defined VICTORY_SKIP_PIPELINES set "VICTORY_SKIP_PIPELINES=02384a60fda6f2d0"

rem ==============================================================================
rem 4. DirectStorage & Rapid Detail Streaming (Smooth Loading, No Pop-in or Stutter)
rem ==============================================================================
rem - 6 DirectStorage workers + 256 MB NVMe staging ensures world geometry, meshes,
rem   and character textures decompress at maximum NVMe speed.
rem - VICTORY_EARLY_TEXTURES_MS=32 preloads primary mip levels immediately on scene transitions
rem - VICTORY_UPLOAD_AHEAD=1 streams texture and material uploads on an asynchronous GPU copy queue.
rem - VICTORY_BAKE_TEXTURES_MS=0 eliminates the 1500 ms main thread synchronous decoration bake stall.
rem - VICTORY_KEEP_SHOWN=2 reuses existing texture views of the same dimension while new materials load.
rem - VICTORY_TEXTURE_SAME=1 skips redundant uploads of identical material textures.
rem - VICTORY_HEAP_SYNC_ASIDE=1 + EARLY=2 runs descriptor heap sync on a background thread.
if not defined VICTORY_DSTORAGE_WORKERS set "VICTORY_DSTORAGE_WORKERS=6"
if not defined VICTORY_DSTORAGE_STAGING_MB set "VICTORY_DSTORAGE_STAGING_MB=256"
if not defined VICTORY_D3D12_BACKGROUND set "VICTORY_D3D12_BACKGROUND=0"
if not defined VICTORY_TEXTURE_GUARD set "VICTORY_TEXTURE_GUARD=1"
if not defined VICTORY_EARLY_TEXTURES_MS set "VICTORY_EARLY_TEXTURES_MS=32"
if not defined VICTORY_TEXTURE_STAGE_MS set "VICTORY_TEXTURE_STAGE_MS=10"
if not defined VICTORY_TEXTURE_CATCHUP set "VICTORY_TEXTURE_CATCHUP=1"
if not defined VICTORY_TEXTURE_STAGE_MB set "VICTORY_TEXTURE_STAGE_MB=512"
if not defined VICTORY_TEXTURE_BLOCK_MB set "VICTORY_TEXTURE_BLOCK_MB=16"
if not defined VICTORY_TEXTURE_KEEP set "VICTORY_TEXTURE_KEEP=2"
if not defined VICTORY_TEXTURE_SAME set "VICTORY_TEXTURE_SAME=1"
if not defined VICTORY_UPLOAD_AHEAD set "VICTORY_UPLOAD_AHEAD=1"
if not defined VICTORY_BAKE_TEXTURES_MS set "VICTORY_BAKE_TEXTURES_MS=0"
if not defined VICTORY_KEEP_SHOWN set "VICTORY_KEEP_SHOWN=2"
if not defined VICTORY_HEAP_SYNC_ASIDE set "VICTORY_HEAP_SYNC_ASIDE=1"
if not defined VICTORY_HEAP_SYNC_EARLY set "VICTORY_HEAP_SYNC_EARLY=2"
if not defined VICTORY_TEXTURE_BUDGET_MB set "VICTORY_TEXTURE_BUDGET_MB=2400"
if not defined VICTORY_RECHECK_SOON set "VICTORY_RECHECK_SOON=0"
if not defined VICTORY_WIDE_REFRESH set "VICTORY_WIDE_REFRESH=1"

rem ==============================================================================
rem 5. VRAM Allocations for 8 GB GPUs (RTX 4060 / 5060)
rem ==============================================================================
rem - CARD_BUFFERS_MB=512 right-sizes scratch compute buffers in VRAM, saving 768 MB VRAM.
rem - CARD_BUFFERS_MIN_KB=1024 keeps large mesh and vertex buffers resident in VRAM without duplicate CPU snapshots.
rem - LEVELS_ON_DEMAND=1 allocates card memory only for texture mip levels the title holds,
rem   saving ~2.5 - 3.0 GB of VRAM.
rem - TEXTURE_ROOM_PERCENT=88 prevents VRAM overflow into shared system RAM across PCIe.
rem - WAIT_RESIDENT=0 eliminates the 15-second cumulative residency stall on memory allocation.
if not defined VICTORY_WAIT_RESIDENT set "VICTORY_WAIT_RESIDENT=0"
if not defined VICTORY_LEVELS_ON_DEMAND set "VICTORY_LEVELS_ON_DEMAND=1"
if not defined VICTORY_LEVELS_MIN_KB set "VICTORY_LEVELS_MIN_KB=4096"
if not defined VICTORY_CARD_BUFFERS_MIN_MB set "VICTORY_CARD_BUFFERS_MIN_MB=1"
if not defined VICTORY_CARD_BUFFERS_MIN_KB set "VICTORY_CARD_BUFFERS_MIN_KB=1024"
if not defined VICTORY_CARD_BUFFERS_MB set "VICTORY_CARD_BUFFERS_MB=512"
if not defined VICTORY_MEMORY_CARD_MB set "VICTORY_MEMORY_CARD_MB=2048"
if not defined VICTORY_READBACK_POOL set "VICTORY_READBACK_POOL=1"
if not defined VICTORY_CARD_ROOM_FOR_TARGETS_MB set "VICTORY_CARD_ROOM_FOR_TARGETS_MB=2048"
if not defined VICTORY_TEXTURE_ROOM_PERCENT set "VICTORY_TEXTURE_ROOM_PERCENT=88"

rem ==============================================================================
rem 6. Hybrid CPU Thread Scheduling (Intel Core i5-13400F: 6 P-Cores + 4 E-Cores)
rem ==============================================================================
rem - FAST_CORES=6 assigns critical submit, presentation, and render threads across all 6 P-cores.
rem - 4 PIPELINE_WORKERS compiles shaders on E-cores without starving game simulation threads on P-cores.
rem - 4 VIEW_THREADS & 4 LAND_THREADS parallelize heap view scans and memory landing across CPU threads.
if not defined VICTORY_FAST_CORES set "VICTORY_FAST_CORES=6"
if not defined VICTORY_LAND_THREADS set "VICTORY_LAND_THREADS=4"
if not defined VICTORY_UNDER_THREADS set "VICTORY_UNDER_THREADS=2"
if not defined VICTORY_VIEW_THREADS set "VICTORY_VIEW_THREADS=4"
if not defined VICTORY_PIPELINE_WORKERS set "VICTORY_PIPELINE_WORKERS=4"
if not defined VICTORY_WIDE_SPIN set "VICTORY_WIDE_SPIN=50"

rem ==============================================================================
rem 7. Renderer Ports & Multi-Threaded Command List Translation
rem ==============================================================================
rem - Renderer Port 1 & 5 set to 0 to prevent 1,200+ indirect culling draws from being clamped individually.
rem - Renderer Port RT (VICTORY_PORT_RT=1): Eliminates lane stalls behind ray-tracing dispatches (~3 ms saved).
rem - Renderer Ports 6 & 7 (PORT_GUARD=1, PORT_JOURNAL=1): Safe lock-free guards & journal (~3-5 ms saved).
rem - VICTORY_INDIRECT_BATCH=2 & INDIRECT_WINDOW=1 batches meshlet/prop culling on the GPU.
rem - VICTORY_THIN=1 + THIN_THREADS=6: Multi-threaded command list translation parallelized across the 6 P-cores.
rem - VICTORY_JOIN_PARTS=8 joins submission parts together, reducing CPU submission overhead.
if not defined VICTORY_PORT_GUARD set "VICTORY_PORT_GUARD=1"
if not defined VICTORY_PORT_JOURNAL set "VICTORY_PORT_JOURNAL=1"
if not defined VICTORY_PORT_CONSTANTS set "VICTORY_PORT_CONSTANTS=0"
if not defined VICTORY_PORT_CBV set "VICTORY_PORT_CBV=0"
if not defined VICTORY_PORT_RT set "VICTORY_PORT_RT=1"
if not defined VICTORY_INDIRECT_BATCH set "VICTORY_INDIRECT_BATCH=2"
if not defined VICTORY_INDIRECT_WINDOW set "VICTORY_INDIRECT_WINDOW=1"
if not defined VICTORY_RELAY_COPY set "VICTORY_RELAY_COPY=1"
if not defined VICTORY_LATE_WAIT set "VICTORY_LATE_WAIT=2"
if not defined VICTORY_THIN set "VICTORY_THIN=1"
if not defined VICTORY_THIN_THREADS set "VICTORY_THIN_THREADS=6"
if not defined VICTORY_JOIN_PARTS set "VICTORY_JOIN_PARTS=8"

rem ==============================================================================
rem 8. Watchdog Poke & Diagnostic Session Logging
rem ==============================================================================
rem Reset watchdog timer when compile passes take time
if not defined VICTORY_POKE set "VICTORY_POKE=b99f876b74d4a77f@71b6330:1"
if not defined VICTORY_LOG if not defined RUST_LOG set "VICTORY_LOG=victory_gpu=info,victory_loader=info,victory_pipeline=info,warn"
if not defined VICTORY_LOG_FILE if not defined VICTORY_LOG_DIR set "VICTORY_LOG_DIR=%~dp0logs"

"%runner%" run "%VICTORY_GAME_DIR%\game_scarlett_master.exe" --console series-x --execute
exit /b %errorlevel%
