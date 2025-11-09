# Dockerfile for building ADBI (Android Dynamic Binary Instrumentation)
# This creates a build environment with all necessary tools and Android NDK toolchains

FROM ubuntu:22.04

# Avoid interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install build dependencies
RUN apt-get update && apt-get install -y \
    build-essential \
    make \
    gcc \
    g++ \
    binutils \
    python3 \
    python3-pip \
    wget \
    curl \
    git \
    p7zip-full \
    file \
    unzip \
    && rm -rf /var/lib/apt/lists/*

# Set working directory
WORKDIR /adbi

# Download and setup Android NDK for ARM toolchains
ENV NDK_VERSION=r25c
ENV ANDROID_NDK_HOME=/opt/android-ndk

RUN wget -q https://dl.google.com/android/repository/android-ndk-${NDK_VERSION}-linux.zip -O /tmp/ndk.zip && \
    unzip -q /tmp/ndk.zip -d /opt && \
    mv /opt/android-ndk-${NDK_VERSION} ${ANDROID_NDK_HOME} && \
    rm /tmp/ndk.zip

# Create standalone toolchains for ARM and ARM64
RUN ${ANDROID_NDK_HOME}/build/tools/make_standalone_toolchain.py \
    --arch arm \
    --api 21 \
    --install-dir /opt/toolchain-arm || \
    # Fallback for newer NDK versions that don't have make_standalone_toolchain.py
    echo "Using NDK toolchain directly"

RUN ${ANDROID_NDK_HOME}/build/tools/make_standalone_toolchain.py \
    --arch arm64 \
    --api 21 \
    --install-dir /opt/toolchain-arm64 || \
    echo "Using NDK toolchain directly"

# Set environment variables for the toolchains
ENV TOOLCHAINDIR=/opt/toolchain-arm
ENV TOOLCHAINDIRv7=/opt/toolchain-arm
ENV TOOLCHAINDIRv8=/opt/toolchain-arm64

# Alternative: Use NDK toolchains directly (for newer NDK versions)
ENV PATH="${ANDROID_NDK_HOME}/toolchains/llvm/prebuilt/linux-x86_64/bin:${PATH}"

# Copy project files
COPY . /adbi/

# Build command will be run separately
CMD ["/bin/bash"]
