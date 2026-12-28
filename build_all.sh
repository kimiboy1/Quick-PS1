#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"

SDK="$HOME/PS5_VulkanTemplate/.deps/native/ps5-payload-sdk"
SS="$HOME/SwanStationPS5"
NATIVE="$SS/tooling/native"
CLANG=$(command -v clang-18 || command -v clang)
LLD="$SDK/bin/prospero-lld"
OBJCOPY=$(command -v llvm-objcopy-18 || command -v llvm-objcopy)
TOOL=$(find "$HOME" -name "ps5-native-tool" 2>/dev/null | head -n 1)
CORE_LIB="$HOME/beetle-psx-e43b3980e031/libpsx_engine.a"
FG_LIB="$SS/build/framegen-ps5/libframegen.a"
RADV_LIB="$SS/build/radv-sync/libvulkan_radeon.ps5.a"
RADV_INC="$SS/.deps/native/radv-release/include"
BUILTINS="$("$CLANG" --print-resource-dir)/lib/linux/libclang_rt.builtins-x86_64.a"

mkdir -p out/src out/native out/vk out/stubs dist/PPSA44486/sce_sys dist/PPSA44486/Music

CC_WRAP="PS5_PAYLOAD_SDK=$SDK PS5_CLANG=$CLANG sh $SS/tooling/prospero-clang18"

for f in src/core.c src/config.c src/launcher.c src/core_bridge.c src/ps5_unlock.c src/ps5_shims.c \
         src/ps5_heap.c src/ps5_dlmalloc.c src/ps5_workload.c src/ps5_mem_governor.c \
         src/ps5_frame_composer.c src/ps5_present_queue.c src/ps5_audio_dsp.c \
         src/ps5_cache_manager.c src/ps5_task_scheduler.c src/quick_audio.c \
         src/ui_ps5.c src/platform_ps5.c; do
    outf="out/${f%.c}.o"
    eval $CC_WRAP -std=c11 -O3 -march=znver2 -fPIC -D__PROSPERO__ -D__PS5__ -DNDEBUG \
        -Iinclude -Isrc -I"$SS/src" -I"$SS/src/platform" -I"$SS/third_party" -I"$RADV_INC" -I"$SDK/target/include" \
        -c "$f" -o "$outf"
done

eval $CC_WRAP -std=c11 -O3 -march=znver2 -fPIC -D__PROSPERO__ -D__PS5__ -DNDEBUG \
    -DSwanStationPS5_VULKAN=1 -DSwanStationPS5_WITH_FRAMEGEN=1 \
    -I"$SS/src" -I"$SS/src/platform" -I"$SS/src/platform/vk" -I"$RADV_INC" -I"$SDK/target/include" \
    -c "$SS/src/platform/vk/vk_present.c" -o out/vk/vk_present.o

eval $CC_WRAP -std=c11 -O3 -march=znver2 -fPIC -D__PROSPERO__ -D__PS5__ -DNDEBUG \
    -I"$SS/src" -I"$SS/src/platform" -I"$SDK/target/include" \
    -c "$SS/src/platform/ps5_crash.c" -o out/vk/ps5_crash.o

eval $CC_WRAP -x c++ -std=c++20 -O3 -march=znver2 -fPIC -fno-exceptions -fno-rtti -I"$NATIVE" -c "$NATIVE/app_crt.cpp" -o out/native/app_crt.o
eval $CC_WRAP -x c++ -std=c++20 -O3 -march=znver2 -fPIC -fno-exceptions -fno-rtti -I"$NATIVE" -c "$NATIVE/app_cpp_runtime.cpp" -o out/native/app_cpp_runtime.o

