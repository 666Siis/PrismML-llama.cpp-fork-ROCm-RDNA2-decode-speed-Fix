# PrismML-llama.cpp-fork-ROCm-RDNA2-decode-speed-Fix
In PrismML's llama.cpp for their Ternary Bonsai PTQ1_0/PQ2_0 support forks, AMD Radeon Graphic Cards(e.g. RX 6800) was not officially supported due to a bug that it puts your model into ram instead of vram and uses your CPU processor  to decode instead of your GPU(ggml-hip.dll was not even loaded), makes it super super slow. This is a fix
