# PrismML's llama.cpp ROCm Fix
In PrismML's llama.cpp for their Ternary Bonsai PTQ1_0/PQ2_0 support forks, AMD Radeon Graphic Cards(e.g. RX 6800) was not officially supported due to a bug that it offloads your model into ram instead of vram and uses your CPU processor to decode instead of your GPU(somehow like the reason is ggml-hip.dll was not even correctly loaded idrk why), makes it super super slow. This is a fix that let llama.cpp use GPU to work again lol
# Benchmarks
In my own machine,
AMD Radeon RX 6800/gfx1030 VRam:16GiB GDDR6-256bit
Before(PrismML's original llama.cpp ROCm Fork):
~2.5-3 Tokens/s in llama.cpp's WebUI
After(My fix):
41.55 Tokens/s in llama-bench
39 tokens/s in llama.cpp's WebUI
(In llama-bench.exe)
# Supported GPUs
RDNA2 gfx1030: AMD Radeon RX 6800 ✔ AMD Radeon RX 6800 XT ⚠ Not sure AMD Radeon RX 6900 ⚠ Not sure AMD Radeon RX 6900 XT ⚠ Not sure \
RDNA3 gfx1100: AMD Radeon RX 7900 XTX: ⚠ Not sure
Other AMD GPUs: Not sure
# How to use it
Download the files in Releases
Extract the files "amd_comgr.dll" and "amdhip64.dll" into PrismML's original llama.cpp fork folder then it should work
If it doesnt work, try download my full llama.cpp rocm file 'ROCm-llamacpp.zip' in Release
# Thanks
Deepseek V4.1 Flash 1014 to figure out this weird bug
(my mother language is not English language sry for weird grammars)
This is my first project gimme a star if u like this fr :3 love yall
