#!/bin/sh
export PS5_CLANG=$(command -v clang)
PS5_PAYLOAD_SDK="$HOME/PS5_VulkanTemplate/.deps/native/ps5-payload-sdk" exec sh "$HOME/PS5_Vulkan/tooling/prospero-clang18" "$@"
