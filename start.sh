#!/bin/bash

MODEL_NAME="qwen3:8b"
OLLAMA_PORT=11434

is_colab() {
  [ -n "$COLAB_GPU" ] || [ -d "/content" ] && [ -f "/usr/local/lib/python3.10/dist-packages/google/colab/__init__.py" ] 2>/dev/null
}

is_macos() {
  [ "$(uname)" = "Darwin" ]
}

command_exists() {
  command -v "$1" >/dev/null 2>&1
}

if is_colab; then
  echo "Detected Google Colab environment."

  # Install zstd if not present
  if command_exists zstd; then
    echo "zstd is already installed, skipping."
  else
    echo "Installing zstd..."
    sudo apt-get install -y zstd
  fi

  # Install ollama if not present
  if command_exists ollama; then
    echo "ollama is already installed, skipping."
  else
    echo "Installing ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
  fi

elif is_macos; then
  echo "Detected macOS environment."

  if ! command_exists ollama; then
    echo "Error: ollama is not installed. Please install it first: https://ollama.com/download"
    exit 1
  fi
  echo "ollama is already installed."

else
  echo "Unsupported environment. This script supports Google Colab and macOS."
  exit 1
fi

# Start ollama server in the background
echo "Starting ollama server on port ${OLLAMA_PORT}..."
export OLLAMA_HOST="0.0.0.0:${OLLAMA_PORT}"
ollama serve &
OLLAMA_PID=$!

# Wait for ollama to be ready
echo "Waiting for ollama server to be ready..."
for i in $(seq 1 30); do
  if curl -s "http://localhost:${OLLAMA_PORT}/api/tags" >/dev/null 2>&1; then
    echo "ollama server is ready."
    break
  fi
  sleep 1
done

# Pull the model if not already downloaded
if ollama list | grep -q "${MODEL_NAME}"; then
  echo "Model ${MODEL_NAME} is already downloaded."
else
  echo "Pulling model ${MODEL_NAME}..."
  ollama pull "${MODEL_NAME}"
fi

echo "ollama is running with model ${MODEL_NAME} on port ${OLLAMA_PORT}."
echo "PID: ${OLLAMA_PID}"
wait "${OLLAMA_PID}"
