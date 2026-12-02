# ── llama.cpp — Vulkan accelerated local LLM inference ───────────────────────
# Pin the source release; build against Fedora's Vulkan SDK for AMD RADV.
# Keep the SDK packages in the image for future local Vulkan development.
# CI builders may support AVX-512, but the target Ryzen 3900X only supports AVX2.
ARG LLAMA_CPP_TAG=b9870
RUN dnf5 install -y cmake gcc-c++ ninja-build vulkan-headers vulkan-loader-devel glslc spirv-headers-devel && \
    curl -fsSL "https://github.com/ggml-org/llama.cpp/archive/refs/tags/${LLAMA_CPP_TAG}.tar.gz" -o /tmp/llama.cpp.tar.gz && \
    mkdir -p /tmp/llama-src /usr/lib/llama.cpp && \
    tar -xzf /tmp/llama.cpp.tar.gz --strip-components=1 -C /tmp/llama-src && \
    cmake -S /tmp/llama-src -B /tmp/llama-src/build -G Ninja \
      -DCMAKE_BUILD_TYPE=Release -DGGML_VULKAN=ON -DGGML_NATIVE=OFF \
      -DGGML_SSE42=ON -DGGML_AVX=ON -DGGML_AVX2=ON -DGGML_BMI2=ON \
      -DGGML_FMA=ON -DGGML_F16C=ON -DGGML_AVX512=OFF \
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON -DCMAKE_INSTALL_RPATH='$ORIGIN' && \
    cmake --build /tmp/llama-src/build --target llama-cli llama-server llama-bench --parallel 8 && \
    cp -a /tmp/llama-src/build/bin/. /usr/lib/llama.cpp/ && \
    test -f /usr/lib/llama.cpp/libggml-vulkan.so && \
    ln -sf /usr/lib/llama.cpp/llama-cli /usr/bin/llama-cli && \
    ln -sf /usr/lib/llama.cpp/llama-server /usr/bin/llama-server && \
    ln -sf /usr/lib/llama.cpp/llama-bench /usr/bin/llama-bench && \
    rm -rf /tmp/llama-src /tmp/llama.cpp.tar.gz && \
    ostree container commit
