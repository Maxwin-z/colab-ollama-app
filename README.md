# colab-ollama-app

一键部署 Ollama 本地大语言模型服务，支持 Google Colab 和 macOS 环境。

## 功能

- 自动检测运行环境（Google Colab / macOS）
- 在 Colab 环境下自动安装 `zstd` 和 `ollama`（已安装则跳过）
- 在 macOS 环境下检查 `ollama` 是否已安装
- 启动 Ollama 服务并自动拉取默认模型
- 等待服务就绪后自动下载模型

## 默认配置

| 配置项 | 值 |
|--------|------|
| 模型 | `qwen3:8b` |
| 端口 | `11434` |
| 监听地址 | `0.0.0.0` |

## 使用方法

### Google Colab

在 Notebook 中执行：

```python
!bash start.sh
```

脚本会自动完成依赖安装、服务启动和模型下载。

### macOS

前提：已安装 Ollama（[下载地址](https://ollama.com/download)）

```bash
bash start.sh
```

## 服务验证

启动完成后，可通过以下方式验证服务是否正常运行：

```bash
curl http://localhost:11434/api/tags
```

## 调用示例

```bash
curl http://localhost:11434/api/generate -d '{
  "model": "qwen3:8b",
  "prompt": "为什么天空是蓝色的？",
  "stream": false
}'
```

## 项目结构

```
colab-ollama-app/
├── start.sh      # 启动脚本
└── README.md
```