for library in libSceAgc:agc_link_stub libSceAgcDriver:agc_driver_link_stub; do
    name=${library%%:*} source=${library#*:}
    eval $CC_WRAP -std=c11 -O2 -fPIC -c "$SS/tooling/ps5-stubs/$source.c" -o "out/stubs/$source.o"
    "$LLD" --shared -soname "$name.prx" -o "out/stubs/$name.so" "out/stubs/$source.o"
done

source "$SS/tooling/radv/radv-link.sh"
PS5_CLANG="$CLANG" LLVM_NM="$(command -v llvm-nm-18 || command -v llvm-nm)" \
    radv_link_recipe "$SS" "$SDK" "$RADV_LIB"

LINKER_OPTS=("${radv_linker_script[@]}" --no-dynamic-linker -z nodynamic-undefined-weak --error-limit=0 --undefined-version)
for flag in "${radv_link_flags[@]}"; do
    case $flag in
        --wrap=malloc | --wrap=calloc | --wrap=realloc | --wrap=free | --wrap=posix_memalign | \
        --wrap=aligned_alloc | --wrap=memalign | --wrap=malloc_usable_size | --wrap=reallocf | \
        --wrap=reallocarray | --wrap=getline | --wrap=getdelim) ;;
        --defsym=opendir=* | --defsym=fdopendir=* | --defsym=readdir=* | \
        --defsym=rewinddir=* | --defsym=closedir=* | \
        --defsym=access=* | --defsym=getaddrinfo=* | --defsym=freeaddrinfo=* | \
        --defsym=nl_langinfo=* | --defsym=nl_langinfo_l=* | --defsym=strcasestr=*) ;;
        *) LINKER_OPTS+=("$flag") ;;
    esac
done

{
    printf '{\n    local:\n'
    for flag in "${LINKER_OPTS[@]}"; do
        [[ $flag == --defsym=* ]] || continue
        f=${flag#--defsym=}
        printf '        %s;\n' "${f%%=*}"
    done
    printf '};\n'
} > out/radv-local.map

PLATFORM_COPY="out/libps5platform-quick.a"
cp "$SDK/target/lib/libps5platform.a" "$PLATFORM_COPY"
"$OBJCOPY" --redefine-sym __wrap_fclose=ps5_memstream_fclose \
           --redefine-sym __wrap_fflush=ps5_memstream_fflush "$PLATFORM_COPY"

RADV_INPUTS=()
for inp in "${radv_link_inputs[@]}"; do
    if [[ $inp == "$SDK/target/lib/libps5platform.a" ]]; then
        RADV_INPUTS+=("$inp")
    else
        RADV_INPUTS+=("$inp")
    fi
done

"$LLD" "${LINKER_OPTS[@]}" \
    --wrap=malloc --wrap=calloc --wrap=realloc --wrap=free \
    --wrap=posix_memalign --wrap=aligned_alloc --wrap=memalign \
    --wrap=malloc_usable_size --wrap=reallocf --wrap=reallocarray \
    --version-script "$NATIVE/app-symbols.map" \
    --version-script out/radv-local.map \
    -e _start -o out/raw.elf \
    -L "$SDK/target/lib" --as-needed \
    out/native/app_crt.o out/native/app_cpp_runtime.o \
    out/src/core.o out/src/config.o out/src/launcher.o out/src/core_bridge.o out/src/ps5_unlock.o out/src/ps5_shims.o \
    out/src/ps5_heap.o out/src/ps5_dlmalloc.o out/src/ps5_workload.o out/src/ps5_mem_governor.o \
    out/src/ps5_frame_composer.o out/src/ps5_present_queue.o out/src/ps5_audio_dsp.o \
    out/src/ps5_cache_manager.o out/src/ps5_task_scheduler.o out/src/quick_audio.o \
    out/src/ui_ps5.o out/src/platform_ps5.o out/vk/vk_present.o out/vk/ps5_crash.o \
    --whole-archive "$CORE_LIB" "$FG_LIB" --no-whole-archive \
    "${RADV_INPUTS[@]}" \
    "$SDK/target/lib/libc_stub_weak.so" "$SDK/target/lib/libkernel.so" \
    "$SDK/target/lib/libSceAudioOut.so" "$SDK/target/lib/libScePad.so" \
    "$SDK/target/lib/libSceSystemService.so" "$SDK/target/lib/libSceUserService.so" \
    "$SDK/target/lib/libSceVideoOut.so" "$SDK/target/lib/libSceNet.so" "$SDK/target/lib/libSceNetCtl.so" \
    out/stubs/libSceAgc.so out/stubs/libSceAgcDriver.so

"$TOOL" link --in out/raw.elf --out out/eboot.elf --stub-dir "$SDK/target/lib" \
    --stub out/stubs/libSceAgc.so --stub out/stubs/libSceAgcDriver.so \
    --module-sdk 0x02000009 --companion-sdk 0x08050001 --file-name eboot.elf
"$TOOL" self --sign --in out/eboot.elf --out dist/PPSA44486/eboot.bin --magic 0x1D3D154F
ls -lh dist/PPSA44486/eboot.bin
