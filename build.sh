#!/bin/bash
# Build script for ADBI using Docker
# This script simplifies the build process by handling Docker operations

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Script directory
SCRIPT_DIR="$( cd "$( dirname "${BASH_SOURCE[0]}" )" && pwd )"

# Function to print colored messages
print_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker is installed
if ! command -v docker &> /dev/null; then
    print_error "Docker is not installed. Please install Docker first."
    exit 1
fi

# Parse command line arguments
ARCH="${1:-arm64}"
CLEAN="${2:-no}"

print_info "Building ADBI for architecture: $ARCH"

# Build Docker image
print_info "Building Docker image..."
docker build -t adbi-builder:latest "$SCRIPT_DIR"

# Clean if requested
if [ "$CLEAN" = "clean" ]; then
    print_info "Cleaning previous build artifacts..."
    docker run --rm -v "$SCRIPT_DIR:/adbi" adbi-builder:latest make clean
fi

# Build the project
print_info "Compiling ADBI..."
docker run --rm -v "$SCRIPT_DIR:/adbi" adbi-builder:latest make ARCH="$ARCH"

# Check if build was successful
if [ -f "$SCRIPT_DIR/adbiserver" ]; then
    print_info "Build successful! Binary created: adbiserver"
    docker run --rm -v "$SCRIPT_DIR:/adbi" adbi-builder:latest file adbiserver
else
    print_error "Build failed! Binary not found."
    exit 1
fi

print_info "Done!"
