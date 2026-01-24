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

# Stage 2 - Estágio Final
FROM debian:trixie-slim AS development

# Nao sqalvar nada no buffer, tudo em tempo real
ENV PYTHONUNBUFFERED=1

# Correr ao buildar a imagem (no container) - from debian 
RUN apt-get update \
  && apt-get install -y --no-install-recommends build-essential \
  && apt-get clean \
  && rm -rf /var/lib/apt/lists/* ;

# crio user python e a home
RUN groupadd --gid 1000 python \
  && useradd --uid 1000 --gid python --shell /bin/bash --create-home python ;

# copiar infos da build anterior (chown), permissoes da pasta python para as permissos do python e não do root
COPY --from=builder --chown=python:python /python /python
# copiar infos da build anterior (chown), permissoes da pasta app para as permissos do python e não do root - dar um ls -lah after build
COPY --from=builder --chown=python:python /app /app

WORKDIR /app

# Para adicionar o venv no path para acesso aos binarios do projeto: PATH="/app/.venv/bin/:$PATH"
# Assim, o python fica global na app (salvo no container after build)
ENV PATH="/app/.venv/bin/:${PATH}"

# user criado anteriormente fica setted
# so pode mexer em pastas que tem permissoes (no caso app)
USER python

# Set a empty
ENTRYPOINT []

# para correr a app e localhost ser redirecionado para o container
CMD ["uvicorn", "--host", "0.0.0.0", "--port", "8000", "src.docker.main:app"]