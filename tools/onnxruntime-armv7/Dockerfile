FROM debian:trixie AS build
ARG ORT_VERSION=v1.22.1
ARG JOBS=16

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential cmake git ca-certificates \
        python3 python3-dev python3-venv python3-pip \
    && rm -rf /var/lib/apt/lists/*

RUN python3 -m venv /venv
ENV PATH=/venv/bin:$PATH
RUN pip install --no-cache-dir -U pip wheel setuptools numpy packaging

WORKDIR /src
RUN git clone --depth 1 --branch ${ORT_VERSION} --recursive \
        https://github.com/microsoft/onnxruntime.git .

RUN ./build.sh \
        --config Release \
        --parallel ${JOBS} \
        --skip_tests \
        --build_wheel \
        --compile_no_warning_as_error \
        --allow_running_as_root \
        --cmake_extra_defines \
            onnxruntime_BUILD_UNIT_TESTS=OFF \
            CMAKE_SHARED_LINKER_FLAGS=-latomic \
            CMAKE_EXE_LINKER_FLAGS=-latomic

RUN mkdir /out && cp build/Linux/Release/dist/*.whl /out/ \
    && cd /out && python -m wheel tags --platform-tag manylinux_2_41_armv7l --remove *.whl

FROM scratch AS wheel
COPY --from=build /out/ /
