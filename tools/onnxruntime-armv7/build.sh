#!/bin/bash

docker buildx build --platform linux/arm/v7 --target wheel \
  -t ghcr.io/root-expert/onnxruntime-armv7-wheel:v1.22.0 \
  --push .
