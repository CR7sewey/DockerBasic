# STAGE 1 - Imagem builder - a partir desta imagem - imagem do uv
FROM ghcr.io/astral-sh/uv:0.9.17-trixie-slim AS builder 

# Quando buildar a imagem faz este echo!
RUN echo "Hello World"

# Quando buildar a imagem faz este echo! #cache
RUN echo "Hello World 2" 

# Variaveis de ambinte gerada no container
ENV UV_COMPILE_BYTECODE=1 \
  UV_LINK_MODE=copy \
  UV_PYTHON_PREFERENCE=only-managed \
  UV_NO_DEV=1 \
  UV_PYTHON_INSTALL_DIR=/python 

# Correr ao buildar a imagem (no container) - from debian
RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/*

# Downloads automaticos que quero que acontecam na build
RUN uv python install 3.14.2

# <=> cd directory; se pasta não existe, cria e dá um cd
WORKDIR /app

# essa pasta é mantida em cache entre builds (não containers) - ou seja na build do resto do file (noutro stage), por exemplo nova dependencia, ja tem isto em cache então so faz o download da nova
# cria o arquivo uv.lock do source e mete na target; --mount=type=bind - algo do host (pc) para o container
# = para pyproject.toml
# frozen ou lock; se divergencia do u.lock e pyproject.toml
RUN --mount=type=cache,target=/root/.cache/uv \
  --mount=type=bind,source=uv.lock,target=uv.lock \
  --mount=type=bind,source=pyproject.toml,target=pyproject.toml \
  uv sync --frozen --no-install-project ;

# copia o projeto inteiro para dentro do app
COPY . /app

# usa o cache salvo anteriormente para fazer sync do projeto
# alteracoes no codigo não invalidam o cache anterior
# se novas dependencias, ok essas são descarregadas
RUN --mount=type=cache,target=/root/.cache/uv \
  uv sync --frozen ;